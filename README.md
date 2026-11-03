# My-dotfiles

My Arch Linux dotfiles — HyDE (Hyprland) desktop configuration, shell setup, and app configs.

## Screenshots

The "Nothing" monochrome theme (black, white and a single red accent) applied across the desktop:

| Desktop | Terminal (fastfetch) | Editor (Neovim / LazyVim) |
|---|---|---|
| ![Hyprland desktop](screenshots/desktop.png) | ![kitty running fastfetch](screenshots/terminal.png) | ![Neovim with LazyVim](screenshots/nvim.png) |

Captured on a single 1920x1080 laptop display with Wayland, Hyprland 0.56 and kitty 0.49.
The network name in the status bar is blurred on purpose.

## Structure

The repo mirrors the home directory layout so it can be symlinked or copied directly:

```
.
├── .zshrc / .zshenv / .bashrc / .profile ...   # shell configs (root)
├── .gitconfig                                   # git identity + credential helper
├── .fonts / .icons / .themes                    # theme assets
└── .config/                                     # app configurations
    ├── hypr/            # Hyprland (window manager, hyprlock, hyprpaper)
    ├── hyde/            # HyDE config (wallbash) — theme cache excluded
    ├── waybar/          # status bar
    ├── rofi/            # launcher
    ├── kitty/           # terminal
    ├── nvim/            # Neovim
    ├── zsh/             # ZDOTDIR config (plugins, prompt, user.zsh)
    ├── fastfetch/       # system fetch
    ├── starship/        # prompt (if used)
    ├── btop/ cava/ dunst/ fish/ ...             # utilities
    └── ...
```

## What's excluded

- `~/.config/cfg_backups/` — HyDE theme-switch backups
- `~/.config/hyde/themes/` — wallpaper/theme cache (~300 MB)
- caches, history, and session data (`.zcompdump`, `.zsh_history`, etc.)
- credentials (`.git-credentials`, `~/.config/gh/hosts.yml`)

## Restore

Symlink-based restore (recommended):

```bash
git clone https://github.com/AspenQlio/My-dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

`install.sh` is idempotent and never deletes anything: if a file already exists
where a symlink should go, it asks first and moves the original to
`~/.dotfiles-backup/<timestamp>/`. Useful flags:

```bash
./install.sh --dry-run   # print what would change, touch nothing
./install.sh --yes       # back up and link without prompting
./install.sh --unlink    # remove only the symlinks that point into this repo
```

Doing it by hand is also fine:

```bash
git clone https://github.com/AspenQlio/My-dotfiles.git ~/dotfiles
cd ~/dotfiles

# shell + git config
ln -sf ~/dotfiles/.zshrc ~/.zshrc
ln -sf ~/dotfiles/.zshenv ~/.zshenv
ln -sf ~/dotfiles/.gitconfig ~/.gitconfig

# app configs
for d in .config/*/; do
  ln -sfn ~/dotfiles/$d ~/$d
done
```

Or copy directly:

```bash
cd ~/dotfiles && cp -r .zshrc .zshenv .gitconfig .config ~/
```
