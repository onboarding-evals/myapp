#!/usr/bin/env bash
# Runs a Go command inside the project's pinned Go toolchain (golang:1.27), so
# each check uses the project's Go version regardless of what the agent ships.
#
# The Go caches live OUTSIDE the checkout, at /gocache (a hosted-agent cache
# volume mounted at /var/cache/myapp-go on the agent — see the `cache:` key in
# pipeline.yml). Keeping them out of the source tree matters: tools that walk
# the working dir (gofumpt .) or run `go list` (swag --parseDependency) must not
# see the module cache's nested modules. The volume persists downloads/builds
# across builds; a cold cache just means Go re-downloads/rebuilds, so misses are
# harmless.
set -euo pipefail

CMD="$*"

docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$PWD":/src -w /src \
  -v /var/cache/myapp-go:/gocache \
  -e HOME=/gocache/home \
  -e GOPATH=/gocache/gopath \
  -e GOMODCACHE=/gocache/gomod \
  -e GOCACHE=/gocache/gobuild \
  -e GOFLAGS=-buildvcs=false \
  golang:1.27 \
  bash -euo pipefail -c "mkdir -p /gocache/home /gocache/gomod /gocache/gobuild; git config --global --add safe.directory /src; ${CMD}"
