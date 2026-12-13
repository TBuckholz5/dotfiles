#!/usr/bin/env bash
set -euo pipefail

DOTFILES=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$HOME/.local/bin"

link() {
    local src=$1 dest=$2
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        return
    fi
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        if [ "$src" -ef "$dest" ]; then
            return
        fi
        mv "$dest" "$dest.backup.$(date +%Y%m%d%H%M%S).$$"
    fi
    mkdir -p "$(dirname -- "$dest")"
    ln -sfn "$src" "$dest"
}

if [ "$DOTFILES" != "$HOME/dotfiles" ]; then
    link "$DOTFILES" "$HOME/dotfiles"
fi

case "$(uname -s)" in
    Darwin)
        "$DOTFILES/create_links.sh"
        brew install sesh zoxide jq
        ;;
    Linux)
        if ! command -v apt-get >/dev/null; then
            echo 'This installer requires Debian/Ubuntu or macOS.' >&2
            exit 1
        fi
        sudo_cmd=()
        if [ "$(id -u)" -ne 0 ]; then
            sudo_cmd=(sudo -n)
        fi
        "${sudo_cmd[@]}" apt-get update
        "${sudo_cmd[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y \
            ca-certificates curl git tmux fzf fd-find ripgrep zoxide jq \
            build-essential pkg-config libevent-dev libncurses-dev bison
        if ! command -v fd >/dev/null; then
            link "$(command -v fdfind)" "$HOME/.local/bin/fd"
        fi
        if ! command -v fzf-tmux >/dev/null; then
            link /usr/share/doc/fzf/examples/fzf-tmux "$HOME/.local/bin/fzf-tmux"
        fi

        tmux_version=$(tmux -V | awk '{print $2}')
        if [ "$(printf '%s\n' 3.6 "$tmux_version" | sort -V | head -1)" != 3.6 ]; then
            build_dir=$(mktemp -d)
            trap 'rm -rf "$build_dir"' EXIT
            curl -fsSL --retry 3 https://github.com/tmux/tmux/releases/download/3.8a/tmux-3.8a.tar.gz \
                | tar -xz -C "$build_dir"
            (
                cd "$build_dir/tmux-3.8a"
                ./configure --prefix="$HOME/.local"
                make -j2
                make install
            )
            rm -rf "$build_dir"
            trap - EXIT
        fi
        if ! command -v sesh >/dev/null; then
            case "$(uname -m)" in
                x86_64) arch=x86_64 ;;
                aarch64|arm64) arch=arm64 ;;
                *) echo 'Unsupported architecture for sesh.' >&2; exit 1 ;;
            esac
            download_dir=$(mktemp -d)
            trap 'rm -rf "$download_dir"' EXIT
            curl -fsSL --retry 3 "https://github.com/joshmedeski/sesh/releases/download/v2.37.0/sesh_Linux_$arch.tar.gz" \
                | tar -xz -C "$download_dir"
            install -m 755 "$download_dir/sesh" "$HOME/.local/bin/sesh"
            rm -rf "$download_dir"
            trap - EXIT
        fi
        link "$DOTFILES/.tmux.conf" "$HOME/.tmux.conf"
        link "$DOTFILES/sesh/sesh.toml" "$HOME/.config/sesh/sesh.toml"
        link "$DOTFILES/tmux-agent-wizard/config.toml" "$HOME/.config/tmux-agent-wizard/config.toml"
        mkdir -p "$HOME/.config/fish/conf.d"
        printf '%s\n' 'fish_add_path --path "$HOME/.local/bin"' > "$HOME/.config/fish/conf.d/dotfiles-tools.fish"
        if ! grep -qF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.profile" 2>/dev/null; then
            printf '\n%s\n' 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
        fi
        ;;
    *) echo 'Unsupported operating system.' >&2; exit 1 ;;
esac

"$DOTFILES/bin/install-tmux-plugins"
echo 'Dotfiles and tmux plugins installed.'
