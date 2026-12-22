#!/usr/bin/env bash
# Runs a Go command inside the project's pinned Go toolchain (golang:1.27),
# so the check does not depend on whatever Go version the agent happens to have.
# Module downloads are cached via Buildkite Cache (cluster default cache registry).
set -euo pipefail

CMD="$*"

# Restore the Go module download cache (a miss exits 0 — cold cache is fine).
buildkite-agent cache restore --name gomod

# Run as the same uid/gid as the agent so files written into the checkout stay
# owned by the agent (keeps cache save / checkout cleanup happy). HOME, GOPATH,
# GOMODCACHE and GOCACHE are redirected into the checkout so they are writable
# for a non-root uid and so GOMODCACHE lines up with the cached path.
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$PWD":/src -w /src \
  -e HOME=/src/.cache/home \
  -e GOPATH=/src/.cache/gopath \
  -e GOMODCACHE=/src/.cache/gomod \
  -e GOCACHE=/src/.cache/gobuild \
  -e GOFLAGS=-buildvcs=false \
  golang:1.27 \
  bash -euo pipefail -c "mkdir -p /src/.cache/home /src/.cache/gomod /src/.cache/gobuild; git config --global --add safe.directory /src; ${CMD}"

# Persist the module download cache for later builds.
buildkite-agent cache save --name gomod --force
