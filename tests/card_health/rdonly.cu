// The two reading kernels used by read_speed.py. rdonly.ptx is made from this file:
//   nvcc -O3 -arch=sm_60 -ptx rdonly.cu -o rdonly.ptx, then .version set to 6.0 by hand for older drivers
extern "C" __global__ void rd16(const uint4 * in, unsigned * out, unsigned long long n, int loops) {
    unsigned s = 0;
    for (int l = 0; l < loops; l++)
        for (size_t i = (size_t) blockIdx.x * blockDim.x + threadIdx.x; i < n; i += (size_t) gridDim.x * blockDim.x) { uint4 v = in[i]; s += v.x ^ v.w; }
    out[(blockIdx.x * blockDim.x + threadIdx.x) & 262143] = s;
}

extern "C" __global__ void rd4(const unsigned * in, unsigned * out, unsigned long long n, int loops) {
    unsigned s = 0;
    for (int l = 0; l < loops; l++)
        for (size_t i = (size_t) blockIdx.x * blockDim.x + threadIdx.x; i < n; i += (size_t) gridDim.x * blockDim.x) s += in[i];
    out[(blockIdx.x * blockDim.x + threadIdx.x) & 262143] = s;
}
