#!/bin/bash
set -euo pipefail

REPOSITORY_DIRECTORY="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIRECTORY="$(mktemp -d)"
trap 'rm -rf -- "$TEST_DIRECTORY"' EXIT
export HOME="$TEST_DIRECTORY/home"
export COMMAND_LOG="$TEST_DIRECTORY/commands"
export PATH="$TEST_DIRECTORY/bin:/usr/bin:/bin:/usr/sbin:/sbin"
mkdir -p "$HOME/.config/zed" "$TEST_DIRECTORY/bin"
printf 'original shell\n' > "$HOME/.zshrc"
printf 'unrelated setting\n' > "$HOME/.config/zed/keep.json"
ln -s "$HOME/missing-aliases" "$HOME/.zsh_aliases"

cat > "$TEST_DIRECTORY/bin/mock" <<'MOCK'
#!/bin/bash
set -euo pipefail
command_name="$(basename "$0")"
printf '%s %s\n' "$command_name" "$*" >> "$COMMAND_LOG"
case "$command_name" in
  brew)
    if [[ "$1" == shellenv ]]; then
      printf 'export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"\n'
    elif [[ "${FAIL_BREW:-false}" == true ]]; then
      exit 1
    fi
    ;;
  cargo)
    mkdir -p "$HOME/.cargo/bin"
    case "$*" in
      'install --locked lx-cli') cp "$0" "$HOME/.cargo/bin/lx" ;;
      'install --locked --git https://github.com/JackDerksen/scoundrel.git scoundrel') cp "$0" "$HOME/.cargo/bin/scoundrel" ;;
      *) exit 1 ;;
    esac
    ;;
  git) mkdir -p "${@: -1}" ;;
  go)
    if [[ "$*" == 'install github.com/JackDerksen/cloak@latest' ]]; then
      [[ "$GOBIN" == "$HOME/.local/bin" ]]
      mkdir -p "$GOBIN"
      cp "$0" "$GOBIN/cloak"
    else
      [[ "$*" == 'build -mod=readonly -trimpath -o '* ]]
      cp "$0" "$5"
    fi
    ;;
esac
MOCK
chmod +x "$TEST_DIRECTORY/bin/mock"
for command_name in brew cargo git go; do
  ln -s mock "$TEST_DIRECTORY/bin/$command_name"
done

"$REPOSITORY_DIRECTORY/install.sh" --dry-run > "$TEST_DIRECTORY/preview"
[[ ! -e "$COMMAND_LOG" ]]
[[ ! -e "$HOME/.local" ]]
[[ "$(cat "$HOME/.zshrc")" == 'original shell' ]]

if FAIL_BREW=true "$REPOSITORY_DIRECTORY/install.sh" > "$TEST_DIRECTORY/failure" 2>&1; then
  printf 'Expected a failed package installation to stop the script.\n' >&2
  exit 1
fi
[[ ! -L "$HOME/.zshrc" ]]

"$REPOSITORY_DIRECTORY/install.sh" > "$TEST_DIRECTORY/install"
[[ "$(readlink "$HOME/.zshrc")" == "$REPOSITORY_DIRECTORY/dotfiles/.zshrc" ]]
[[ -L "$HOME/.config/lx/config.toml" ]]
[[ -L "$HOME/.config/ghostty/themes/viis" ]]
[[ "$(cat "$HOME/.config/zed/keep.json")" == 'unrelated setting' ]]
[[ -x "$HOME/.local/bin/pomo" ]]
[[ -x "$HOME/.local/bin/cloak" ]]
[[ -x "$HOME/.cargo/bin/scoundrel" ]]
[[ -L "$HOME/.config/scoundrel/config.toml" ]]
backup_directory=("$HOME/.local/state/powerbook/backups/"*)
[[ "$(cat "${backup_directory[0]}/.zshrc")" == 'original shell' ]]
[[ "$(readlink "${backup_directory[0]}/.zsh_aliases")" == "$HOME/missing-aliases" ]]
[[ "$(stat -f '%Lp' "${backup_directory[0]}")" == 700 ]]

: > "$COMMAND_LOG"
"$REPOSITORY_DIRECTORY/install.sh" > "$TEST_DIRECTORY/repeat"
[[ "$(wc -l < "$COMMAND_LOG" | tr -d ' ')" == 2 ]]
backup_directory=("$HOME/.local/state/powerbook/backups/"*)
[[ ${#backup_directory[@]} == 1 ]]
printf 'Installer smoke test passed.\n'
