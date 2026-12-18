# lf (Larry File Manager) Configuration

A feature-rich lf configuration with image previews, git integration, fuzzy search, and more.

## Directory Structure

```
lf/
├── lfrc                # Main lf configuration
├── preview             # File preview script
├── cleaner             # Preview cleanup script
├── git_status_info.sh  # Per-file git status markers (on-load hook)
├── icons               # Nerd Fonts icon mappings
├── colors              # Terminal color scheme
├── rg_search.sh        # ripgrep + fzf search script
├── fd_search.sh        # fd + fzf file search (default/hidden/ignored/invisible modes)
├── keyhelp.sh          # Keybinding cheat sheet (reads the `##` notes in lfrc)
├── lf.sh               # Launcher: refreshes the terminal background before starting lf
└── README.md           # This file
```

## Prerequisites

### Core Tools (Required)

| Tool | Purpose | Installation |
|------|---------|--------------|
| `lf` | File manager | `brew install lf` / `apt install lf` |
| `fzf` | Fuzzy finder | `brew install fzf` / `apt install fzf` |
| `bat` | Code syntax highlighting | `brew install bat` / `apt install bat` |
| `fd` | Fast file finder (find alternative) | `brew install fd` / `apt install fd-find` |
| `ripgrep` (rg) | Fast grep | `brew install ripgrep` / `apt install ripgrep` |
| `zoxide` | Smart cd | `brew install zoxide` / See [zoxide install](https://github.comajeetdsouza/zoxide) |

### Image Preview Tools

| Tool | Platform | Quality | Installation |
|------|----------|---------|--------------|
| **chafa** | X11 + Wayland + Sixel | ★★★★★ | `brew install chafa` / `apt install chafa` |
| **kitty icat** | Kitty only | ★★★★★ | Use Kitty terminal |
| **ctpv** | X11 + Wayland | ★★★★ | `brew install ctpv` / build from source |

**Recommendation**: Install `chafa` — works on any terminal with Sixel support (iTerm2, WezTerm, Ghostty, Kitty, Konsole) and requires no X11/Wayland.

**Note**: The current config uses `ctpv` for convenience. If you encounter issues with newer lf versions, switch to pure chafa.

### Optional Tools

| Tool | Purpose | Used For |
|------|---------|----------|
| `exa` / `eza` | ls alternative | File stats display |
| `gio` (glib) | Trash management | `x` / `:delete`; Ubuntu ships it in `libglib2.0-bin`, macOS needs `brew install glib` |
| `jq` | JSON processor | npm scripts (in lfrc) |
| `glow` | Markdown renderer | .md file preview |
| `darklight` | Theme detection (macOS only) | Fallback when `DOTFILES_APPEARANCE` is unset |
| `chafa` | Terminal image renderer | Images, PDFs, videos |

### Archive & Document Tools

| Tool | Format | Installation |
|------|--------|--------------|
| `tar` | .tar, .tar.gz, .tar.bz2, .tar.xz | Built-in |
| `unzip` | .zip, .jar, .war, .ear | Built-in |
| `unrar` | .rar | `apt install unrar` |
| `7z` | .7z | `apt install p7zip-full` |
| `w3m` | HTML rendering | `apt install w3m` |
| `catdoc` | .doc files | `apt install catdoc` |
| `docx2txt` | .docx files | `pip install docx2txt` |
| `odt2txt` | .odt, .ods, .odp | `apt install odt2txt` |
| `ssconvert` | Spreadsheets | `apt install gnumeric` |
| `pdftoppm` | PDF to image | `apt install poppler-utils` |

### Media Tools

| Tool | Purpose | Installation |
|------|---------|--------------|
| `exiftool` | Audio/video metadata | `brew install exiftool` / `apt install libimage-exiftool-perl` |
| `transmission-show` | Torrent files | `apt install transmission-cli` |
| `iso-info` | ISO metadata | `apt install iso-info` |

## Installation

### 1. Install lf

```bash
# macOS
brew install lf

# Ubuntu/Debian
sudo apt install lf

# Or build from source
go install github.com/gokcehan/lf@latest
```

### 2. Install Dependencies

```bash
# macOS
brew install chafa eza fzf fd ripgrep bat zoxide glow

# optional (improves the experience)
brew install poppler ffmpegthumbnailer exiftool w3m

# Ubuntu/Debian
sudo apt install chafa eza fzf fd-find ripgrep bat zoxide glow \
    w3m catdoc odt2txt unrar p7zip-full gnumeric poppler-utils
```

### 3. Link Configuration

```bash
# Create directories
mkdir -p ~/.config/lf
mkdir -p ~/.local/bin

# Link files
ln -sf ~/.config/dotfiles/lf/lfrc ~/.config/lf/lfrc
ln -sf ~/.config/dotfiles/lf/icons ~/.config/lf/icons
ln -sf ~/.config/dotfiles/lf/colors ~/.config/lf/colors

# Install ctpv (optional, for quick previews)
# macOS
brew install ctpv
# Ubuntu: build from source or use chafa directly
```

### 4. Install Nerd Fonts

This configuration uses Nerd Fonts for icons. Install one:

```bash
# macOS
brew install --cask font-jetbrains-mono-nerd-font

# Or download from https://www.nerdfonts.com
```

Configure your terminal to use the Nerd Font.

### 5. Configure Your Shell

Add to `~/.bashrc` or `~/.zshrc`:

```bash
# lf shell integration (cd on exit)
lfcd () {
    tmp="$(mktemp)"
    lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir="$(cat "$tmp")"
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}
alias lf='lfcd'
```

## Key Bindings

### Navigation
| Key | Action |
|-----|--------|
| `h/j/k/l` | Navigate (or arrow keys) |
| `g` / `G` | Go to top/bottom |
| `Enter` | Open file or enter directory |
| `i` | Prefix for the preview actions below |
| `id` | Show the selected file's diff (git gutter) in a pager (`ov`) |
| `ip` | Show the selected file's current content in a pager (`ov`) |
| `iP` | Show the selected file's current content with line numbers in a pager (`ov`) |
| `?` | Keybinding cheat sheet: fuzzy-search every binding by its description, `enter` runs it (replaces the default backward search, `<esc>` cancels) |
| `q` | Quit |

### File Operations
| Key | Action |
|-----|--------|
| `o` | Prefix for the create actions below |
| `od` | Create new directory |
| `of` | Create new file |
| `x` | Move to trash (gio) after a confirmation |
| `.` | Toggle hidden files |

### Git Commands
| Key | Action |
|-----|--------|
| `gP` | git push |
| `gp` | git pull |
| `gs` | git status |
| `gd` | diffstat of the repository |
| `gr` | git remote -v |
| `gm` | git commit |
| `gI` | repository info |
| `ge` | run a git command (prompt) |
| `gc` | Browse changed files in fzf (enter: open, `ctrl-d`: diff) |
| `gD` / `gC` | Full-file / compact diff of the selected file via delta |

### Git Status in the File List

When browsing a git repository, every changed file shows a status marker on
the right side of the pane (the `custom` info column), refreshed on each
directory load by `git_status_info.sh`:

| Marker | Meaning | Color |
|--------|---------|-------|
| `M` | modified (worktree) | yellow |
| `M` | modified (staged) | green |
| `MM` | staged + unstaged changes | yellow |
| `A` | added | green |
| `D` | deleted | red |
| `R` / `C` | renamed / copied | magenta |
| `UU` | merge conflict | bold red |
| `??` | untracked | dim |
| `●` | directory contains changes | yellow |

Directories `●` are aggregated from the changed files below them, so going
up a level still shows which subdirectory is dirty. The same dot also marks
a repository root when the pane is outside that repository (e.g. a workspace
directory containing several projects): each child directory with a `.git`
is checked, and its result is cached for about 10 seconds so navigating
through the workspace does not re-run git on every repository for every
keypress.

Untracked files show `??`; a newly created untracked directory shows `??`
until you enter it (its children are then listed individually). Enable or
disable the feature via the `on-load` hook and `set info custom` in `lfrc`.
Inside a repository the script runs a single `git status` per directory load
(not one per file).


### Search & Jump
| Key | Action |
|-----|--------|
| `f` | Prefix for the search actions below |
| `ff` | Find by name (`find`) → pick with fzf → fill the `:fzf ` command line |
| `fe` | Pick any file with fzf → open in `$EDITOR` |
| `fw` | Raw `fzf` |
| `fg` | Live ripgrep content search with a bat preview |
| `fj` | Jump to a file or directory (fd + fzf) |
| `fs` | ripgrep content search |
| `fd` | Find files (respects `.gitignore`) |
| `fh` | Find files including hidden dots (respects `.gitignore`) |
| `fi` | Find files ignoring `.gitignore` (no hidden dots) |
| `fa` | Find everything: hidden dots + ignored files |
| `fS` | Find only what the default search hides: hidden dots ∪ git-ignored files |

`fS` complements the normal search instead of duplicating `fa`: the file list is
computed once (hidden entries from `fd`, the rest from
`git ls-files --others --ignored`), so a repository's ignored build output and
hidden dotfiles are searchable without the noise of the whole tree.

### Keybinding Descriptions

Every `map` in `lfrc` is preceded by a `## description` line. `keyhelp.sh`
reads those pairs, lists them in fzf (`?`), and replays the picked binding
through `push` — so the cheat sheet can never drift from the real keymap.
Add descriptions for new bindings the same way.

### Zoxide Integration
`z` and `zi` are commands rather than key bindings, so they are run from the
command line (`:`):

| Command | Action |
|---------|--------|
| `:z [query]` | Jump to a directory with zoxide (skips `$PWD`) |
| `:zi` | Interactive zoxide jump |

## Preview Configuration

The config uses `ctpv` for fast image previews. For maximum compatibility, use chafa directly.

### Current Setup (ctpv)

```rc
set previewer ctpv
set cleaner ctpvclear
&ctpv -s $id
&ctpvquit $id
```

### Alternative: Pure chafa

If ctpv causes issues, edit `~/.config/lf/lfrc`:

```rc
set previewer ~/.config/lf/preview
set cleaner ~/.config/lf/cleaner
```

### Terminal Sixel Support

Image previews require Sixel support. Check if your terminal supports it:

| Terminal | Sixel Support |
|----------|---------------|
| iTerm2 | ✅ Native |
| WezTerm | ✅ Native |
| Ghostty | ✅ Native |
| Kitty | ✅ Native |
| Konsole | ✅ Native |
| GNOME Terminal | ❌ |
| macOS Terminal | ❌ |

### Preview File Types

| Extension(s) | Preview Method |
|--------------|----------------|
| Images (jpg, png, gif, webp, etc.) | chafa / ctpv |
| PDF | chafa (renders first page) |
| Video (mp4, mkv, avi, etc.) | chafa (first frame) |
| EPUB, CBZ, CBR | chafa (cover) |
| Markdown (.md, .markdown, .mdx, .mkd, ...) | glow (light/dark from the terminal background) |
| Source code | bat (syntax highlighting) |
| Archives (.tar, .zip, .7z, etc.) | List contents |
| Audio | exiftool metadata |
| Documents (.doc, .docx, .odt) | Text extraction |
| Man pages | man + col |
| HTML | w3m dump |

Markdown is rendered with an explicit glow style because glow's automatic
style cannot detect the terminal background through the preview pipe. The
style comes from `LF_GLOW_STYLE` (any glow style name), then the terminal
background (`DOTFILES_APPEARANCE` is `light` or `dark`), then `darklight`
(macOS), and finally defaults to `dark`.

The background is detected by `theme-detect`, which sends an OSC 11 query to
the terminal. The reply arrives on `/dev/tty`, so it must be read while nothing
else owns the terminal. It is therefore **not** called from `lf/preview`: lf
(tcell) keeps a read pending on `/dev/tty` and would steal the reply, and
switching the tty to raw mode there would also disturb lf. Instead:

- `export.sh` runs it at every shell startup (a fresh query, not an inherited
  value), and
- `lf/lf.sh` runs it right before starting lf, so a light/dark switch made
  after the shell started is picked up on the next `lf` launch.

`alias.sh` wires the launcher up as `alias lf="~/.config/dotfiles/lf/lf.sh"`.
`command lf`, scripts, and `lfcd` bypass the alias and use the value inherited
from the shell. When the terminal does not answer the query, the previous
value is kept instead of guessing.

In fish, the shell already queries the background itself
(`fish_terminal_color_theme`, including light/dark switches reported through
mode 2031) and `fish/config.fish` mirrors it into `DOTFILES_APPEARANCE`.
Non-interactive fish subprocesses (prompt helpers such as tide's `fish -c`)
re-source the config while the parent shell is reading input, so `export.sh`
skips the query there (`DOTFILES_SHELL_INTERACTIVE=0`); querying there would
race with the parent shell and the reply would be inserted into the command
line.

Symlinks are followed before previewing, so the pane shows the target's
content (image, text, archive listing, directory listing, ...) rather than
the literal `symbolic link to ...` text. Broken or looping links show an
explicit `broken symbolic link` message.

Non-UTF-8 text files (GBK, Big5, Shift-JIS, EUC, Latin-1, UTF-16, ...) are
detected with `chardet` and converted to UTF-8 via `iconv` before previewing,
so legacy-encoded files render without mojibake. Requires `iconv` (coreutils)
and `chardet` (python3-chardet).

## Troubleshooting

### Images not showing

1. Ensure `chafa` is installed: `chafa --version`
2. Check terminal supports Sixel
3. For ctpv: Ensure it's running: `ctpv -s $id`

### ~~ctpv errors with newer lf~~

~~If you see API errors, switch to pure chafa preview script or use [ueberzugpp](https://github.com/jstkdng/ueberzugpp).~~

### Nerd Fonts icons not showing

1. Install a Nerd Font
2. Configure terminal to use it
3. Check `icons` file is linked to `~/.config/lf/icons`

### Permission denied on scripts

```bash
chmod +x ~/.config/lf/preview
chmod +x ~/.config/lf/cleaner
chmod +x ~/.local/bin/lf
```

## Customization

### Change Preview Backend

Edit `~/.config/lf/lfrc`:

```rc
# Use ctpv (default)
set previewer ctpv
set cleaner ctpvclear

# Or use chafa directly
# set previewer ~/.config/lf/preview
# set cleaner ~/.config/lf/cleaner
```

### Change Icons

Edit `~/.config/lf/icons` - uses same format as vim-devicons.

### Change Colors

Edit `~/.config/lf/colors` - uses dircolors format.

## See Also

- [lf GitHub](https://github.com/gokcehan/lf)
- [lf Wiki - Previews](https://github-wiki-see.page/m/gokcehan/lf/wiki/Previews)
- [chafa](https://github.com/hpjansson/chafa)
- [ctpv](https://github.com/NikitaIvanovV/ctpv)
- [Nerd Fonts](https://www.nerdfonts.com)
