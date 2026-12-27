#!/usr/bin/env bash
# Install managed dotfiles by symlinking them into $HOME.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: install.sh [--dry-run] [--help]

Symlink managed dotfiles from this repository into $HOME.

Options:
  --dry-run   Show what would change without modifying anything
  --help      Show this help
EOF
}

DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

# Directory that contains this script, regardless of where the repo lives.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Files in this repository that should appear in $HOME under the same name.
DOTFILES=(
  .gitconfig
  .gitignore
)

log() {
  printf '%s\n' "$*"
}

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "dry-run: $*"
  else
    "$@"
  fi
}

# Absolute path of a symlink target, resolving a relative target against the
# directory that holds the symlink. Avoids GNU-only `readlink -f`.
symlink_target() {
  local link="$1"
  local target
  target="$(readlink "$link")"
  if [[ "$target" != /* ]]; then
    target="$(cd "$(dirname "$link")" && pwd)/$target"
  fi
  printf '%s\n' "$target"
}

# True when $1 is already a symlink that points at $2.
already_linked() {
  local dest="$1"
  local src="$2"
  local target

  [[ -L "$dest" ]] || return 1
  target="$(symlink_target "$dest")"
  [[ "$target" == "$src" ]]
}

backup_existing() {
  local dest="$1"
  local stamp
  local backup_dir
  local backup_path

  stamp="$(date +%Y%m%d-%H%M%S)"
  backup_dir="${HOME}/.dotfiles-backup/${stamp}"
  backup_path="${backup_dir}/$(basename "$dest")"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "Would back up ${dest} -> ${backup_path}"
  else
    log "Backing up ${dest} -> ${backup_path}"
  fi
  run mkdir -p "$backup_dir"
  run mv "$dest" "$backup_path"
}

link_dotfile() {
  local name="$1"
  local src="${SCRIPT_DIR}/${name}"
  local dest="${HOME}/${name}"

  if [[ ! -e "$src" ]]; then
    printf 'Missing source file: %s\n' "$src" >&2
    exit 1
  fi

  if already_linked "$dest" "$src"; then
    log "Already linked: ${dest} -> ${src}"
    return 0
  fi

  if [[ -L "$dest" || -e "$dest" ]]; then
    if [[ -d "$dest" && ! -L "$dest" ]]; then
      printf 'Refusing to replace directory: %s\n' "$dest" >&2
      exit 1
    fi
    backup_existing "$dest"
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "Would link ${dest} -> ${src}"
  else
    log "Linking ${dest} -> ${src}"
  fi
  run ln -s "$src" "$dest"
}

if [[ "$DRY_RUN" -eq 1 ]]; then
  log "Dry run: no files will be changed."
fi

for name in "${DOTFILES[@]}"; do
  link_dotfile "$name"
done

log "Done."
