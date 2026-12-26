script_dir="$(dirname "$0")"
failed_installs=""

echo "Installing fzf"
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install

cp $script_dir/user_exports ~/.exports
echo "source ~/.exports" >> ~/.bashrc
echo "export PATH=~/.local/bin:\$PATH" >> ~/.bashrc
source ~/.bashrc

echo "Installing zoxide"
curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh

echo "removing neovim configs"
rm -rf ~/.config/nvim
rm -rf ~/.local/share/nvim
mkdir ~/.config
ln -s "$(realpath "$script_dir/nvim")" ~/.config/nvim

echo "Installing clangd config"
rm -rf ~/.config/clangd
ln -s "$(realpath "$script_dir/clangd")" ~/.config/clangd

echo "Installing vimrc"
cp $script_dir/.vimrc ~/.vimrc

echo "Installing gdb config"
cp $script_dir/.gdbinit ~/.gdbinit
cp $script_dir/.inputrc ~/.inputrc

echo "Installing apt packages (tmux, fd, ripgrep, less, ...)"
sudo apt update
sudo apt install -y tmux fd-find ripgrep less libfuse2 xclip xsel bvi unzip
# Debian/Ubuntu ship fd as `fdfind` to avoid a name clash; expose it as `fd`
mkdir -p ~/.local/bin
if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
  ln -sf "$(command -v fdfind)" ~/.local/bin/fd
fi
for cmd in fd rg less; do
  if ! command -v "$cmd" >/dev/null 2>&1 && [ ! -x ~/.local/bin/"$cmd" ]; then
    echo "Failed to install $cmd"
    failed_installs="$failed_installs $cmd"
  fi
done

echo "Installing tmux"
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cp $script_dir/.tmux.conf ~/.tmux.conf

echo "Installing yazi"
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source ~/.cargo/env

echo "Updating Rust"
if ! command -v rustup >/dev/null 2>&1; then
  echo "Rust is not installed"
  exit 1
fi
rustup update
# used by the neovim lang.rust extra (rustaceanvim)
rustup component add rust-analyzer

if ! command -v cargo >/dev/null 2>&1; then
  echo "Cargo is not installed"
  exit 1
fi

# Use the prebuilt release instead of compiling from source: the cargo build
# takes many minutes with little output and looks like a hang.
YAZI_VERSION="v26.1.4"
yazi_tmp="$(mktemp -d)"
if curl -sSfL --connect-timeout 15 --max-time 300 \
  "https://github.com/sxyazi/yazi/releases/download/${YAZI_VERSION}/yazi-x86_64-unknown-linux-gnu.zip" \
  -o "$yazi_tmp/yazi.zip" </dev/null &&
  unzip -q -o "$yazi_tmp/yazi.zip" -d "$yazi_tmp"; then
  install -m 755 "$yazi_tmp"/yazi-x86_64-unknown-linux-gnu/yazi "$yazi_tmp"/yazi-x86_64-unknown-linux-gnu/ya ~/.local/bin/
fi
rm -rf "$yazi_tmp"
if ! ~/.local/bin/yazi --version >/dev/null 2>&1; then
  echo "Failed to install yazi"
  failed_installs="$failed_installs yazi"
fi

mkdir ~/.config/yazi
git clone https://github.com/yazi-rs/flavors.git ~/.config/yazi/flavors
cp $script_dir/theme.toml ~/.config/yazi/

echo "Install atuin"
# stdin is closed so `atuin setup` can never block waiting for input
atuin_script="$(mktemp)"
if ! { curl -LsSf --connect-timeout 15 https://setup.atuin.sh -o "$atuin_script" &&
  timeout 300 sh "$atuin_script" --non-interactive </dev/null; }; then
  echo "Failed to install atuin"
  failed_installs="$failed_installs atuin"
fi

echo "Installing aliases"
cp $script_dir/.aliases ~/
cp $script_dir/.setup_tooling ~/
echo "source ~/.aliases" >> ~/.bashrc
echo "source ~/.setup_tooling" >> ~/.bashrc
echo '. "$HOME/.atuin/bin/env"' >> ~/.bashrc

echo "Installing neovim"
# LazyVim and the lang.rust extra require neovim >= 0.12
NVIM_VERSION="v0.12.4"
sudo apt remove -y neovim
mkdir -p ~/.local/bin
wget -O ~/.local/bin/nvim "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-x86_64.appimage"
chmod +x ~/.local/bin/nvim

if ! ~/.local/bin/nvim --version | head -1 | grep -qE 'v0\.(1[2-9]|[2-9][0-9])'; then
  echo "Failed to install neovim >= 0.12"
  exit 1
fi

echo "Make sure to update neovim plugins with Lazy and install LSP from Mason"

echo "Installing Claude Code settings"
if [[ -d ~/.claude ]]; then
    rm -rf ~/.claude
    mkdir -p ~/.claude
fi
cp $script_dir/claude/* ~/.claude/

echo "Installing go"
GO_VERSION="go1.23.4"
sudo rm -rf /usr/local/go
curl -sSfL "https://go.dev/dl/${GO_VERSION}.linux-amd64.tar.gz" -o /tmp/go.tar.gz
sudo tar -C /usr/local -xzf /tmp/go.tar.gz
rm -f /tmp/go.tar.gz
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
if ! /usr/local/go/bin/go version >/dev/null 2>&1; then
  echo "Failed to install go"
  failed_installs="$failed_installs go"
fi

echo "Installing lazygit"
LAZYGIT_VERSION="0.44.1"
curl -sSfL -o /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
tar -xf /tmp/lazygit.tar.gz -C /tmp lazygit
sudo install /tmp/lazygit -D -t /usr/local/bin/
rm -f /tmp/lazygit.tar.gz /tmp/lazygit
if ! command -v lazygit >/dev/null 2>&1; then
  echo "Failed to install lazygit"
  failed_installs="$failed_installs lazygit"
fi

echo "Installing rtk"
if ! curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh; then
  echo "Failed to install rtk"
  exit 1
fi
if ! rtk init -g; then
  echo "Failed to initialize rtk"
  exit 1
fi

if [ -n "$failed_installs" ]; then
  echo "The following installs failed:$failed_installs"
fi
