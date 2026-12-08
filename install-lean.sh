#!/bin/sh
set -eu

: "${HOME:?HOME must be set}"

if ! command -v curl >/dev/null 2>&1; then
  printf '%s\n' "curl is required to install Lean." >&2
  exit 1
fi

installer=$(mktemp)
trap 'rm -f "$installer"' EXIT

curl --fail --location --silent --show-error \
  --output "$installer" \
  https://elan.lean-lang.org/elan-init.sh
sh "$installer" -y

elan_bin="$HOME/.elan/bin"
if [ ! -x "$elan_bin/elan" ]; then
  printf 'elan was not installed at %s\n' "$elan_bin" >&2
  exit 1
fi

"$elan_bin/elan" toolchain install leanprover/lean4:stable

profile="$HOME/.profile"
path_line='export PATH="$HOME/.elan/bin:$PATH"'
touch "$profile"
if ! grep -Fqx "$path_line" "$profile"; then
  printf '\n%s\n' "$path_line" >> "$profile"
fi

printf 'Lean is installed. Open a new shell or run: . "%s"\n' "$profile"
