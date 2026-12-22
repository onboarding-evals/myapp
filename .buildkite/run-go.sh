#!/usr/bin/env bash
# Runs a Go command inside the project's pinned Go toolchain (golang:1.27), so
# each check uses the project's Go version regardless of what the agent ships.
#
# HOME/GOPATH/GOMODCACHE/GOCACHE are redirected into ./.cache inside the checkout
# so they are writable for a non-root uid and so they land on the step's cache
# volume (see the `cache:` key in pipeline.yml), which persists downloads/builds
# across builds. A cold cache just means Go re-downloads/rebuilds, so misses are
# harmless.
set -euo pipefail

CMD="$*"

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
