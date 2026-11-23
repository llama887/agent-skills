#!/usr/bin/env bash
# Capture headless Chrome screenshots of a URL at one or more viewports.
# Usage: screenshot.sh URL OUTDIR VIEWPORT [VIEWPORT...]
#   VIEWPORT is WIDTHxHEIGHT[@SCALE][:full], e.g. 962x822@2 or 962x822:full
#   ":full" captures a tall page (height 6000) at the same width.
# Env: WAIT_MS (default 8000) virtual-time budget for the page to load data.
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: $0 URL OUTDIR VIEWPORT [VIEWPORT...]" >&2
  exit 2
fi

url=$1
outdir=$2
shift 2
mkdir -p "$outdir"

chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
if [[ ! -x "$chrome" ]]; then
  echo "Google Chrome not found at $chrome" >&2
  exit 1
fi

if ! curl -fsS -o /dev/null --max-time 5 "$url"; then
  echo "URL is not reachable: $url" >&2
  exit 1
fi

profile=$(mktemp -d /tmp/ui-hillclimb-chrome.XXXXXX)
trap 'rm -rf "$profile"' EXIT

for spec in "$@"; do
  full=0
  if [[ $spec == *:full ]]; then
    full=1
    spec=${spec%:full}
  fi
  scale=1
  if [[ $spec == *@* ]]; then
    scale=${spec#*@}
    spec=${spec%@*}
  fi
  width=${spec%x*}
  height=${spec#*x}
  name="${width}x${height}@${scale}"
  if [[ $full == 1 ]]; then
    height=6000
    name="${name}-full"
  fi
  out="$outdir/$name.png"
  "$chrome" --headless=new --user-data-dir="$profile" --no-first-run --disable-gpu \
    --hide-scrollbars --force-device-scale-factor="$scale" \
    --window-size="$width,$height" --virtual-time-budget="${WAIT_MS:-8000}" \
    --screenshot="$out" "$url" >/dev/null 2>&1 || true
  if [[ -s $out ]]; then
    echo "$out"
  else
    echo "failed: $name" >&2
    exit 1
  fi
done
