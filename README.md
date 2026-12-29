# Setup Notes

## Scripts

### Setup (macOS/Linux)

Run this command to bootstrap the environment:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/min0625/setup/HEAD/setup.sh)"
```

The script:

- Installs Homebrew and upgrades **all** installed Homebrew packages.
- Clones this repository to `~/src/github.com/min0625/setup`, or pulls it if it already exists.
- Loads [zshrc.zsh](zshrc.zsh) from `~/.zshrc`.
- Includes [.gitconfig](.gitconfig) in the global Git config. **It sets my name and email as the commit author**, so change them if you are not me.
- Installs [mise](https://mise.jdx.dev/) and the development tools listed in [setup.sh](setup.sh).

> **Linux prerequisites:** `curl`, `git`, `zsh` and `libatomic` (needed by Node.js) are required. Homebrew is installed under `/home/linuxbrew/.linuxbrew`.
>
> Install them if missing:
> ```bash
> # Debian / Ubuntu
> sudo apt install -y curl git zsh libatomic1
> # RHEL / Fedora
> sudo dnf install -y curl git zsh libatomic
> ```
>
> Make zsh the default shell (takes effect at the next login):
> ```bash
> sudo usermod -s "$(command -v zsh)" "$USER"
> ```

### After setup

1. Open a new terminal.
2. [Create an SSH key](#ssh-key) and add it to GitHub. The Git config pushes to GitHub over SSH, even for HTTPS remotes.
3. If you use AWS, merge [aws_config.example.ini](aws_config.example.ini) into `~/.aws/config`.

## Manual commands

### SSH key

```sh
# Generate a new ed25519 SSH key
# See: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent
ssh-keygen -t ed25519

# Export the public key for GitHub, GitLab, etc.
cat ~/.ssh/id_ed25519.pub
```

> **Note:** ed25519 is recommended for modern use. Some platforms may still require RSA.
>
> ```bash
> # Generate an RSA SSH key
> ssh-keygen -t rsa -b 4096
>
> # Export the public key for GitHub, GitLab, etc.
> cat ~/.ssh/id_rsa.pub
> ```

### GPG key

```sh
# Generate a new GPG key
# See: https://docs.github.com/en/authentication/managing-commit-signature-verification/generating-a-new-gpg-key
gpg --full-generate-key

# List public GPG keys
gpg --list-keys --keyid-format=long

# Export the public key in ASCII-armored format
# Replace _YOUR_KEY_ID_ with your actual key ID
gpg --armor --export _YOUR_KEY_ID_
```

## GUI tools

### VSCode

- Install: https://code.visualstudio.com/
- Launch from the command line: https://code.visualstudio.com/docs/setup/mac#_launching-from-the-command-line

### Fork (Git GUI)

- Install: https://git-fork.com/

### Postman

- Install: https://www.postman.com/downloads/

## Development

Run `make check` after making changes. See [AGENTS.md](AGENTS.md) for the required tools and conventions.
