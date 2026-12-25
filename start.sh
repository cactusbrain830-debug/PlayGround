#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
DIST_DIR="$PROJECT_DIR/dist"
METADATA_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"

run_timed() {
  /usr/bin/time -p "$@"
}

run_timed test -d "$PROJECT_DIR/public"
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run_timed npm ci --no-audit --no-fund
  else
    run_timed npm install --no-audit --no-fund
  fi
  if run_timed node -e "const p=require('./package.json');process.exit(p.scripts?.build?0:1)"; then
    run_timed npm run build
  else
    run_timed mkdir -p "$DIST_DIR"
    run_timed cp -R "$PROJECT_DIR/public/." "$DIST_DIR/"
  fi
else
  # This project is dependency-free static HTML; copying public/ is its build.
  run_timed mkdir -p "$DIST_DIR"
  run_timed cp -R "$PROJECT_DIR/public/." "$DIST_DIR/"
fi
run_timed test -f "$DIST_DIR/index.html"
run_timed mkdir -p "$METADATA_DIR"
run_timed node -e 'const fs=require("fs");fs.writeFileSync(process.argv[1],JSON.stringify({project:process.argv[2],directory:process.argv[3]}))' \
  "$METADATA_DIR/deployment-output.json" "$PROJECT_DIR" "$DIST_DIR"

export PORT DIST_DIR
run_timed node "$PROJECT_DIR/scripts/static-server.mjs"
