# dotfiles

Lean, portable Git configuration for macOS and Linux.

## What's included

| File | Purpose |
| --- | --- |
| `.gitconfig` | User identity, `nano` as editor, `main` as the default branch, and portable Git defaults (`core.excludesfile`, prune on fetch, rebase on pull, histogram diffs, `zdiff3` conflicts, `rerere`, and similar). |
| `.gitignore` | Global ignore rules for OS metadata, swap/backup files, and editor temp files. Project-specific ignores stay in each repo. |
| `install.sh` | Symlinks the managed files into `$HOME`. |
| `config.sh` | Wrapper that runs `install.sh`, so the original entry point still works. |

## Install

Clone the repo anywhere, then run the installer. It resolves its own directory, so the clone does not have to live in `~/dotfiles`.

```bash
git clone https://github.com/aghoukad/dotfiles.git
cd dotfiles
./install.sh
```

Preview changes without writing anything:

```bash
./install.sh --dry-run
```

`./config.sh` accepts the same flags and calls `install.sh`.

## Symlinks and backups

The installer creates symlinks in `$HOME` that point at the files in this repository. Editing `~/.gitconfig` or `~/.gitignore` edits the repo copy.

- If a managed path is already a symlink to this repo, re-running the installer is a no-op.
- If a regular file already exists, or a symlink points somewhere else, the installer moves it to `~/.dotfiles-backup/<timestamp>/` and then creates the new symlink.
- Directories are left alone; the installer exits instead of replacing them.

After install, confirm the global ignore file is active:

```bash
git config --get core.excludesfile
# ~/.gitignore
```
