#!/bin/bash

set -euo pipefail

[[ -n "${TRACE:-}" ]] && set -x

# Shims for non-interactive programs such as editors, full activation for interactive shells.
# shellcheck disable=SC2016  # must expand when the shell starts, not now.
echo 'eval "$(mise activate bash --shims)"' >>~/.profile
# shellcheck disable=SC2016  # must expand when the shell starts, not now.
echo 'eval "$(mise activate bash)"' >>~/.bashrc

mise trust .
mise install
# Do not block commits on branches without a hook config.
mise exec -- prek install --allow-missing-config

# Sign commits with the first key in the forwarded SSH agent. The `key::` prefix avoids needing a
# key file.
# See: https://code.visualstudio.com/remote/advancedcontainers/sharing-git-credentials
if ssh-add -l >/dev/null 2>&1; then
    # Create this file so that `--global` writes here. If it created ~/.gitconfig, VS Code would not
    # copy the host's.
    mkdir -p ~/.config/git
    touch ~/.config/git/config
    pubkey="$(ssh-add -L | head -1)"
    git config --global user.signingkey "key::${pubkey}"
    git config --global gpg.format "ssh"
    git config --global commit.gpgsign true

    echo "Configured Git signing key from SSH agent."
else
    echo "Warning: No SSH agent or keys available. Git commit signing is not configured." >&2
fi

# Global, not in mise.toml: CI does not need gh. The extension updates
# .github/workflows/actions.lock.
mise use -g gh
mise exec -- gh extension install github/gh-actions-lock

# Personal tools. Keep them after the project setup, so that a failed download cannot skip it.
curl -fsSL https://claude.ai/install.sh | bash
# Global, not in mise.toml: general tools, some only for manual use, that CI does not need.
# ponytail's hooks also need node.
mise use -g node python uv

mise exec -- uv tool install -p 3.13 serena-agent
serena init
sed -i 's/^web_dashboard_open_on_launch:.*/web_dashboard_open_on_launch: false/' ~/.serena/serena_config.yml
serena setup claude-code

claude plugin marketplace add DietrichGebert/ponytail
claude plugin install ponytail@ponytail

# The gh token expires after a few hours, so fetch it on each connection instead of storing it.
# shellcheck disable=SC2016  # must expand when Claude Code connects, not now.
claude mcp add-json --scope user github '{"type":"http","url":"https://api.githubcopilot.com/mcp","headersHelper":"echo \"{\\\"Authorization\\\": \\\"Bearer $(gh auth token)\\\"}\""}'

mise exec -- npx -y ctx7 setup --claude --mcp --oauth -y

# Optional per-user steps, not in version control. Keep them last, so that they can use and override
# everything above.
if [[ -f ".devcontainer/post_create.local.sh" ]]; then
    # shellcheck disable=SC1091  # optional file, may be absent during linting.
    source ".devcontainer/post_create.local.sh"
fi

echo "Manual steps left: run 'gh auth login', sign in to Claude Code, then sign in to context7 under /mcp."
