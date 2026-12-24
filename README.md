![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/overmind-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/overmind-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/overmind-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/overmind-debian)

<h1>
   <p align="center">
     <a href="https://github.com/DarthSim/overmind"><img src="https://github.com/dariogriffo/overmind-debian/blob/main/overmind-logo.svg" alt="Overmind Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/overmind-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Overmind for Debian
   </p>
</h1>
<p align="center">
 Overmind runs the processes in your Procfile inside a tmux session, so you can watch them all in one terminal and attach to any one of them.
</p>

# Overmind for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [Overmind](https://github.com/DarthSim/overmind), hosted at
[deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- i386 - Debian only (Ubuntu has no i386 release)
- armhf (ARMv7, hard float) - All distributions

Upstream publishes no armel, ppc64el, s390x, riscv64 or loong64 Linux binaries,
so those architectures are not available.

The package installs `/usr/bin/overmind`. The binary is upstream's release
asset (gunzipped), checked against the SHA-256 digest upstream publishes next
to each asset. It is a static Go binary, so it runs on every supported suite.
Its one dependency is `tmux`, which Overmind drives to run your processes.
Upstream ships no man page or shell completions.

Neither Debian nor Ubuntu packages Overmind.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Overmind source code, see
[DarthSim/overmind](https://github.com/DarthSim/overmind).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-overmind-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-overmind-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/overmind-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y overmind
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/overmind-debian/releases) page.
2. Install the downloaded .deb package (this pulls in `tmux`).

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <overmind_version> <build_version> <architecture>
# Example: ./build.sh 2.5.1 1 arm64
```

### Build for all architectures
```sh
./build.sh <overmind_version> <build_version> all
# Example: ./build.sh 2.5.1 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, i386, armhf)

## Disclaimer

- This repo is not open for issues related to Overmind. This repo is only for _unofficial_ Debian packaging.
