#!/bin/bash
set -euo pipefail

REPOSITORY_DIRECTORY="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DRY_RUN=false

case "${1:-}" in
  --dry-run) DRY_RUN=true ;;
  -h|--help)
    printf 'Usage: %s [--dry-run]\nInstall the macOS tools and link the included dotfiles, backing up conflicts first.\n' "$0"
    exit 0
    ;;
  '') ;;
  *) printf 'Unknown option: %s\n' "$1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { printf 'Expected at most one option.\n' >&2; exit 1; }
[[ "$(uname -s)" == Darwin ]] || { printf 'This installer requires macOS.\n' >&2; exit 1; }
[[ "$EUID" -ne 0 ]] || { printf 'Run this as your normal user, without sudo.\n' >&2; exit 1; }

BACKUP_DIRECTORY="$HOME/.local/state/powerbook/backups/$(date +%Y%m%d-%H%M%S)-$$"
TEMPORARY_DIRECTORY=''
trap 'if [[ -n "$TEMPORARY_DIRECTORY" ]]; then rm -rf -- "$TEMPORARY_DIRECTORY"; fi' EXIT

run() {
  if "$DRY_RUN"; then
    printf 'Would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

install_packages() {
  local brew_command
  brew_command="$(command -v brew || true)"
  if [[ -z "$brew_command" ]]; then
    for brew_command in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [[ -x "$brew_command" ]] && break
    done
    if [[ ! -x "$brew_command" ]]; then
      if "$DRY_RUN"; then
        printf 'Would download and run the official Homebrew installer.\n'
      else
        TEMPORARY_DIRECTORY="$(mktemp -d)"
        curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$TEMPORARY_DIRECTORY/homebrew.sh"
        /bin/bash "$TEMPORARY_DIRECTORY/homebrew.sh"
      fi
      if [[ "$(uname -m)" == arm64 ]]; then
        brew_command=/opt/homebrew/bin/brew
      else
        brew_command=/usr/local/bin/brew
      fi
    fi
  fi

  if ! "$DRY_RUN"; then
    eval "$("$brew_command" shellenv)"
  fi
  run "$brew_command" bundle install --file="$REPOSITORY_DIRECTORY/Brewfile" --no-upgrade

  if ! command -v lx >/dev/null 2>&1; then
    run cargo install --locked lx-cli
  fi
  if ! command -v scoundrel >/dev/null 2>&1; then
    run cargo install --locked --git https://github.com/JackDerksen/scoundrel.git scoundrel
  fi
  if ! command -v cloak >/dev/null 2>&1; then
    run env GOBIN="$HOME/.local/bin" go install github.com/JackDerksen/cloak@latest
  fi
  if ! command -v pomo >/dev/null 2>&1; then
    if ! "$DRY_RUN"; then
      [[ -n "$TEMPORARY_DIRECTORY" ]] || TEMPORARY_DIRECTORY="$(mktemp -d)"
    fi
    local build_directory="${TEMPORARY_DIRECTORY:-${TMPDIR:-/tmp}/powerbook-preview}/pomo"
    run git clone --depth 1 https://github.com/JackDerksen/pomo.git "$build_directory"
    if "$DRY_RUN"; then
      printf 'Would build pomo with Go and install it to %s/.local/bin/pomo.\n' "$HOME"
    else
      (cd "$build_directory" && go build -mod=readonly -trimpath -o "$TEMPORARY_DIRECTORY/pomo-bin" .)
      mkdir -p "$HOME/.local/bin"
      install -m 755 "$TEMPORARY_DIRECTORY/pomo-bin" "$HOME/.local/bin/pomo"
    fi
  fi
}

link_file() {
  local source_file="$1" destination_file="$2" backup_file=''
  if [[ -L "$destination_file" && "$(readlink "$destination_file")" == "$source_file" ]]; then
    return
  fi
  if [[ -d "$destination_file" && ! -L "$destination_file" ]]; then
    printf 'Expected a file, found a directory: %s\n' "$destination_file" >&2
    return 1
  fi
  if [[ -e "$destination_file" || -L "$destination_file" ]]; then
    backup_file="$BACKUP_DIRECTORY/${destination_file#"$HOME/"}"
    if ! "$DRY_RUN"; then
      (umask 077; mkdir -p "$(dirname "$backup_file")")
    fi
    run mv "$destination_file" "$backup_file"
  fi
  run mkdir -p "$(dirname "$destination_file")"
  if ! run ln -s "$source_file" "$destination_file"; then
    if [[ -n "$backup_file" ]]; then
      mv "$backup_file" "$destination_file"
    fi
    return 1
  fi
}

install_packages
link_file "$REPOSITORY_DIRECTORY/dotfiles/.zshrc" "$HOME/.zshrc"
link_file "$REPOSITORY_DIRECTORY/dotfiles/.zsh_aliases" "$HOME/.zsh_aliases"
while IFS= read -r -d '' source_file; do
  relative_path="${source_file#"$REPOSITORY_DIRECTORY/dotfiles/dotconfig/"}"
  link_file "$source_file" "$HOME/.config/$relative_path"
done < <(find "$REPOSITORY_DIRECTORY/dotfiles/dotconfig" -type f -print0)

if "$DRY_RUN"; then
  printf '\nDry run complete; nothing was changed.\n'
else
  printf '\nInstalled. Restart Ghostty and Zed, and open a new zsh session.\n'
  if [[ -d "$BACKUP_DIRECTORY" ]]; then
    printf 'Previous settings: %s\n' "$BACKUP_DIRECTORY"
  fi
fi
