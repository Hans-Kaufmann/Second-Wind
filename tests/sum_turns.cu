// What do the sums between two cards cost inside a token, and would it help to put them into the CUDA graphs?
// A small program that plays through one token: pieces of work, each followed by one sum over both cards. It does not run a model.
// All ways take turns, 20 tokens each per round, and every result is checked against the exact value.
//   nvcc -O2 -arch=sm_61 sum_turns.cu -o sum_turns && ./sum_turns [SUMS] [NUMBERS] [ROUNDS]      default 52 2688 12, as in Nemotron 3 Nano (GPT-OSS 20B: 48 2880)
// Two GTX 10 cards. Writing straight into the other card needs peer access (under Windows: SLI switched on), without it those rows are left out. No waiting kernel can hang longer than 0.2 s.
#include <cuda_runtime.h>
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <vector>
#define CK(x) do { cudaError_t e_ = (x); if (e_ != cudaSuccess) { printf("CUDA error: %s, line %d\n", cudaGetErrorString(e_), __LINE__); exit(1); } } while (0)

static const int NMAX = 8192, BLOCKS = 8, STEPS = 13, FLAG_STRIDE = 16;
struct State { int epoch; int broken; };

__global__ void tick(State * s) { s->epoch += 1; }
__global__ void reset(float * x, int n, const State * s) {
    for (int i = blockIdx.x * blockDim.x + threadIdx.x; i < n; i += gridDim.x * blockDim.x) x[i] = (float) (i % 1000 + s->epoch % 1000);
}
__global__ void step(float * x, int n, float mul, float add) {
    for (int i = blockIdx.x * blockDim.x + threadIdx.x; i < n; i += gridDim.x * blockDim.x) x[i] = x[i] * mul + add;
}
__global__ void busy(int us) { const long long t = clock64(); while (clock64() - t < 2000LL * us) { } }

// waits at most 0.2 s in total, then gives up for good (the result check shows it)
static __device__ bool give_up(long long t0, State * s) {
    if (*(volatile int *) &s->broken) return true;
    if (clock64() - t0 > 400000000LL) { *(volatile int *) &s->broken = 1; return true; }
    return false;
}

// the way patch 1 does it: through the PC's memory, one flag per block
__global__ void sum_host(float * x, int n, float * mine, const float * other, int * fmine, const int * fother, State * s, int k, int segs) {
    const int token = s->epoch * segs + k + 1, slot = token & 1, id = blockIdx.x * blockDim.x + threadIdx.x, all = gridDim.x * blockDim.x;
    mine += slot * NMAX; other += slot * NMAX; fmine += (slot * BLOCKS + blockIdx.x) * FLAG_STRIDE; fother += (slot * BLOCKS + blockIdx.x) * FLAG_STRIDE;
    for (int i = id; i < n; i += all) mine[i] = x[i];
    __threadfence_system(); __syncthreads();
    if (threadIdx.x == 0) {
        *(volatile int *) fmine = token; __threadfence_system();
        const long long t = clock64(); while (*(const volatile int *) fother != token) { if (give_up(t, s)) break; }
    }
    __syncthreads(); __threadfence_system();
    for (int i = id; i < n; i += all) x[i] += *(const volatile float *) &other[i];
}
// straight into the other card: number and counter in one 8-byte write (the LL idea of NCCL and of cwozny, llama.cpp #34618)
__global__ void sum_direct(float * x, int n, uint64_t * peer, const uint64_t * mine, State * s, int k, int segs, int rank) {
    const uint32_t token = (uint32_t) (s->epoch * segs + k + 1); const int slot = token & 1, id = blockIdx.x * blockDim.x + threadIdx.x, all = gridDim.x * blockDim.x;
    peer += slot * NMAX; mine += slot * NMAX;
    for (int i = id; i < n; i += all) *(volatile uint64_t *) &peer[i] = ((uint64_t) token << 32) | (uint32_t) __float_as_int(x[i]);
    const long long t = clock64();
    for (int i = id; i < n; i += all) {
        uint64_t p; while ((uint32_t) ((p = *(const volatile uint64_t *) &mine[i]) >> 32) != token) { if (give_up(t, s)) break; }
        const float o = __int_as_float((int) (uint32_t) p); x[i] = rank == 0 ? x[i] + o : o + x[i];
    }
}

static int SEGS = 52, N = 2688, TOKENS = 300; static bool peer_ok;
struct Card { cudaStream_t st; float * x; State * s; float * host, * hdev; int * flag, * fdev; uint64_t * box; cudaEvent_t ev[2]; } C[2];
enum { HOST, DIRECT, NONE };

static void put_work(int c, int k, int us) {
    if (k == 0) { tick<<<1, 1, 0, C[c].st>>>(C[c].s); reset<<<4, 256, 0, C[c].st>>>(C[c].x, N, C[c].s); }
    for (int j = 0; j < STEPS; j++) step<<<4, 256, 0, C[c].st>>>(C[c].x, N, j == 0 && k > 0 ? 0.5f : 1.0f, j == 0 ? (c ? 1.0f : 3.0f) : 0.0f);
    if (us) busy<<<1, 1, 0, C[c].st>>>(us);
}
static void put_sum(int c, int k, int how) {
    Card & a = C[c], & b = C[1 - c];
    if (how == HOST)   sum_host<<<BLOCKS, 256, 0, a.st>>>(a.x, N, a.hdev, b.hdev, a.fdev, b.fdev, a.s, k, SEGS);
    if (how == DIRECT) sum_direct<<<BLOCKS, 256, 0, a.st>>>(a.x, N, b.box, a.box, a.s, k, SEGS, c);
}
static cudaGraphExec_t record(int c, int from, int to, int us, int how) { // how = NONE: only the work
    cudaGraph_t g; cudaGraphExec_t e; CK(cudaSetDevice(c)); CK(cudaStreamBeginCapture(C[c].st, cudaStreamCaptureModeRelaxed));
    for (int k = from; k < to; k++) { put_work(c, k, us); if (how != NONE) put_sum(c, k, how); }
    CK(cudaStreamEndCapture(C[c].st, &g)); CK(cudaGraphInstantiate(&e, g, 0)); CK(cudaGraphDestroy(g)); return e;
}
static long long wrong_numbers(std::vector<float> & h) {
    long long w = 0;
    for (int c = 0; c < 2; c++) {
        State s; CK(cudaSetDevice(c)); CK(cudaMemcpy(h.data(), C[c].x, N * 4, cudaMemcpyDeviceToHost)); CK(cudaMemcpy(&s, C[c].s, sizeof s, cudaMemcpyDeviceToHost));
        for (int i = 0; i < N; i++) w += h[i] != (float) (2 * (i % 1000 + s.epoch % 1000) + 4 * SEGS); w += s.broken ? 1000000 : 0; }
    return w;
}
static double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

struct Way { const char * name; int group; int how; std::vector<cudaGraphExec_t> g[2]; std::vector<double> T, H; long long wrong; }; // group 0: as now, else pieces per recording with their sums inside

static void token(Way & w) {
    if (w.group) for (size_t r = 0; r < w.g[0].size(); r++) for (int c = 0; c < 2; c++) { CK(cudaSetDevice(c)); CK(cudaGraphLaunch(w.g[c][r], C[c].st)); }
    else for (int k = 0; k < SEGS; k++) {
        for (int c = 0; c < 2; c++) { CK(cudaSetDevice(c)); CK(cudaGraphLaunch(w.g[c][k], C[c].st)); }
        if (w.how == NONE) continue;
        for (int c = 0; c < 2; c++) CK(cudaEventSynchronize(C[c].ev[k & 1]));
        for (int c = 0; c < 2; c++) { CK(cudaSetDevice(c)); put_sum(c, k, w.how); CK(cudaGetLastError()); CK(cudaEventRecord(C[c].ev[k & 1], C[c].st)); } }
}
int main(int argc, char ** argv) {
    int rounds = 12; if (argc > 1) SEGS = atoi(argv[1]); if (argc > 2) N = atoi(argv[2]); if (argc > 3) rounds = atoi(argv[3]);
    int n = 0, p01 = 0, p10 = 0; CK(cudaGetDeviceCount(&n)); if (n < 2 || N < 1 || N > NMAX || SEGS < 2 || SEGS % 2 || rounds < 1) { printf("needs two cards, 1 to %d numbers, an even number of sums and at least one round\n", NMAX); return 1; }
    bool bad = false;
    CK(cudaDeviceCanAccessPeer(&p01, 0, 1)); CK(cudaDeviceCanAccessPeer(&p10, 1, 0)); peer_ok = p01 && p10;
    for (int c = 0; c < 2; c++) { CK(cudaSetDevice(c)); if (peer_ok) CK(cudaDeviceEnablePeerAccess(1 - c, 0)); CK(cudaStreamCreateWithFlags(&C[c].st, cudaStreamNonBlocking));
        CK(cudaMalloc(&C[c].x, NMAX * 4)); CK(cudaMalloc(&C[c].s, sizeof(State))); CK(cudaMalloc(&C[c].box, 2 * NMAX * 8)); for (auto & e : C[c].ev) CK(cudaEventCreateWithFlags(&e, cudaEventDisableTiming));
        CK(cudaHostAlloc((void **) &C[c].host, 2 * NMAX * 4, cudaHostAllocPortable | cudaHostAllocMapped)); CK(cudaHostGetDevicePointer((void **) &C[c].hdev, C[c].host, 0));
        CK(cudaHostAlloc((void **) &C[c].flag, 2 * BLOCKS * FLAG_STRIDE * 4, cudaHostAllocPortable | cudaHostAllocMapped)); CK(cudaHostGetDevicePointer((void **) &C[c].fdev, C[c].flag, 0));
        State z = {0, 0}; CK(cudaMemcpy(C[c].s, &z, sizeof z, cudaMemcpyHostToDevice)); CK(cudaMemset(C[c].box, 0, 2 * NMAX * 8)); for (int i = 0; i < 2 * BLOCKS * FLAG_STRIDE; i++) C[c].flag[i] = 0; }
    printf("%d sums of %d numbers per token, %d small jobs before each, %d rounds of 20 tokens, cards can reach each other: %s\n", SEGS, N, STEPS, rounds, peer_ok ? "yes" : "no"); std::vector<float> h(N);
    for (int us : {60, 120, 180}) {
        std::vector<Way> W = { {"as now, sum through the PC's memory", 0, HOST}, {"as now, sum straight into the other card", 0, DIRECT},
            {"4 pieces per recording, sum through the PC's memory", 4, HOST}, {"4 pieces per recording, sum straight into the other card", 4, DIRECT},
            {"ONE recording, sum through the PC's memory", SEGS, HOST}, {"ONE recording, sum straight into the other card", SEGS, DIRECT}, {"a recording per piece, no sums (the floor)", 0, NONE} };
        if (!peer_ok) for (size_t i = W.size(); i-- > 0;) if (W[i].how == DIRECT) W.erase(W.begin() + i);
        for (auto & w : W) { w.wrong = 0; for (int c = 0; c < 2; c++) for (int k = 0; k < SEGS; k += w.group ? w.group : 1) w.g[c].push_back(record(c, k, std::min(SEGS, k + (w.group ? w.group : 1)), us, w.group ? w.how : NONE)); }
        for (int r = 0; r < rounds; r++) for (size_t q = 0; q < W.size(); q++) { Way & w = W[(q * 3 + r) % W.size()];
            for (int t = 0; t < 22; t++) { const double a = now(); token(w); const double b = now(); for (int c = 0; c < 2; c++) { CK(cudaSetDevice(c)); CK(cudaStreamSynchronize(C[c].st)); }
                const double e = now(); if (t >= 2) { w.T.push_back(e - a); w.H.push_back(b - a); } if (w.how != NONE) w.wrong += wrong_numbers(h); } }
        printf("\nwork per piece %d us (%.1f ms per token)\n", us, us * SEGS / 1000.0);
        for (auto & w : W) { bad |= w.wrong != 0; double m = 0; for (double x : w.T) m += x; m /= w.T.size(); std::sort(w.T.begin(), w.T.end()); std::sort(w.H.begin(), w.H.end()); const size_t s = w.T.size();
            printf("  %-58s middle %6.2f ms   average %6.2f   (%.2f to %.2f)   handing over %5.2f   %s\n", w.name, w.T[s / 2], m, w.T[s / 10], w.T[s * 9 / 10], w.H[s / 2], w.how == NONE ? "-" : w.wrong ? "WRONG NUMBERS" : "all numbers right"); fflush(stdout);
            for (int c = 0; c < 2; c++) for (auto g : w.g[c]) CK(cudaGraphExecDestroy(g)); }
    }
    return bad;
}