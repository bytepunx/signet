#!/usr/bin/env sh
# Behavior tests for the Python client, run inside Docker so nothing is
# installed on the host. Generates the stubs with scripts/buf-generate.sh
# (gitignored under client-python/src/signet and src/admin), then with
# client-python/ mounted at /app in python:3.10, the lowest version
# pyproject.toml supports: creates a virtualenv outside the mount, installs the
# package with its dev and workload extras, and runs pytest. It then builds the
# sdist and wheel outside the mount, checks them with
# scripts/check-client-python-dist.sh, and imports the installed wheel from a
# clean virtualenv, so a packaging fault fails here and not at release. The pip
# cache lives in the named volume signet-client-python-pip.
#
#   scripts/test-client-python.sh                 # pytest and the package check
#   scripts/test-client-python.sh python -m pytest -k watch   # any other command
set -eu
cd "$(dirname "$0")/.."

image="python:3.10-slim"

echo "test-client-python.sh: generating stubs"
scripts/buf-generate.sh client-python

if [ "$#" -gt 0 ]; then
  cmd="$*"
  check_dist=0
else
  cmd="pytest"
  check_dist=1
fi

echo "test-client-python.sh: installing and running ${cmd}"
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$(pwd)/client-python:/app" \
  -v signet-client-python-pip:/pip-cache \
  -v "$(pwd)/scripts/check-client-python-dist.sh:/check-client-python-dist.sh:ro" \
  -e CHECK_DIST="${check_dist}" \
  -w /app \
  -e HOME=/tmp \
  -e PIP_CACHE_DIR=/pip-cache \
  -e PIP_DISABLE_PIP_VERSION_CHECK=1 \
  -e PYTHONDONTWRITEBYTECODE=1 \
  -e PYTEST_ADDOPTS="-p no:cacheprovider" \
  "${image}" sh -euc '
    python -m venv /tmp/venv
    . /tmp/venv/bin/activate
    pip install -q -e ".[dev,workload]"
    "$@"
    [ "${CHECK_DIST}" = 1 ] || exit 0
    echo "test-client-python.sh: building and checking the sdist and wheel"
    pip install -q build
    python -m build --outdir /tmp/dist >/tmp/build.log 2>&1 || { cat /tmp/build.log >&2; exit 1; }
    sh /check-client-python-dist.sh /tmp/dist
    deactivate
    python -m venv /tmp/wheel-venv
    /tmp/wheel-venv/bin/pip install -q /tmp/dist/*.whl
    cd /tmp
    /tmp/wheel-venv/bin/python -c "import signet_client, signet.v1.secrets_pb2_grpc, admin.v1.admin_pb2_grpc"
    echo "test-client-python.sh: the installed wheel imports"
  ' sh ${cmd}
