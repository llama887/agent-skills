#!/usr/bin/env bash
# Publish UI visual evidence (PNGs, videos + auto-generated inline GIF previews)
# to a [skip ci] orphan git branch without touching the current checkout or index,
# and print ready-to-paste GitHub Markdown embeds pinned to the commit SHA.
#
# Usage:
#   publish-evidence.sh --repo <git-repo-path> --branch <orphan-branch> [--remote origin] [--dry-run] <file1> [file2 ...]

set -euo pipefail

REPO=""
BRANCH=""
REMOTE="origin"
DRY_RUN=0
FILES=()

usage() {
  cat >&2 <<'EOF'
Usage: publish-evidence.sh --repo <git-repo-path> --branch <orphan-branch> [--remote origin] [--dry-run] <file1> [file2 ...]
EOF
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      [[ $# -ge 2 ]] || usage
      REPO="$2"
      shift 2
      ;;
    --branch)
      [[ $# -ge 2 ]] || usage
      BRANCH="$2"
      shift 2
      ;;
    --remote)
      [[ $# -ge 2 ]] || usage
      REMOTE="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      ;;
    --)
      shift
      while [[ $# -gt 0 ]]; do
        FILES+=("$1")
        shift
      done
      ;;
    -*)
      echo "Unknown option: $1" >&2
      usage
      ;;
    *)
      FILES+=("$1")
      shift
      ;;
  esac
done

[[ -n "$REPO" && -n "$BRANCH" && ${#FILES[@]} -gt 0 ]] || usage

if ! git -C "$REPO" rev-parse --git-dir >/dev/null 2>&1; then
  echo "Error: $REPO is not a git repository." >&2
  exit 1
fi

find_ffmpeg() {
  if command -v ffmpeg >/dev/null 2>&1; then
    command -v ffmpeg
    return 0
  fi
  local candidate
  for candidate in \
    "$HOME"/Library/Caches/ms-playwright/ffmpeg-*/ffmpeg-mac \
    "$HOME"/.cache/ms-playwright/ffmpeg-*/ffmpeg-linux*; do
    if [[ -x "$candidate" ]]; then
      echo "$candidate"
      return 0
    fi
  done
  return 1
}

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

STAGED_NAMES=()
STAGED_PATHS=()
VIDEO_BASES=()

add_file() {
  local name="$1"
  local path="$2"
  local existing
  for existing in "${STAGED_NAMES[@]+"${STAGED_NAMES[@]}"}"; do
    if [[ "$existing" == "$name" ]]; then
      echo "Error: duplicate basename '$name' in evidence files." >&2
      exit 1
    fi
  done
  STAGED_NAMES+=("$name")
  STAGED_PATHS+=("$path")
}

for f in "${FILES[@]}"; do
  if [[ ! -f "$f" ]]; then
    echo "Error: file not found: $f" >&2
    exit 1
  fi
  base="$(basename "$f")"
  add_file "$base" "$f"
  case "${base##*.}" in
    webm|WEBM|mp4|MP4)
      VIDEO_BASES+=("$f")
      ;;
  esac
done

# Auto-generate inline .gif previews for videos if a matching .gif wasn't already supplied.
if [[ ${#VIDEO_BASES[@]} -gt 0 ]]; then
  FFMPEG_BIN="$(find_ffmpeg || true)"
  for vpath in "${VIDEO_BASES[@]}"; do
    vbase="$(basename "$vpath")"
    stem="${vbase%.*}"
    gif_name="${stem}.gif"
    already=0
    for existing in "${STAGED_NAMES[@]}"; do
      if [[ "$existing" == "$gif_name" ]]; then
        already=1
        break
      fi
    done
    if [[ "$already" -eq 0 ]]; then
      if [[ -z "$FFMPEG_BIN" ]]; then
        echo "Warning: ffmpeg not found; skipping auto-GIF preview for $vbase" >&2
      elif ! "$FFMPEG_BIN" -hide_banner -encoders 2>/dev/null | grep -qE '[[:space:]]gif[[:space:]]'; then
        echo "Warning: $FFMPEG_BIN lacks the gif encoder; skipping auto-GIF preview for $vbase" >&2
      else
        gif_out="$TMP_DIR/$gif_name"
        "$FFMPEG_BIN" -y -loglevel error -i "$vpath" \
          -vf "fps=8,scale='min(960,iw)':-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" \
          -loop 0 "$gif_out"
        add_file "$gif_name" "$gif_out"
      fi
    fi
  done
fi

# Build an orphan commit using a temporary index file (never touches working tree or HEAD).
TMP_INDEX="$TMP_DIR/git-index"
export GIT_INDEX_FILE="$TMP_INDEX"

for i in "${!STAGED_NAMES[@]}"; do
  name="${STAGED_NAMES[$i]}"
  path="${STAGED_PATHS[$i]}"
  blob="$(git -C "$REPO" hash-object -w -- "$path")"
  git -C "$REPO" update-index --add --cacheinfo "100644,$blob,$name"
done

TREE="$(git -C "$REPO" write-tree)"
COMMIT="$(printf 'chore: upload visual evidence [skip ci]\n' | git -C "$REPO" commit-tree "$TREE")"
unset GIT_INDEX_FILE

if [[ "$DRY_RUN" -eq 0 ]]; then
  git -C "$REPO" push --force "$REMOTE" "${COMMIT}:refs/heads/${BRANCH}"
else
  echo "[dry-run] Would push ${COMMIT}:refs/heads/${BRANCH} to ${REMOTE}" >&2
fi

REMOTE_URL="$(git -C "$REPO" remote get-url "$REMOTE")"
SLUG=""
if [[ "$REMOTE_URL" =~ github\.com[:/]([^/]+/[^/.]+)(\.git)?$ ]]; then
  SLUG="${BASH_REMATCH[1]}"
fi

echo "COMMIT=${COMMIT}"
echo "BRANCH=${BRANCH}"
if [[ -n "$SLUG" ]]; then
  echo ""
  echo "### Ready-to-paste GitHub Markdown"
  # Print static images first, then GIF previews paired with their full-res video link directly beneath.
  EMITTED_GIFS=()
  for name in "${STAGED_NAMES[@]}"; do
    raw_url="https://github.com/${SLUG}/blob/${COMMIT}/${name}?raw=true"
    case "${name##*.}" in
      png|PNG|jpg|JPG|jpeg|JPEG|webp|WEBP)
        echo "![${name}](${raw_url})"
        ;;
    esac
  done
  for name in "${STAGED_NAMES[@]}"; do
    case "${name##*.}" in
      webm|WEBM|mp4|MP4)
        stem="${name%.*}"
        gif_name="${stem}.gif"
        for candidate in "${STAGED_NAMES[@]}"; do
          if [[ "$candidate" == "$gif_name" ]]; then
            echo "![${gif_name}](https://github.com/${SLUG}/blob/${COMMIT}/${gif_name}?raw=true)"
            EMITTED_GIFS+=("$gif_name")
            break
          fi
        done
        echo "[Full-resolution video (${name})](https://github.com/${SLUG}/blob/${COMMIT}/${name}?raw=true)"
        ;;
    esac
  done
  for name in "${STAGED_NAMES[@]}"; do
    case "${name##*.}" in
      gif|GIF)
        seen=0
        for g in "${EMITTED_GIFS[@]+"${EMITTED_GIFS[@]}"}"; do
          [[ "$g" == "$name" ]] && seen=1 && break
        done
        if [[ "$seen" -eq 0 ]]; then
          echo "![${name}](https://github.com/${SLUG}/blob/${COMMIT}/${name}?raw=true)"
        fi
        ;;
    esac
  done
fi
