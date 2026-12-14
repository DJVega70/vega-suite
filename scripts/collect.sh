#!/usr/bin/env bash
# Collects the newest Windows x64 VST3 build of every repo in repos.txt into stage/VST3
set -uo pipefail
OWNER=DJVega70
STAGE="$PWD/stage/VST3"; WORK="$PWD/work"; mkdir -p "$STAGE" "$WORK"
SUMMARY="$PWD/stage/SUMMARY.md"
echo "| Repo | Source | Plugins | Note |" > "$SUMMARY"
echo "|---|---|---|---|" >> "$SUMMARY"

is_x64_asset() { local n="${1,,}"; [[ "$n" =~ (arm|aarch64|linux|mac|osx|darwin|\.dmg|\.pkg|\.au|\.clap|\.tar) ]] && return 1; return 0; }

grab_bundles() {   # $1 = folder to search, $2 = repo  -> copies x64 VST3 bundles into STAGE
  local found=""
  while IFS= read -r -d '' b; do
    if [ -d "$b/Contents/x86_64-win" ] || ! [ -d "$b/Contents" ]; then
      local name; name="$(basename "$b")"
      rm -rf "$STAGE/$name"; cp -r "$b" "$STAGE/$name"
      found+="${name%.vst3}, "
    fi
  done < <(find "$1" -type d -name '*.vst3' -prune -print0 2>/dev/null)
  # single-file (legacy) .vst3 plugins
  while IFS= read -r -d '' f; do
    local name; name="$(basename "$f")"; cp "$f" "$STAGE/$name"; found+="${name%.vst3}, "
  done < <(find "$1" -type f -name '*.vst3' -print0 2>/dev/null)
  echo "${found%, }"
}

while read -r repo; do
  [[ -z "$repo" || "$repo" == \#* ]] && continue
  d="$WORK/$repo"; mkdir -p "$d"
  echo "::group::$repo"
  src=""; note=""
  if tag=$(gh release view -R "$OWNER/$repo" --json tagName -q .tagName 2>/dev/null); then
    mapfile -t assets < <(gh release view -R "$OWNER/$repo" --json assets -q '.assets[].name')
    for a in "${assets[@]}"; do
      is_x64_asset "$a" || continue
      case "${a,,}" in *.zip|*.exe|*.vst3) gh release download "$tag" -R "$OWNER/$repo" -p "$a" -D "$d/rel" --clobber ;; esac
    done
    src="release $tag"
  fi
  # unpack what we downloaded
  shopt -s nullglob
  for z in "$d"/rel/*.zip; do unzip -q -o "$z" -d "$d/unz/$(basename "$z" .zip)"; done
  for e in "$d"/rel/*.exe; do innoextract -s -d "$d/inno/$(basename "$e" .exe)" "$e" >/dev/null 2>&1 || note+="exe not Inno; "; done
  shopt -u nullglob
  plugins=$(grab_bundles "$d" "$repo")

  # fall back to the newest successful build's artifacts
  if [ -z "$plugins" ]; then
    run=$(gh run list -R "$OWNER/$repo" --status success --limit 1 --json databaseId -q '.[0].databaseId' 2>/dev/null)
    if [ -n "$run" ]; then
      if gh run download "$run" -R "$OWNER/$repo" -D "$d/art" >/dev/null 2>&1; then
        for z in $(find "$d/art" -name '*.zip'); do unzip -q -o "$z" -d "${z%.zip}"; done
        plugins=$(grab_bundles "$d/art" "$repo"); src="build run $run"
      else note+="couldn't download build artifacts; "; fi
    fi
  fi
  [ -z "$src" ] && src="none"
  [ -z "$plugins" ] && note+="NO Windows x64 VST3 found"
  echo "| $repo | $src | ${plugins:--} | $note |" >> "$SUMMARY"
  echo "$repo -> ${plugins:-nothing} $note"
  echo "::endgroup::"
done < repos.txt

echo; echo "Collected bundles:"; ls -1 "$STAGE"
