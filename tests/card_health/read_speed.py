"""How fast does each card read its own memory? Windows, WSL2 or Linux, needs only Python and the NVIDIA driver.

usage: python3 read_speed.py

Why: one of our cards got stuck at 50 GB/s in the middle of a test, with normal clocks, normal arithmetic and no
errors. Every two-card number was wrong until the PC was restarted. Run this before you trust a benchmark.
Two healthy 1080 Ti here: about 290 GB/s with 4-byte reads and 370 GB/s with 16-byte reads over 1024 MB.
"""
import ctypes as C
import os
import time

HERE = os.path.dirname(os.path.abspath(__file__))


def load_cuda():
    for name in (["nvcuda.dll"] if os.name == "nt" else ["/usr/lib/wsl/lib/libcuda.so.1", "libcuda.so.1"]):
        try:
            return C.WinDLL(name) if os.name == "nt" else C.CDLL(name)
        except OSError:
            pass
    raise SystemExit("no NVIDIA driver found")


cu = load_cuda()


def ok(result, what):
    if result:
        raise SystemExit("%s: CUDA error %d" % (what, result))


ok(cu.cuInit(0), "init")
with open(os.path.join(HERE, "rdonly.ptx"), "rb") as f:
    ptx = f.read() + b"\0"
count = C.c_int()
cu.cuDeviceGetCount(C.byref(count))

for i in range(count.value):
    dev, ctx, mod, buf, out = C.c_int(), C.c_void_p(), C.c_void_p(), C.c_uint64(), C.c_uint64()
    bus = C.create_string_buffer(32)
    cu.cuDeviceGet(C.byref(dev), i)
    cu.cuDeviceGetPCIBusId(bus, 32, dev)
    ok(cu.cuCtxCreate_v2(C.byref(ctx), 0, dev), "context")
    ok(cu.cuModuleLoadData(C.byref(mod), ptx), "module")
    ok(cu.cuMemAlloc_v2(C.byref(buf), C.c_size_t(1 << 30)), "1 GB of memory")
    ok(cu.cuMemAlloc_v2(C.byref(out), C.c_size_t(1 << 20)), "memory")
    ok(cu.cuMemsetD32_v2(buf, 1, C.c_size_t(1 << 28)), "fill")
    results = []
    for name, width in (("rd4", 4), ("rd16", 16)):
        func = C.c_void_p()
        ok(cu.cuModuleGetFunction(C.byref(func), mod, name.encode()), "function")
        for mb in (8, 1024):
            loops = 4096 // mb
            args = [C.c_uint64(buf.value), C.c_uint64(out.value), C.c_uint64((mb << 20) // width), C.c_int(loops)]
            params = (C.c_void_p * 4)(*[C.cast(C.pointer(a), C.c_void_p) for a in args])
            best = 1e9
            for _ in range(4):
                start = time.perf_counter()
                ok(cu.cuLaunchKernel(func, 448, 1, 1, 512, 1, 1, 0, None, params, None), "launch")
                ok(cu.cuCtxSynchronize(), "wait")
                best = min(best, time.perf_counter() - start)
            results.append("%d-byte reads over %d MB: %4.0f" % (width, mb, (mb << 20) * loops / best / 1e9))
    print("card %s | %s GB/s" % (bus.value.decode(), " | ".join(results)))
    cu.cuCtxDestroy_v2(ctx)
