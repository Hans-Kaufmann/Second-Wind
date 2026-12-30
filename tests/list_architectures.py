# Lists which GPU generations the CUDA code inside a file was built for (sm_61 = GTX 1080 Ti, sm_86 = RTX 30).
#   python3 list_architectures.py FILE...
# Only reads bytes, never loads or runs anything. Takes .whl/.zip or plain libraries.
import sys, re, struct, zipfile, collections

FAT = bytes.fromhex("50ed55ba")
KIND = {1: "PTX", 2: "machine code"}

def scan(name, b):
    found = collections.Counter()
    odd = 0
    i = b.find(FAT)
    boxes = 0
    while i != -1:
        magic, ver, hsize, size = struct.unpack_from("<IHHQ", b, i)
        if ver == 1 and hsize == 16 and 0 < size <= len(b) - i - 16:
            boxes += 1
            p, end = i + 16, i + 16 + size
            while p + 64 <= end:
                kind, _, eh, psize = struct.unpack_from("<HHIQ", b, p)
                arch = struct.unpack_from("<I", b, p + 28)[0]
                if kind not in KIND or eh < 32 or eh > 4096 or psize > end - p:
                    odd += 1
                    break
                found[(KIND[kind], arch)] += 1
                p += eh + psize
            i = b.find(FAT, end)
        else:
            i = b.find(FAT, i + 4)
    # every cubin that is not packed, inside the fat boxes or outside
    bare = collections.Counter()
    j = b.find(b"\x7fELF\x02\x01")
    while j != -1:
        if j + 52 <= len(b) and struct.unpack_from("<H", b, j + 18)[0] == 190:
            bare[struct.unpack_from("<I", b, j + 48)[0] & 0xFF] += 1
        j = b.find(b"\x7fELF\x02\x01", j + 6)
    text = collections.Counter(m.group(1).decode() for m in re.finditer(rb"\.target\s+(sm_\d+)", b)) # PTX left in as plain text
    if boxes or bare or text:
        print(f"\n{name}  ({len(b)/1e6:.0f} MB, {boxes} CUDA boxes, {odd} unreadable)")
        for (k, a), n in sorted(found.items(), key=lambda x: (x[0][1], x[0][0])):
            print(f"   sm_{a:<4} {k:<13} {n}")
        if bare:
            print("   all cubins, also outside the boxes:", dict(sorted(bare.items())))
        if text:
            print("   PTX as plain text:", dict(text))

for path in sys.argv[1:]:
    if path.endswith((".whl", ".zip")):
        z = zipfile.ZipFile(path)
        print("damaged member:", z.testzip())
        for inf in z.infolist():
            if inf.file_size > 20000 and inf.filename.lower().endswith((".dll", ".pyd", ".lib", ".so", ".exe", ".bin")):
                scan(inf.filename, z.read(inf))
        print("\nlibraries inside:")
        for inf in z.infolist():
            if inf.file_size > 1_000_000:
                print(f"   {inf.file_size/1e6:8.1f} MB  {inf.filename}")
    else:
        with open(path, "rb") as f:
            scan(path, f.read())
