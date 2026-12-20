// The new Q6_K matrix x vector kernel of patch 3 against the stock loop, on random data. One card, a few seconds.
// "differ" must be 0: the new kernel adds in the same order, so every result has to match to the last bit.
//   G=/path/to/patched/llama.cpp/ggml
//   nvcc -O3 -arch=sm_61 -std=c++17 -DGGML_CUDA_USE_GRAPHS -I$G/include -I$G/src -I$G/src/ggml-cuda q6k_kernel.cu -o q6k_kernel && ./q6k_kernel
#include "common-arch.cuh"
#include "common-context.cuh"
#include "common-launch.cuh"
#include "common-reduce.cuh"
#include "common-fastdiv.cuh"
#include "common-math.cuh"
#include "unary.cuh"
#include "vecdotq.cuh"
#include "mmvq-q6k-staged.cuh"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

static double now() { return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count(); }

// what mul_mat_vec_q does on GTX 10 cards for one vector: 2 warps, 1 row per block
__launch_bounds__(64, 1) static __global__ void stock(const void * x, const block_q8_1 * y, float * dst, int nb) {
    const int tid = 32*threadIdx.y + threadIdx.x;
    float t = 0;
    for (int k = tid/16; k < nb; k += 4) t += vec_dot_q6_K_q8_1(x, &y[k*8], (int) blockIdx.x*nb + k, 2*(tid%16));
    __shared__ float s[32];
    if (threadIdx.y) s[threadIdx.x] = t;
    __syncthreads();
    if (threadIdx.y) return;
    t += s[threadIdx.x];
    t = warp_reduce_sum<32, true>(t);
    if (threadIdx.x == 0) dst[blockIdx.x] = t;
}

template <class F> static double seconds(F f) {
    f(); cudaDeviceSynchronize();
    const double t = now();
    for (int i = 0; i < 200; i++) f();
    cudaDeviceSynchronize();
    return (now() - t)/200;
}

int main() {
    const int shapes[][2] = {{15360, 3840}, {3840, 15360}, {7680, 3840}, {15360, 1920}, {3840, 3840}, {1001, 2304}};
    std::vector<unsigned char> hx((size_t) 64 << 20);
    for (auto & c : hx) c = rand() >> 7;
    for (size_t i = 0; i + sizeof(block_q6_K) <= hx.size(); i += sizeof(block_q6_K)) { const unsigned short d = 0x1800 + rand() % 0x800; memcpy(&hx[i + 208], &d, 2); }
    std::vector<block_q8_1> hy(15360/QK8_1);
    for (auto & b : hy) { const unsigned d = 0x2000 + rand() % 0x400; memcpy(&b, &d, 4); for (auto & q : b.qs) q = rand() % 255 - 127; }

    void * x; block_q8_1 * y; float * a, * b;
    cudaMalloc(&x, hx.size()); cudaMemcpy(x, hx.data(), hx.size(), cudaMemcpyDefault);
    cudaMalloc(&y, hy.size()*sizeof(block_q8_1)); cudaMemcpy(y, hy.data(), hy.size()*sizeof(block_q8_1), cudaMemcpyDefault);
    cudaMalloc(&a, 1 << 18); cudaMalloc(&b, 1 << 18);

    int bad_total = 0;
    for (auto & s : shapes) {
        const int rows = s[0], nb = s[1]/QK_K;
        const double gb = (double) rows*nb*sizeof(block_q6_K)/1e9;
        cudaMemset(a, 0, 1 << 18); cudaMemset(b, 0, 1 << 18);
        const double t0 = seconds([&] { stock<<<rows, dim3(32, 2)>>>(x, y, a, nb); });
        const double t1 = seconds([&] { mul_mat_vec_q6_K_staged<false><<<(rows + 7)/8, dim3(32, 8)>>>(x, nullptr, y, b, nb, nb, rows, GGML_GLU_OP_GEGLU, 0.0f); });
        std::vector<float> ha(rows), hb(rows);
        cudaMemcpy(ha.data(), a, rows*4, cudaMemcpyDefault); cudaMemcpy(hb.data(), b, rows*4, cudaMemcpyDefault);
        int bad = 0, zero = 0;
        for (int i = 0; i < rows; i++) { bad += memcmp(&ha[i], &hb[i], 4) != 0; zero += ha[i] == 0.0f; }
        bad_total += bad;
        printf("%5d x %5d (%5.1f MB)  stock %3.0f GB/s   new %3.0f GB/s   %d of %d differ, %d are zero\n", rows, s[1], gb*1e3, gb/t0, gb/t1, bad, rows, zero);
    }
    if (cudaGetLastError() != cudaSuccess) { printf("CUDA error\n"); return 1; }
    return bad_total != 0;
}
