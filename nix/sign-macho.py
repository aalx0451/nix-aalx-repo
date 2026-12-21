import os
import subprocess
import sys

MACHO_MAGICS = {
    b"\xfe\xed\xfa\xce": "big",     # MH_MAGIC
    b"\xce\xfa\xed\xfe": "little",  # MH_CIGAM
    b"\xfe\xed\xfa\xcf": "big",     # MH_MAGIC_64
    b"\xcf\xfa\xed\xfe": "little",  # MH_CIGAM_64
}
FAT_MAGICS = {b"\xca\xfe\xba\xbe", b"\xbe\xba\xfe\xca"}
SIGNABLE_FILETYPES = {2, 6, 7, 8, 11}  # EXECUTE, DYLIB, DYLINKER, BUNDLE, KEXT_BUNDLE


def iter_files(root):
    dirs, files = [], []
    with os.scandir(root) as entries:
        for entry in entries:
            if entry.is_file(follow_symlinks=False):
                files.append(entry.path)
            elif entry.is_dir(follow_symlinks=False):
                dirs.append(entry.path)
    yield from sorted(files)
    for d in sorted(dirs):
        yield from iter_files(d)


def is_signable_macho(header):
    if len(header) < 16:
        return False
    magic = header[:4]
    if endian := MACHO_MAGICS.get(magic):
        return int.from_bytes(header[12:16], endian) in SIGNABLE_FILETYPES
    if magic in FAT_MAGICS:
        return 1 <= int.from_bytes(header[4:8], "big") <= 16
    return False


def main():
    ldid_bin, root = sys.argv[1], sys.argv[2]
    strip_bin = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] else None
    count = 0

    for path in iter_files(root):
        try:
            with open(path, "rb") as f:
                header = f.read(16)
        except OSError:
            continue

        if header.startswith(b"\x7fELF"):
            raise SystemExit(f"ERROR: Found ELF binary in iOS package: {path}")
        if not is_signable_macho(header):
            continue

        if strip_bin:
            subprocess.run([strip_bin, "-x", path], check=True)
        subprocess.run([ldid_bin, "-S", path], check=True)
        count += 1

    action = f"Stripped {count} and signed" if strip_bin else "Signed"
    print(f"{action} {count} Mach-O binaries under {root}")


if __name__ == "__main__":
    main()
