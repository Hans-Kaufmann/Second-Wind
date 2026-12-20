// What does it cost to hand out many small kernels, and do CUDA graphs help?
// Two cards, 100 rounds of 13 tiny kernels each, close to what one token needs with -sm tensor.
//   nvcc -O2 -arch=sm_61 launch_cost.cu -o launch_cost -lpthread && ./launch_cost
#include <cuda_runtime.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <thread>
#include <vector>

#define OK(x) do { cudaError_t e = (x); if (e) { printf("%s: %s\n", #x, cudaGetErrorString(e)); exit(1); } } while (0)

static const int SIZE = 65536, PILE = 13, ROUNDS = 100, REPS = 25;
static float * buf[2];
static cudaStream_t stream[2];

__global__ void job(float * p, int n, float a) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) p[i] = p[i] * a + 1.0f;
}

static double now() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
static double median(std::vector<double> v) { std::sort(v.begin(), v.end()); return v[v.size() / 2]; }

static void pile(int d, int k) { for (int i = 0; i < k; i++) job<<<SIZE / 256, 256, 0, stream[d]>>>(buf[d], SIZE, 0.5f); }
static void wait_for_both() { for (int d = 0; d < 2; d++) { OK(cudaSetDevice(d)); OK(cudaStreamSynchronize(stream[d])); } }

static cudaGraphExec_t record(int d, int k) {
    cudaGraph_t graph; cudaGraphExec_t exec;
    OK(cudaSetDevice(d));
    OK(cudaStreamBeginCapture(stream[d], cudaStreamCaptureModeThreadLocal));
    pile(d, k);
    OK(cudaStreamEndCapture(stream[d], &graph));
    OK(cudaGraphInstantiate(&exec, graph, nullptr, nullptr, 0));
    return exec;
}

template <class F> static void measure(const char * name, F hand_out) {
    std::vector<double> launch, total;
    for (int r = 0; r < REPS; r++) {
        wait_for_both();
        const double t = now();
        hand_out();
        launch.push_back(now() - t);
        wait_for_both();
        total.push_back(now() - t);
    }
    printf("%-44s hand-out %6.2f ms, all done after %6.2f ms\n", name, median(launch), median(total));
}

int main() {
    int n = 0; cudaGetDeviceCount(&n);
    if (n < 2) { printf("needs two cards, found %d\n", n); return 1; }
    for (int d = 0; d < 2; d++) {
        OK(cudaSetDevice(d)); OK(cudaMalloc(&buf[d], SIZE * 4)); OK(cudaMemset(buf[d], 0, SIZE * 4));
        OK(cudaStreamCreateWithFlags(&stream[d], cudaStreamNonBlocking));
    }
    cudaGraphExec_t small[2] = { record(0, PILE), record(1, PILE) }, all[2] = { record(0, PILE * ROUNDS), record(1, PILE * ROUNDS) };

    measure("one by one, one thread for both cards", [] {
        for (int r = 0; r < ROUNDS; r++) for (int d = 0; d < 2; d++) { cudaSetDevice(d); pile(d, PILE); } });
    measure("one by one, one thread per card", [] {
        std::vector<std::thread> t;
        for (int d = 0; d < 2; d++) t.emplace_back([d] { cudaSetDevice(d); for (int r = 0; r < ROUNDS; r++) pile(d, PILE); });
        for (auto & x : t) x.join(); });
    measure("graphs of 13 kernels", [&] {
        for (int r = 0; r < ROUNDS; r++) for (int d = 0; d < 2; d++) { cudaSetDevice(d); OK(cudaGraphLaunch(small[d], stream[d])); } });
    measure("one graph of 1300 kernels per card", [&] {
        for (int d = 0; d < 2; d++) { cudaSetDevice(d); OK(cudaGraphLaunch(all[d], stream[d])); } });
}
