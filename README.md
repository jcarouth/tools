# tools

Small personal command-line tools. Each tool lives in its own folder with its entry point named after the folder (`<name>/<name>`) and its own README.

| Tool | What it does |
|---|---|
| [repo-standards](repo-standards/) | Checks a git repo against my repo standards (identity, merge settings, rulesets, Conventional Commits) and applies the fixes I approve |

## Install

```
git clone git@github.com:jcarouth/tools.git ~/projects/tools
~/projects/tools/install.sh ~/.dotfiles/bin    # or any bin dir on PATH; default ~/.local/bin
```

`install.sh` links every tool into the bin dir, so `git pull` updates the installed tools. Re-run it after a new tool is added.

## Later

- Homebrew: add `Formula/` here and `brew tap jcarouth/tools https://github.com/jcarouth/tools`, one formula per tool, installed from per-tool tags (`<tool>-vX.Y.Z`).
- Windows: add a Scoop `bucket/` here; tools need a `.cmd` shim instead of a shebang.
