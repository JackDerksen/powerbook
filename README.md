# powerbook

---

<img width="5120" height="2824" alt="CleanShot 2026-10-23 at 4 46 20 PM@2x" src="https://github.com/user-attachments/assets/4ba9af51-2a5b-4b17-b438-23349897afd8" />

This is my highly-customized macOS development environment, which I'm currently using on my beloved MacBook Pro. 

It's built around a few fully-bespoke tools and my custom "viis" colourscheme -- inspired by Monokai.

---

## The Tools

### Terminal & Shell
- **[Ghostty](https://ghostty.org/)** - Modern, fast GPU-accelerated terminal emulator with all the features you need, done correctly. It was the best in the game for a long time, but now I'm working on a replacement 😈 I'll still give you my config for it here, at least.
- **Carbon** - My own work-in-progress macOS terminal, built on Ghostty's embedded Metal core with native AppKit tabs and splits, and set up for viis and Geist Mono out of the box. It's private for now, so the installer doesn't include it.
- **[Starship](https://starship.rs/)** - Just a nice, lightweight cross-shell prompt that's easy to customize.

### Editors
- **[Redox](https://github.com/JackDerksen/redox)** - My own terminal-based editor, built from the ground up to meet my needs and preferences. Don't worry -- it still supports configuration, just for you!
- **[Zed](https://zed.dev/)** - For when I need a bit more power than Redox can provide. Lightly customized, with my own theme and stuff. Zed still has by far the best vim mode of any mainstream editor I've used.

### Other CLI Stuff
- **[lx-cli](https://github.com/JackDerksen/lx-cli)** - `lx` is my own alternative to the traditional `ls` command, with nicer formatting and lots of customization options.
- **[pomo](https://github.com/JackDerksen/pomo)** - A mostly vibe-coded, customizable CLI pomodoro timer that I use all the time.
- **[Cloak](https://github.com/JackDerksen/cloak)** - Another vibe-coded one: switches the colour theme of all my tools at once, from a picker with a live preview or a single command. It uses my viis configs as the template for about 47 built-in themes. You could actually use it to theme basically every app listed here!
- **[Skim](https://github.com/skim-rs/skim)** - A Rust port of FZF, a command-line **file** fuzzy finder.
- **[FD](https://github.com/sharkdp/fd)** - A fast alternative to `find`. I use it with Skim to find files and directories.
- **[Scoundrel](https://github.com/JackDerksen/scoundrel)** - My terminal take on the solo dungeon-crawling card game, built with [MinUI](https://crates.io/crates/minui). For when I need a break.


## Worthwhile Mentions

- My typeface of choice pretty much everywhere is [Geist Mono](https://vercel.com/font?type=mono) (along with [its non-monospace counterpart](https://vercel.com/font) for other applications). It's the only typeface I've stuck with for over a year, and I don't see myself switching any time soon.
- [Obsidian](https://obsidian.md/) and Redox cover pretty much all of my notes.
- [Raycast](https://www.raycast.com/) is a must, I won't elaborate further.
- [Helium](https://helium.computer/) is my favourite browser, I've been using it since *looong* before its public beta. Using it alongside [Kagi](https://kagi.com/) has been a wonderfully zen experience.
- [Transmission](https://github.com/transmission/transmission) and [IINA](https://github.com/iina/iina) have me covered for all my media acquisition and consumption needs.
- I use [gowall](https://github.com/Achno/gowall) to tune all of my wallpapers to the "viis" theme. The base wallpapers generally come from [Unsplash](https://unsplash.com/t/3d-renders).

---

## Install

Clone this repository on macOS, then run:

```sh
git clone https://github.com/JackDerksen/powerbook.git
cd powerbook
./install.sh --dry-run
./install.sh
```

The script installs Homebrew if needed, then uses [Brewfile](Brewfile) to install the apps, fonts, and shell tools. Redox comes from my Homebrew tap, `lx-cli` comes from Cargo, Scoundrel is built from its GitHub repository with Cargo, and pomo and Cloak are built from theirs with Go (both into `~/.local/bin`). The Brewfile also includes the tools referenced by the dotfiles: Bun, zoxide, zsh-autosuggestions, GNU grep, fastfetch, cbonsai, and cloc, plus Rust and Go for the builds. Already-installed Homebrew packages and existing `lx`, `pomo`, `scoundrel` and `cloak` commands are left at their current versions.

Each included configuration file is symlinked into `~/.config/`, with `.zshrc` and `.zsh_aliases` linked into your home directory. Existing files and symlinks are moved into a private, timestamped directory under `~/.local/state/powerbook/backups/` before replacement. Other files in the same configuration directories are preserved. Rerunning the script skips links that are already correct. Keep this checkout in place: edits to linked settings also change the files in this repository.

The included settings apply the viis themes, fonts, editor preferences, and shell bindings. To switch every tool to another theme, run `cloak`; `cloak undo` puts back what the last switch changed. Cloak writes through the symlinks, so switching themes also changes the configuration files in this repository; `cloak apply viis` restores the originals. Zed installs Catppuccin Icons automatically when it starts. Restart Ghostty and Zed, and open a new zsh session after installation. If zsh isn't already your login shell, set it with `chsh -s /bin/zsh`.

Kagi sign-in and browser search preferences, Raycast permissions and preferences, and choosing a wallpaper still need to be handled manually; this repository doesn't include those settings or a wallpaper. To recolour a wallpaper with the included palette:

```sh
gowall convert /path/to/wallpaper.jpg -t viis
```
