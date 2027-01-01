# Agent Guidelines

This is a personal developer dotfiles/setup repository targeting macOS (and Linux).

## Key Files

| File | Purpose |
|------|---------|
| [setup.sh](setup.sh) | Bootstrap script: installs Homebrew, configures zsh, installs mise and tools |
| [zshrc.zsh](zshrc.zsh) | Zsh config: locale, aliases, prompt, completion |
| [.gitconfig](.gitconfig) | Git global include config used by `setup.sh` |
| [.pre-commit-config.yaml](.pre-commit-config.yaml) | Hooks that [prek](https://prek.j178.dev/) runs on every commit and in `make check` |
| [mise.toml](mise.toml), [mise.lock](mise.lock) | Pinned versions and checksums of the tools that the hooks need |
| [.github/](.github/) | CI workflows and Dependabot configuration |
| [.devcontainer/](.devcontainer/) | Dev container configuration and post-create script |
| [aws_config.example.ini](aws_config.example.ini) | AWS SSO config template (merge into `~/.aws/config`) |
| [Makefile](Makefile) | `make check` runs every hook on all files |

## Build / Lint

```sh
make check   # runs: prek run --all-files --show-diff-on-failure
```

Tool versions are pinned in [mise.toml](mise.toml) and their checksums in [mise.lock](mise.lock). To upgrade a tool, change its version in `mise.toml`, run `mise lock`, and commit both files. Dependabot does not cover mise, so these upgrades are manual. `mise.lock` uses format 5: keep `min_version` in `mise.toml` at 2026.11.15 or later, because older releases cannot read it. If `mise lock` moves the file to a newer format, raise `min_version` to match.

The dev container installs the tools and the git hook. Elsewhere, run `mise trust && mise install && mise exec -- prek install --allow-missing-config` once. The upstream `pre-commit` cannot run this configuration, because it uses hooks that are built into prek.

Hooks run the tools found on `PATH`. Install them with mise or any other way; CI uses the versions in `mise.toml`.

If `gitleaks-history` blocks an amend that removes a secret, run `git commit --amend --no-verify`, then `make check` before you push. If the secret was already pushed, revoke it: CI only detects the leak after the fact.

Do not edit files until a commit finishes: prek takes unstaged edits out of the working tree while the hooks run, and an edit saved in that time can be lost for good. If a commit was killed and unstaged edits are missing, restore them with `git apply ~/.cache/prek/patches/<file>.patch`.

When you add a hook, add its tool to `mise.toml` instead of using a remote hook repository in [.pre-commit-config.yaml](.pre-commit-config.yaml): prek can build such a hook from source, and CI does not cache the result.

## CI

- `check.yml` runs `make check`.
- `codeql.yml` scans the workflows. CodeQL does not support shell scripts; `shellcheck` covers them.
- `verify-lockfile.yml` checks `.github/workflows/actions.lock`. After changing any `uses:`, run `gh actions-lock` (the dev container installs it; elsewhere, run `gh extension install github/gh-actions-lock` once) and commit the lock file; never edit it by hand.
- [Dependabot](.github/dependabot.yml) opens monthly pull requests for action updates: one for all minor and patch updates, and one for each major update. Each also updates `actions.lock`.

## Shell Script Conventions

- `setup.sh` begins with a guard that exits unless Bash is running it. Other scripts do not need one. The guard checks no version, and it uses `[` because other shells may lack `[[ ]]`
- Use `set -euo pipefail` in scripts that are executed. Leave it out of `zshrc.zsh`: that file is sourced, so the options would stay on in the interactive shell, where one failed command would close it
- Support `TRACE=1` for debug output via `[[ -n "${TRACE:-}" ]] && set -x`
- Use `[[ ]]` for conditionals when writing Bash-targeted scripts
- Indent shell scripts with spaces; `prek` formats them with `shfmt`, which reads its options from [.editorconfig](.editorconfig). Do not pass formatting flags to `shfmt`: any of them makes it ignore that file

## Managed Tools (via [mise](https://mise.jdx.dev/))

`setup.sh` installs these globally: go, terraform, kubectl, k9s, uv, bun, prek, node, python. In this repository, the versions in `mise.toml` take precedence.

## Locale

Default locale is `zh_TW.UTF-8` (see `zshrc.zsh`).
