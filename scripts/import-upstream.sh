#!/usr/bin/env bash
# Re-import absorbed upstream repositories into the tree.
#
# The six former submodules (webui, goutils, internal/gopsutil, internal/go-oidc,
# tools/shadowtree, wiki) are tracked content of this repo. After merging
# upstream/main, refresh them at the SHAs upstream pins:
#
#   ./scripts/import-upstream.sh                 # all paths, from upstream/main
#   ./scripts/import-upstream.sh <path> <sha>    # one path at a given commit
#
# URLs are read from upstream/main:.gitmodules. wiki/.upstream-sha records the
# godoxy-wiki commit the wiki content was imported from and is rewritten on import.
#
# NOTE: directories are replaced wholesale, so fork-local edits inside an
# imported directory are clobbered (e.g. the YaHei font stack in webui).
# Re-apply such customizations after running, then commit.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

REF="upstream/main"

git_url_of() {
  local path="$1" url
  # Fork-only paths absent from upstream/main:.gitmodules
  case "$path" in
    tools/shadowtree) echo "https://github.com/yusing/shadowtree.git"; return ;;
  esac
  awk -v p="$path" '
    /^\[submodule/ { if (path && url) print path, url; path=""; url=""; next }
    { if ($1 == "path" && $2 == "=") path = $3; if ($1 == "url" && $2 == "=") url = $3 }
    END { if (path && url) print path, url }' <(git show "$REF:.gitmodules" 2>/dev/null) \
    | awk -v p="$path" '$1 == p { print $2; exit }'
}

import_one() {
  local path="$1" sha="$2" url tmp sha_full
  url="$(git_url_of "$path")"
  if [[ -z "$url" ]]; then
    echo "no $REF URL for path '$path'" >&2
    exit 1
  fi
  tmp="$(mktemp -d)"
  git clone --quiet --bare "$url" "$tmp/repo.git"
  git --git-dir="$tmp/repo.git" fetch --quiet --depth 1 origin "$sha"
  sha_full="$(git --git-dir="$tmp/repo.git" rev-parse "$sha^{commit}")"
  rm -rf "$path"
  mkdir -p "$path"
  git --git-dir="$tmp/repo.git" archive "$sha_full" | tar -x -C "$path"
  if [[ "$path" == wiki ]]; then
    printf '%s\n' "$sha_full" > wiki/.upstream-sha
  fi
  git add -A "$path"
  echo "imported $path @ ${sha_full:0:8} ($url)"
  rm -rf "$tmp"
}

if [[ $# -eq 2 ]]; then
  import_one "$1" "$2"
  echo 'review staged changes: git diff --cached'
  exit 0
fi
if [[ $# -eq 0 ]]; then
  while read -r sha path; do
    import_one "$path" "$sha"
  done < <(git ls-tree -r "$REF" | awk '$1 == "160000" && $2 == "commit" { print $3, $4 }')
  echo 'review staged changes: git diff --cached'
  exit 0
fi
echo "usage: $0 | $0 <path> <sha>" >&2
exit 1
