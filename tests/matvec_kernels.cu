// The new matrix x vector kernels of patches 3 and 6 (Q6_K, Q4_K, Q4_0, MXFP4, Q8_0) against the stock loop, on random data. One card, a few seconds.
// "differ" must be 0: the new kernels add in the same order, so every result has to match to the last bit.
//   G=/path/to/patched/llama.cpp/ggml
//   nvcc -O3 -arch=sm_61 -std=c++17 -DGGML_CUDA_USE_GRAPHS -I$G/include -I$G/src -I$G/src/ggml-cuda matvec_kernels.cu -o matvec_kernels && ./matvec_kernels
#include "common-arch.cuh"
#include "common-context.cuh"
#include "common-launch.cuh"
#include "common-reduce.cuh"
#include "common-fastdiv.cuh"
#include "common-math.cuh"
#include "unary.cuh"
#include "vecdotq.cuh"
#include "mmvq-staged.cuh"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

#define CK(x) do { cudaError_t e_ = (x); if (e_ != cudaSuccess) { printf("CUDA error: %s, line %d\n", cudaGetErrorString(e_), __LINE__); exit(1); } } while (0)
extern "C" void ggml_abort(const char *, int, const char *, ...) { abort(); } // the headers want it

static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// what mul_mat_vec_q does on GTX 10 cards for one vector: 2 warps, 1 row per block
template <bool q6> __launch_bounds__(64, 1) static __global__ void stock(const void * x_, const block_q8_1 * y_, float * dst_, int nb) {
    const void * __restrict__ x = x_; const block_q8_1 * __restrict__ y = y_; float * __restrict__ dst = dst_; // as in llama.cpp, else the reads are not cached
    const int tid = 32*threadIdx.y + threadIdx.x;
    float t = 0;
    for (int k = tid/16; k < nb; k += 4) {
        const int b = (int) blockIdx.x*nb + k, iqs = 2*(tid%16);
        t += q6 ? vec_dot_q6_K_q8_1(x, &y[k*8], b, iqs) : vec_dot_q4_K_q8_1(x, &y[k*8], b, iqs);
    }
    __shared__ float s[32];
    if (threadIdx.y) s[threadIdx.x] = t;
    __syncthreads();
    if (threadIdx.y) return;
    t += s[threadIdx.x];
    t = warp_reduce_sum<32, true>(t);
    if (threadIdx.x == 0) dst[blockIdx.x] = t;
}

template <class F> static double seconds(F f, int times) {
    f(); CK(cudaDeviceSynchronize());
    const double t = now();
    for (int i = 0; i < times; i++) f();
    CK(cudaDeviceSynchronize());
    CK(cudaGetLastError()); // a kernel that did not start
    return (now() - t)/times;
}

template <bool q6> static long check(const block_q8_1 * y, float * a, float * b) {
    const size_t size = q6 ? sizeof(block_q6_K) : sizeof(block_q4_K);
    std::vector<unsigned char> hx((size_t) 64 << 20);
    for (auto & c : hx) c = rand() >> 7;
    for (size_t i = 0; i + size <= hx.size(); i += size) { // sane scales, the rest stays random
        for (size_t at = q6 ? 208 : 0; at < (q6 ? 210 : 4); at += 2) { const unsigned short d = 0x1800 + rand() % 0x800; memcpy(&hx[i + at], &d, 2); }
    }
    void * x; CK(cudaMalloc(&x, hx.size())); CK(cudaMemcpy(x, hx.data(), hx.size(), cudaMemcpyDefault));

    long bad = 0, zero = 0, numbers = 0, shapes = 0;
    const auto compare = [&](int rows, int cols, int times, bool print) {
        const int nb = cols/QK_K;
        const double gb = (double) rows*nb*size/1e9;
        CK(cudaMemset(a, 0, 1 << 18)); CK(cudaMemset(b, 0, 1 << 18));
        const double t0 = seconds([&] { stock<q6><<<rows, dim3(32, 2)>>>(x, y, a, nb); }, times);
        const double t1 = seconds([&] { (q6 ? mul_mat_vec_q6_K_staged : mul_mat_vec_q4_K_staged)<<<(rows + 7)/8, dim3(32, 8)>>>(x, y, b, nb, nb, rows); }, times);
        std::vector<float> ha(rows), hb(rows);
        CK(cudaMemcpy(ha.data(), a, rows*4, cudaMemcpyDefault)); CK(cudaMemcpy(hb.data(), b, rows*4, cudaMemcpyDefault));
        for (int i = 0; i < rows; i++) { bad += memcmp(&ha[i], &hb[i], 4) != 0; zero += ha[i] == 0.0f; }
        numbers += rows; shapes++;
        if (print) printf("%s  %5d x %5d (%5.1f MB)  stock %3.0f GB/s   new %3.0f GB/s\n", q6 ? "Q6_K" : "Q4_K", rows, cols, gb*1e3, gb/t0, gb/t1);
    };
    const int big[][2] = {{15360, 3840}, {3840, 15360}, {7680, 3840}, {15360, 2048}, {3840, 3840}, {1000, 2304}};
    for (auto & s : big) compare(s[0], s[1], 200, true);
    for (int rows : {1, 2, 3, 7, 8, 9, 15, 16, 17, 63, 100, 1000, 1001, 4095}) for (int cols : {1280, 2304, 2816, 3840, 4096, 5120, 8448, 15360}) compare(rows, cols, 1, false);
    printf("%s  %ld shapes, %ld results: %ld differ, %ld are zero\n\n", q6 ? "Q6_K" : "Q4_K", shapes, numbers, bad, zero);
    CK(cudaFree(x));
    return bad;
}

// ---- the small blocks: Q4_0, MXFP4, Q8_0, plain and one token through some of the experts of a mixture ----

template <ggml_type type> __launch_bounds__(64, 1) static __global__ void stock_small(
        const void * x_, const block_q8_1 * y_, float * dst_, const int32_t * ids_, int nb, int rows, int own) {
    const void * __restrict__ x = x_; const block_q8_1 * __restrict__ y = y_; float * __restrict__ dst = dst_; const int32_t * __restrict__ ids = ids_;
    constexpr int L = staged_small<type>::L;
    const int tid = 32*threadIdx.y + threadIdx.x, at = ((ids ? ids[blockIdx.y] : 0)*rows + (int) blockIdx.x)*nb;
    if (own) y += blockIdx.y*nb;
    float t = 0;
    for (int k = tid/L; k < nb; k += 64/L) {
        if constexpr (type == GGML_TYPE_Q4_0)  t += vec_dot_q4_0_q8_1 (x, &y[k], at + k, 2*(tid%L));
        if constexpr (type == GGML_TYPE_MXFP4) t += vec_dot_mxfp4_q8_1(x, &y[k], at + k, 2*(tid%L));
        if constexpr (type == GGML_TYPE_Q8_0)  t += vec_dot_q8_0_q8_1 (x, &y[k], at + k, 2*(tid%L));
    }
    __shared__ float s[32];
    if (threadIdx.y) s[threadIdx.x] = t;
    __syncthreads();
    if (threadIdx.y) return;
    t += s[threadIdx.x];
    t = warp_reduce_sum<32, true>(t);
    if (threadIdx.x == 0) dst[blockIdx.y*rows + blockIdx.x] = t;
}

template <ggml_type type> static long check_small(const char * name, const block_q8_1 * y, float * a, float * b) {
    typedef staged_small<type> S;
    std::vector<unsigned char> hx((size_t) 320 << 20);
    unsigned long long r = 88172645463325252ull;
    for (size_t i = 0; i + 8 <= hx.size(); i += 8) { r ^= r << 13; r ^= r >> 7; r ^= r << 17; memcpy(&hx[i], &r, 8); }
    for (size_t i = 0; i + S::BS <= hx.size(); i += S::BS) { // sane scales, the rest stays random
        if (type == GGML_TYPE_MXFP4) hx[i] = 110 + hx[i] % 12;
        else { const unsigned short d = 0x1800 + (hx[i] | hx[i + 1] << 8) % 0x800; memcpy(&hx[i], &d, 2); }
    }
    char * x; CK(cudaMalloc(&x, hx.size())); CK(cudaMemcpy(x, hx.data(), hx.size(), cudaMemcpyDefault));
    int32_t * dev_ids; CK(cudaMalloc(&dev_ids, 64));
    cudaStream_t st = nullptr;

    long bad = 0, zero = 0, numbers = 0, shapes = 0;
    const auto compare = [&](int cols, int rows, int experts, int of, int own, int times) {
        const int nb = cols/32, ne = experts ? experts : 1, R = S::rows_per_warp(nb), rb = S::W*R;
        const double gb = (double) rows*nb*S::BS*ne/1e9;
        int32_t ids[16]; for (int i = 0; i < ne; i++) ids[i] = experts ? (i*of/ne + 1) % of : 0;
        CK(cudaMemcpy(dev_ids, ids, 64, cudaMemcpyDefault));
        const int32_t * id = experts ? dev_ids : nullptr;
        CK(cudaMemset(a, 1, 4*rows*ne)); CK(cudaMemset(b, 2, 4*rows*ne));
        const double t0 = seconds([&] { stock_small<type><<<dim3(rows, ne), dim3(32, 2)>>>(x, y, a, id, nb, rows, own); }, times);
        const double t1 = seconds([&] { mul_mat_vec_q_staged<type><<<dim3((rows + rb - 1)/rb, ne), dim3(32, S::W), S::shared(nb), st>>>(
            x, y, b, id, nb, nb, rows, rows*nb, own ? nb : 0, rows, init_fastdiv_values(own ? ne : 1), R); }, times);
        std::vector<float> ha(rows*ne), hb(rows*ne);
        CK(cudaMemcpy(ha.data(), a, ha.size()*4, cudaMemcpyDefault)); CK(cudaMemcpy(hb.data(), b, hb.size()*4, cudaMemcpyDefault));
        for (int i = 0; i < rows*ne; i++) { bad += memcmp(&ha[i], &hb[i], 4) != 0; zero += ha[i] == 0.0f; }
        numbers += rows*ne; shapes++;
        if (times > 1) printf("%s  %6d x %4d%s (%5.1f MB)  stock %3.0f GB/s   new %3.0f GB/s%s\n", name, rows, cols, experts ? ", experts" : "", gb*1e3, gb/t0, gb/t1, S::fits(nb, (long) rows*ne) ? "" : "   (llama.cpp keeps the stock one here)");
    };
    const int big[][5] = {{2880, 1408, 4, 32, 0}, {1408, 2880, 4, 32, 1}, {2688, 896, 6, 128, 0}, {896, 2688, 6, 128, 1}, {2688, 5152, 0, 0, 0}, {3840, 7680, 0, 0, 0}, {8192, 2560, 0, 0, 0}, {2880, 100544, 0, 0, 0}};
    for (auto & s : big) if ((size_t) s[0]/32*s[1]*S::BS*(s[2] ? s[3] : 1) <= hx.size()) compare(s[0], s[1], s[2], s[3], s[4], 100);
    for (int rows : {1, 2, 7, 8, 9, 17, 100, 1001}) for (int cols : {32, 64, 288, 992, 1024, 1056, 1504, 2880, 4096, 4128, 6400, 8192}) { compare(cols, rows, 0, 0, 0, 1); compare(cols, rows, 3, 8, 1, 1); }
    printf("%s  %ld shapes, %ld results: %ld differ, %ld are zero\n\n", name, shapes, numbers, bad, zero);
    CK(cudaFree(x)); CK(cudaFree(dev_ids));
    return bad;
}

int main() {
    std::vector<block_q8_1> hy(6*8192/QK8_1);
    for (auto & b : hy) { const unsigned d = 0x20002000 + rand() % 0x400 + ((rand() % 0x400) << 16); memcpy(&b, &d, 4); for (auto & q : b.qs) q = rand() % 255 - 127; }
    block_q8_1 * y; float * a, * b;
    CK(cudaMalloc(&y, hy.size()*sizeof(block_q8_1))); CK(cudaMemcpy(y, hy.data(), hy.size()*sizeof(block_q8_1), cudaMemcpyDefault));
    CK(cudaMalloc(&a, 1 << 19)); CK(cudaMalloc(&b, 1 << 19));
    const long bad = check<true>(y, a, b) + check<false>(y, a, b) + check_small<GGML_TYPE_Q4_0>("Q4_0 ", y, a, b) + check_small<GGML_TYPE_MXFP4>("MXFP4", y, a, b) + check_small<GGML_TYPE_Q8_0>("Q8_0 ", y, a, b);
    if (cudaGetLastError() != cudaSuccess) { printf("CUDA error\n"); return 1; }
    return bad != 0;
}
