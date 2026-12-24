#!/bin/sh
# Installs bloodshot from its GitHub releases, after checking the download against its SHA-256.
#
#   curl -fsSL https://raw.githubusercontent.com/tachote/bloodshot/main/install.sh | sh
#
# BLOODSHOT_VERSION   a tag such as v0.1.0 (default: the latest release)
# BLOODSHOT_BIN       where to put the program (default: ~/.local/bin)
# BLOODSHOT_FROM      another place to download from: a folder or a mirror
set -eu

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

# In a function, so that a download cut halfway runs nothing.
main() {
  case "$(uname -s) $(uname -m)" in
    "Linux x86_64") name=linux-x86_64 ;;
    "Linux aarch64" | "Linux arm64") name=linux-arm64 ;;
    "Darwin arm64") name=macos-arm64 ;;
    *) die "there is no program for $(uname -s) $(uname -m): build it from https://github.com/tachote/bloodshot" ;;
  esac
  releases=https://github.com/tachote/bloodshot/releases
  if [ -n "${BLOODSHOT_FROM:-}" ]; then
    from=$BLOODSHOT_FROM
  elif [ -n "${BLOODSHOT_VERSION:-}" ]; then
    from=$releases/download/$BLOODSHOT_VERSION
  else
    from=$releases/latest/download
  fi
  bin=${BLOODSHOT_BIN:-$HOME/.local/bin}
  file=bloodshot-$name.tar.gz

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL "$from/$file" -o "$tmp/$file" || die "cannot download $from/$file"
  curl -fsSL "$from/SHA256SUMS.txt" -o "$tmp/sums" || die "cannot download $from/SHA256SUMS.txt"

  want=$(awk -v f="$file" '$2 == f { print $1 }' "$tmp/sums")
  if command -v sha256sum >/dev/null 2>&1; then
    have=$(sha256sum "$tmp/$file" | cut -d ' ' -f 1)
  else
    have=$(shasum -a 256 "$tmp/$file" | cut -d ' ' -f 1)
  fi
  [ -n "$want" ] && [ "$want" = "$have" ] || die "$file does not match its checksum, so nothing was installed"

  tar -xzf "$tmp/$file" -C "$tmp"
  mkdir -p "$bin"
  # Moved into place whole, so that a running bloodshot is never half replaced.
  cp "$tmp/bloodshot" "$bin/.bloodshot.new"
  chmod 755 "$bin/.bloodshot.new"
  mv "$bin/.bloodshot.new" "$bin/bloodshot"

  printf 'Installed bloodshot %s in %s\n' "$("$bin/bloodshot" -v)" "$bin"
  case ":$PATH:" in
    *":$bin:"*) ;;
    *) printf 'Add %s to your PATH to run it by name.\n' "$bin" ;;
  esac
}

main
