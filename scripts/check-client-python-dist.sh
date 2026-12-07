#!/usr/bin/env sh
# Checks that the built signet-client sdist and wheel hold the generated stubs
# and the wrapper package. The stubs are gitignored and the build backend leaves
# out what git ignores, so a distribution without them builds and passes twine
# check but cannot be imported. Run by scripts/test-client-python.sh and by
# release-client-python.yml before anything is published.
#
#   scripts/check-client-python-dist.sh client-python/dist
set -eu

if [ "$#" -ne 1 ]; then
  echo "check-client-python-dist.sh: usage: scripts/check-client-python-dist.sh <dist-dir>" >&2
  exit 2
fi

python3 -I - "$1" <<'PY'
import glob
import sys
import tarfile
import zipfile

dist = sys.argv[1]
wanted = [
    "signet/v1/secrets_pb2.py",
    "signet/v1/secrets_pb2_grpc.py",
    "admin/v1/admin_pb2.py",
    "admin/v1/admin_pb2_grpc.py",
    "signet_client/__init__.py",
]


def wheel_files(path):
    with zipfile.ZipFile(path) as archive:
        return set(archive.namelist())


def sdist_files(path):
    # Every member sits under <name>-<version>/src/.
    with tarfile.open(path) as archive:
        names = (n.split("/", 1)[-1] for n in archive.getnames())
        return {n[len("src/"):] for n in names if n.startswith("src/")}


failed = False
for pattern, files in (("*.whl", wheel_files), ("*.tar.gz", sdist_files)):
    found = glob.glob(f"{dist}/{pattern}")
    if len(found) != 1:
        print(f"check-client-python-dist.sh: {dist} holds {len(found)} {pattern} files; build one into an empty folder", file=sys.stderr)
        failed = True
        continue
    held = files(found[0])
    for name in wanted:
        if name not in held:
            print(f"check-client-python-dist.sh: {found[0]} lacks {name}; see the hatch build settings in client-python/pyproject.toml and run scripts/buf-generate.sh client-python first", file=sys.stderr)
            failed = True

if failed:
    sys.exit(1)
print(f"check-client-python-dist.sh: the sdist and wheel in {dist} hold the stubs and signet_client")
PY
