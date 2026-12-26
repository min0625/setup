#!/bin/bash

set -euo pipefail

# Shims for non-interactive programs such as editors, full activation for interactive shells.
# shellcheck disable=SC2016  # must expand when the shell starts, not now.
echo 'eval "$(mise activate bash --shims)"' >>~/.profile
# shellcheck disable=SC2016  # must expand when the shell starts, not now.
echo 'eval "$(mise activate bash)"' >>~/.bashrc

mise trust .
mise install
# Do not block commits on branches without a hook config.
mise exec -- prek install --allow-missing-config

# Sign commits with the first key in the forwarded SSH agent. The key:: prefix avoids needing a key file.
# See: https://code.visualstudio.com/remote/advancedcontainers/sharing-git-credentials
if ssh-add -l >/dev/null 2>&1; then
    pubkey="$(ssh-add -L | head -1)"
    git config --global user.signingkey "key::${pubkey}"
    git config --global gpg.format "ssh"
    git config --global commit.gpgsign true

    echo "Configured Git signing key from SSH agent."
else
    echo "Warning: No SSH agent or keys available. Git commit signing is not configured." >&2
fi

if [[ -f ".devcontainer/post_create.local.sh" ]]; then
    # shellcheck disable=SC1091  # optional file, may be absent during linting.
    source ".devcontainer/post_create.local.sh"
fi
