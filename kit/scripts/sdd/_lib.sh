#!/usr/bin/env bash
# Shared helpers for scripts/sdd/*.sh. Source it; don't run it.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=/dev/null
source "$ROOT/scripts/sdd/sdd.conf"

# A gate that prints OK because its tool is missing is worse than no gate: fail hard.
need_rg() {
  command -v rg >/dev/null 2>&1 || {
    echo "ERROR: ripgrep (rg) not found; this gate cannot run. Install: brew install ripgrep (or apt install ripgrep)" >&2
    exit 2
  }
}

# Fill the GLOBS array with rg --glob args (bash 3.2-safe: no mapfile on stock macOS).
set_globs() {
  GLOBS=()
  local g
  for g in "$@"; do GLOBS+=(--glob "$g"); done
}
