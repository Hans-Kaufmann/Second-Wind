// The new Q6_K and Q4_K matrix x vector kernels of patch 3 against the stock loop, on random data. One card, a few seconds.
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

static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// what mul_mat_vec_q does on GTX 10 cards for one vector: 2 warps, 1 row per block
template <bool q6> __launch_bounds__(64, 1) static __global__ void stock(const void * x, const block_q8_1 * y, float * dst, int nb) {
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
    f(); cudaDeviceSynchronize();
    const double t = now();
    for (int i = 0; i < times; i++) f();
    cudaDeviceSynchronize();
    return (now() - t)/times;
}

template <bool q6> static long check(const block_q8_1 * y, float * a, float * b) {
    const size_t size = q6 ? sizeof(block_q6_K) : sizeof(block_q4_K);
    std::vector<unsigned char> hx((size_t) 64 << 20);
    for (auto & c : hx) c = rand() >> 7;
    for (size_t i = 0; i + size <= hx.size(); i += size) { // sane scales, the rest stays random
        for (size_t at = q6 ? 208 : 0; at < (q6 ? 210 : 4); at += 2) { const unsigned short d = 0x1800 + rand() % 0x800; memcpy(&hx[i + at], &d, 2); }
    }
    void * x; cudaMalloc(&x, hx.size()); cudaMemcpy(x, hx.data(), hx.size(), cudaMemcpyDefault);

    long bad = 0, zero = 0, numbers = 0, shapes = 0;
    const auto compare = [&](int rows, int cols, int times, bool print) {
        const int nb = cols/QK_K;
        const double gb = (double) rows*nb*size/1e9;
        cudaMemset(a, 0, 1 << 18); cudaMemset(b, 0, 1 << 18);
        const double t0 = seconds([&] { stock<q6><<<rows, dim3(32, 2)>>>(x, y, a, nb); }, times);
        const double t1 = seconds([&] { (q6 ? mul_mat_vec_q6_K_staged : mul_mat_vec_q4_K_staged)<<<(rows + 7)/8, dim3(32, 8)>>>(x, y, b, nb, nb, rows); }, times);
        std::vector<float> ha(rows), hb(rows);
        cudaMemcpy(ha.data(), a, rows*4, cudaMemcpyDefault); cudaMemcpy(hb.data(), b, rows*4, cudaMemcpyDefault);
        for (int i = 0; i < rows; i++) { bad += memcmp(&ha[i], &hb[i], 4) != 0; zero += ha[i] == 0.0f; }
        numbers += rows; shapes++;
        if (print) printf("%s  %5d x %5d (%5.1f MB)  stock %3.0f GB/s   new %3.0f GB/s\n", q6 ? "Q6_K" : "Q4_K", rows, cols, gb*1e3, gb/t0, gb/t1);
    };
    const int big[][2] = {{15360, 3840}, {3840, 15360}, {7680, 3840}, {15360, 1920}, {3840, 3840}, {1000, 2304}};
    for (auto & s : big) compare(s[0], s[1], 200, true);
    for (int rows : {1, 2, 3, 7, 8, 9, 15, 16, 17, 63, 100, 1000, 1001, 4095}) for (int cols : {1280, 2304, 2816, 3840, 4096, 5120, 8448, 15360}) compare(rows, cols, 1, false);
    printf("%s  %ld shapes, %ld results: %ld differ, %ld are zero\n\n", q6 ? "Q6_K" : "Q4_K", shapes, numbers, bad, zero);
    cudaFree(x);
    return bad;
}

int main() {
    std::vector<block_q8_1> hy(15360/QK8_1);
    for (auto & b : hy) { const unsigned d = 0x2000 + rand() % 0x400; memcpy(&b, &d, 4); for (auto & q : b.qs) q = rand() % 255 - 127; }
    block_q8_1 * y; float * a, * b;
    cudaMalloc(&y, hy.size()*sizeof(block_q8_1)); cudaMemcpy(y, hy.data(), hy.size()*sizeof(block_q8_1), cudaMemcpyDefault);
    cudaMalloc(&a, 1 << 18); cudaMalloc(&b, 1 << 18);
    const long bad = check<true>(y, a, b) + check<false>(y, a, b);
    if (cudaGetLastError() != cudaSuccess) { printf("CUDA error\n"); return 1; }
    return bad != 0;
}
