#!/usr/bin/env bash
set -uo pipefail

PASS=0
FAIL=0

check() {
local label="$1"
shift
if "$@" >/dev/null 2>&1; then
echo "[PASS] $label"
PASS=$((PASS + 1))
else
echo "[FAIL] $label"
FAIL=$((FAIL + 1))
fi
}

check "kubectl can list namespaces" kubectl get namespaces
check "kubectl can list pods across namespaces" kubectl get pods -A
check "Docker daemon accessible without sudo" docker ps
check "Docker info reports Server Version" bash -c 'docker info | grep -qi "server version"'

echo "--- Summary: ${PASS} passed, ${FAIL} failed ---"
[ "$FAIL" -eq 0 ]
