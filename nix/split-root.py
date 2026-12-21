import fnmatch
import os
import re
import shutil
import subprocess
import sys

MACHO_MAGICS = {
    b"\xfe\xed\xfa\xce",
    b"\xce\xfa\xed\xfe",
    b"\xfe\xed\xfa\xcf",
    b"\xcf\xfa\xed\xfe",
    b"\xca\xfe\xba\xbe",
    b"\xbe\xba\xfe\xca",
}
DEV_SUBDIRS = (
    "include",
    "lib/pkgconfig",
    "share/pkgconfig",
    "lib/cmake",
    "share/cmake",
    "share/aclocal",
    "share/man/man3",
)
SONAME_RE = re.compile(r"\.\d+$")


def iter_entries(root, rel_prefix=""):
    dirs, items = [], []
    with os.scandir(root) as entries:
        for entry in entries:
            if entry.is_dir(follow_symlinks=False):
                dirs.append(entry)
            else:
                items.append(entry)
    for entry in sorted(items, key=lambda e: e.name):
        yield entry, f"{rel_prefix}{entry.name}"
    for entry in sorted(dirs, key=lambda e: e.name):
        yield from iter_entries(entry.path, f"{rel_prefix}{entry.name}/")


def is_macho(entry):
    if not entry.is_file(follow_symlinks=False):
        return False
    try:
        with open(entry.path, "rb") as f:
            return f.read(4) in MACHO_MAGICS
    except OSError:
        return False


def direct_child(rel, dir_prefix):
    if rel.startswith(dir_prefix):
        name = rel[len(dir_prefix):]
        if "/" not in name:
            return name
    return None


def is_dylib_name(name):
    return bool(name and name.startswith("lib") and name.endswith(".dylib"))


def matches_any(rel, patterns):
    return any(
        rel == pat or rel.startswith(f"{pat}/") or fnmatch.fnmatch(rel, pat)
        for pat in patterns
    )


def parse_paths(arg):
    return [p for raw in arg.split(":") if (p := raw.strip("/"))]


def collect_runtime_dylib_paths(entries, objdump_bin):
    referenced = set()
    for entry, _ in entries:
        if not is_macho(entry):
            continue
        out = subprocess.run(
            [objdump_bin, "--macho", "--dylibs-used", entry.path],
            capture_output=True,
            text=True,
        ).stdout
        for line in out.splitlines()[1:]:
            dylib = line.strip().split(" (", 1)[0].strip()
            if dylib.startswith("/"):
                referenced.add(dylib.lstrip("/"))
    return referenced


def is_linker_dylib_symlink(entry, rel, lib_name, referenced_dylibs):
    if not is_dylib_name(lib_name) or not entry.is_symlink():
        return False
    if rel in referenced_dylibs:
        return False
    target_base = os.path.basename(os.readlink(entry.path))
    if not target_base.endswith(".dylib"):
        return False
    if SONAME_RE.search(lib_name.removesuffix(".dylib")):
        return False
    return len(target_base) > len(lib_name)


def copy_entry(entry, dst, created_dirs):
    dst_dir = os.path.dirname(dst)
    if dst_dir not in created_dirs:
        os.makedirs(dst_dir, exist_ok=True)
        created_dirs.add(dst_dir)
    if entry.is_symlink():
        os.symlink(os.readlink(entry.path), dst)
    else:
        shutil.copy2(entry.path, dst, follow_symlinks=False)


def main():
    src_root, dst_root, mode = sys.argv[1:4]  # "main", "lib", "dev"
    prefix = sys.argv[4].strip("/")
    split_lib = sys.argv[5] == "1"
    split_dev = sys.argv[6] == "1"
    dev_paths = parse_paths(sys.argv[7]) if len(sys.argv) > 7 else []
    lib_paths = parse_paths(sys.argv[8]) if len(sys.argv) > 8 else []
    objdump_bin = sys.argv[9] if len(sys.argv) > 9 and sys.argv[9] else None

    lib_dir = f"{prefix}/lib/"
    bin_dir = f"{prefix}/bin/"
    dev_prefixes = tuple(f"{prefix}/{d}/" for d in DEV_SUBDIRS)

    referenced_dylibs = set()
    if split_dev and objdump_bin:
        entries = list(iter_entries(src_root))
        if any(
            entry.is_symlink() and is_dylib_name(direct_child(rel, lib_dir))
            for entry, rel in entries
        ):
            referenced_dylibs = collect_runtime_dylib_paths(entries, objdump_bin)
    else:
        entries = iter_entries(src_root)

    def is_dev(entry, rel, lib_name):
        if matches_any(rel, dev_paths) or rel.startswith(dev_prefixes):
            return True
        if lib_name and lib_name.endswith(".a"):
            return True
        bin_name = direct_child(rel, bin_dir)
        if bin_name and bin_name.endswith("-config") and bin_name != "pkg-config":
            if not is_macho(entry):
                return True
        return is_linker_dylib_symlink(entry, rel, lib_name, referenced_dylibs)

    os.makedirs(dst_root, exist_ok=True)
    created_dirs = set()
    copied = 0

    for entry, rel in entries:
        lib_name = direct_child(rel, lib_dir)
        if split_dev and is_dev(entry, rel, lib_name):
            target = "dev"
        elif split_lib and (matches_any(rel, lib_paths) or is_dylib_name(lib_name)):
            target = "lib"
        else:
            target = "main"

        if target == mode:
            copy_entry(entry, os.path.join(dst_root, rel), created_dirs)
            copied += 1

    print(f"split-root [{mode}]: copied {copied} entries into {dst_root}")


if __name__ == "__main__":
    main()
