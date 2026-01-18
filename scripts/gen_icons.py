import os
import struct
import zlib


def png_solid(path: str, size: int, rgba=(25, 122, 255, 255)) -> None:
    w = h = size
    r, g, b, a = rgba

    row = bytes([0]) + bytes([r, g, b, a]) * w
    raw = row * h
    comp = zlib.compress(raw, level=9)

    def chunk(tag: bytes, data: bytes) -> bytes:
        crc = zlib.crc32(tag)
        crc = zlib.crc32(data, crc) & 0xFFFFFFFF
        return struct.pack("!I", len(data)) + tag + data + struct.pack("!I", crc)

    sig = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack("!IIBBBBB", w, h, 8, 6, 0, 0, 0)  # 8-bit RGBA

    with open(path, "wb") as f:
        f.write(sig)
        f.write(chunk(b"IHDR", ihdr))
        f.write(chunk(b"IDAT", comp))
        f.write(chunk(b"IEND", b""))


def main() -> None:
    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    out_dir = os.path.join(repo_root, "MiddleFree", "Assets.xcassets", "AppIcon.appiconset")
    os.makedirs(out_dir, exist_ok=True)

    for size in [16, 32, 64, 128, 256, 512, 1024]:
        png_solid(os.path.join(out_dir, f"icon_{size}.png"), size)

    print("Generated icons in:", out_dir)


if __name__ == "__main__":
    main()
