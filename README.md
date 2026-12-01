# dotfiles

Configs for a Fedora + Hyprland workstation, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Provisioned by the `dotfiles` role in [workstation](https://github.com/orjangj/workstation).

## Layout

One directory per package; each mirrors the paths under `$HOME`:

```
hypr/.config/hypr/hyprland.lua   ->  ~/.config/hypr/hyprland.lua
bash/.bashrc                     ->  ~/.bashrc
bin/.local/bin/dirdiff           ->  ~/.local/bin/dirdiff
```

`.stowrc` sets `--target=~` and `--no-folding`: only tracked files become symlinks, directories stay real, so
files an app writes next to them (`~/.config/bash/50-local.bash`, `~/.config/hypr/local/*.lua`) stay local and
never land in the repo.

## Install

```
git clone https://github.com/orjangj/dotfiles.git ~/projects/git/dotfiles
cd ~/projects/git/dotfiles
stow */
```

Stow aborts without changes if a plain file is in the way; move it aside and run again.

## Daily use

| Task | Command (in the repo) |
|---|---|
| Edit | edit the file in place (`~/.config/...` is a link to the repo) |
| Commit | `git status`, `git diff`, `git commit`, `git push` |
| Add a file to a package | create it under the package, then `stow -R <pkg>` |
| Track an existing config | `mkdir -p foo/.config/foo && mv ~/.config/foo/foo.conf foo/.config/foo/ && stow foo` |
| Drop a package | `stow -D foo && git rm -r foo` |
| After a pull | `stow -R */` (also removes links to deleted files) |
| Check | `stow -n -v -R */` (dry run), `chkstow -b -t ~` (broken links) |

## Not tracked

Files the app rewrites with an atomic save (replaces the symlink with a plain file) or that hold machine-local
values: `btop.conf`, VS Code `settings.json`, GTK `bookmarks`, `~/.config/bash/50-local.bash`.
