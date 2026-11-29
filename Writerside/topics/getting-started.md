# Getting Started

ByteBabe is a Bash 5 CLI with a cyberpunk UI for day-to-day development,
infrastructure and repository tasks. Version: **1.8.0**.

## Prerequisites

- Linux, macOS or WSL2 (see [Windows support](windows-support.md))
- Bash 5
- `curl` or `wget`
- `git`
- `sudo` for system-level installs

## Install

```bash
# curl
curl -fsSL https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash

# or wget
wget -qO- https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash
```

For development, clone the repository and run the local installer:

```bash
git clone https://github.com/mrpunkdasilva/bytebabe-cli.git
cd bytebabe-cli
chmod +x install.sh bin/bytebabe
./install.sh
hash -r
bytebabe --version
```

See [Installation](installation.md) for the full installer behavior.

## Verify the install

```bash
bytebabe --version   # also: bytebabe -v
bytebabe help
bytebabe hello
```

The installer also creates the short alias `bb`:

```bash
bb prime sys
```

## Next steps

- Follow the [Quick Start](quick-start.md) for a five-minute tour.
- Browse the [Command Reference](command-reference.md) for every command.
- Check [Module Status](module-status.md) to see what is available.
