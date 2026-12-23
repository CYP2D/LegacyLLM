import random
import struct
import math

random.seed(42)

def reference(b):
    h = b[:32]
    q = b[32:96]
    d = struct.unpack_from("<e", b, 108)[0]

    a, c, t = struct.unpack_from("<III", b, 96)

    m1 = 0x03030303
    m2 = 0x0f0f0f0f

    aux = [
        (a & m2) | (((t >> 0) & m1) << 4),
        (c & m2) | (((t >> 2) & m1) << 4),
        ((a >> 4) & m2) | (((t >> 4) & m1) << 4),
        ((c >> 4) & m2) | (((t >> 6) & m1) << 4)
    ]

    scales = struct.pack("<IIII", *aux)
    out = []

    for n in range(2):
        for j in range(4):
            m = 1 << (4*n+j)

            for l in range(32):
                s = 8*n+2*j+l//16
                v = ((q[32*n+l] >> (2*j)) & 3)
                v -= 0 if h[l] & m else 4
                out.append(d*(scales[s]-32)*v)

    return out

def patched(b, e):
    i = e//16
    n = e//128
    j = (e%128)//32
    l = e%32

    sc = b[96:108]

    low = sc[i]&15 if i<8 else sc[i-8]>>4
    high = (sc[8+i%4]>>(2*(i//4)))&3

    scale = (low | (high<<4))-32

    q = (b[32+32*n+l]>>(2*j))&3
    m = 1<<(4*n+j)
    v = q-(0 if b[l]&m else 4)

    d = struct.unpack_from("<e",b,108)[0]

    return d*scale*v

tested = 0
max_error = 0.0

for _ in range(10000):
    b = bytearray(random.getrandbits(8)
                  for _ in range(110))

    d = struct.unpack_from("<e",b,108)[0]

    if not math.isfinite(d):
        continue

    expected = reference(b)

    for e in range(256):
        actual = patched(b,e)
        error = abs(expected[e]-actual)
        max_error = max(max_error,error)

        if error != 0:
            raise RuntimeError(
                f"Mismatch at value {e}: "
                f"{expected[e]} != {actual}"
            )

        tested += 1

print("Q3_K FORMULA VALIDATION PASSED")
print("Values tested:",tested)
print("Maximum absolute error:",max_error)
