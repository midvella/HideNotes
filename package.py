#!/usr/bin/env python3
"""Build the KDE widget and project source archives from the current checkout."""

import argparse
import json
from pathlib import Path
from tempfile import NamedTemporaryFile
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


ROOT = Path(__file__).resolve().parent
ZIP_DATE = (1980, 1, 1, 0, 0, 0)
COMPATIBILITY_IDS = ("com.kawela.hidenotes", "com.kawela.notedeck")


def files_in(folder):
    for path in (ROOT / folder).rglob("*"):
        parts = path.relative_to(ROOT).parts
        if any(part.startswith(".") or part == "__pycache__" for part in parts):
            continue
        if path.is_file() and not path.is_symlink() and path.suffix not in {".orig", ".rej", ".pyc"}:
            yield path


def write_archive(destination, paths, metadata):
    destination.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=destination.parent, delete=False) as temp:
        temporary_path = Path(temp.name)
    try:
        with ZipFile(temporary_path, "w") as archive:
            for path in sorted(paths):
                name = path.relative_to(ROOT).as_posix()
                member = ZipInfo(name, ZIP_DATE)
                member.create_system = 3
                member.external_attr = (0o100755 if name == "install.sh" else 0o100644) << 16
                archive.writestr(
                    member, metadata if name == "metadata.json" else path.read_bytes(),
                    compress_type=ZIP_DEFLATED, compresslevel=9,
                )
        temporary_path.chmod(0o644)
        temporary_path.replace(destination)
    finally:
        temporary_path.unlink(missing_ok=True)
    print(destination)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compat-id", choices=COMPATIBILITY_IDS)
    parser.add_argument("--output", type=Path, help="destination for the compatibility package")
    args = parser.parse_args()
    if bool(args.compat_id) != bool(args.output):
        parser.error("--compat-id and --output must be used together")

    metadata_file = ROOT / "metadata.json"
    metadata = metadata_file.read_bytes()
    widget_files = [metadata_file, ROOT / "LICENSE", *files_in("contents")]
    if args.compat_id:
        package = json.loads(metadata)
        package["KPlugin"]["Id"] = args.compat_id
        write_archive(args.output, widget_files, (json.dumps(package, indent=2, ensure_ascii=False) + "\n").encode())
        return

    write_archive(ROOT / "dist" / "hidenotes.plasmoid", widget_files, metadata)
    source_files = [
        *widget_files, ROOT / "install.sh", ROOT / "package.py", ROOT / "README.md",
        ROOT / ".gitignore", *files_in("docs"), *files_in("tests"),
    ]
    write_archive(ROOT / "hidenotes.zip", source_files, metadata)


if __name__ == "__main__":
    main()
