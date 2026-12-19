#!/usr/bin/env bash
set -euxo pipefail

# This is for anything that's common to Ubuntu and Debian; see debian|ubuntu-install.sh for Debian respectively Ubuntu specific stuff.

# But do *NOT* install most of my personal tools in GitHub Codespaces, because it's slow.
# If any of these are needed in particular projects, this should typically rather be part of a project's devcontainer.json anyway; see:
# https://docs.github.com/en/codespaces/setting-up-your-project-for-codespaces/adding-a-dev-container-configuration/introduction-to-dev-containers#how-to-use-the-devcontainerjson
# If I'm later ever hugely missing anything here in Codespaces, then add an "else" and only install select few specific must have tools.
if [[ -z "${CODESPACES:-}" ]]; then
    sudo apt-get --allow-releaseinfo-change update
    # sudo apt-get clean && sudo apt-get update && sudo apt-get dist-upgrade -y
    # sudo apt-get update --fix-missing && sudo apt-get clean && sudo apt-get clean && sudo apt-get install -f && sudo apt-get dist-upgrade -y && sudo apt autoremove -y
    ## dist-upgrade causes these problems on the Debian 10 (Buster)-based gcr.io/cloudshell-images/cloudshell:latest
    ## E: Failed to fetch https://packages.sury.org/php/pool/main/p/pcre2/libpcre2-32-0_10.36-2+0~20210212.6+debian10~1.gbp6138a4_amd64.deb  404  Not Found [IP: 104.21.18.148 443]
    ## E: Failed to fetch http://deb.debian.org/debian/pool/main/libw/libwebp/libwebpmux3_0.6.1-2_amd64.deb  404  Not Found [IP: 199.232.126.132 80]
    ## E: Failed to fetch http://deb.debian.org/debian/pool/main/h/http-parser/libhttp-parser2.8_2.8.1-1_amd64.deb  404  Not Found [IP: 199.232.126.132 80]

    # NB: Do *NOT* apt install tmux, because that upgrades the version that comes with gcr.io/cloudshell-images/cloudshell:latest
    # which breaks the gcr.io/cloudshell-images/custom-image-validation:latest test_ssh (__main__.CloudDevshellTests)

    sudo apt-get install -y \
        bash-completion file htop procps rpl unzip \
        trash-cli wipe \
        autojump fd-find \
        curl graphviz wget \
        autoconf automake autopoint gcc gettext groff make pkg-config texinfo libncurses-dev \
        python3-venv \
        lsd ripgrep needrestart debian-goodies libssl-dev

    # debian-goodies contains checkrestart, among other goodies; see https://packages.debian.org/en/bookworm/debian-goodies
    # libssl-dev is required because "cargo install mdcat" needs it

    # see install-nano.sh (which all-install.sh only invokes if there is no /usr/bin/nano)
    sudo apt-get remove -y nano
    sudo apt-get autoremove -y

else
    # Because it makes shared dotfiles slow; any project-specific tools should instead
    # be installed via the devcontainer.json of the respectice project, not here.
    echo "Skipping installation of other tools in GitHub Codespaces!"

    # We could install any additional minimally required tools for Codespaces here.
    # But ./debian-install.sh now already has everything we need in its $BASE_PACKAGES.
    # sudo apt-get install -y ...

    # Beware: cargo install seems to be (really!) slow when used from GitHub Codespace setup;
    # do not install it, and make any subsequent "cargo install" conditional (see below).
    # Rust based project repositories should probably use a pre-warmed dev container.
fi

lsb_release -a

# NOT golang, as it's too old on Debian Stable; better always grab a fixed version from golang.org in all-install.sh

# TODO https://github.com/wting/autojump#linux /usr/share/doc/autojump/README.Debian

# https://github.com/sharkdp/bat
# TODO automatically download latest version instead of hard-coding
if [ ! -f /usr/bin/bat ]; then
    wget https://github.com/sharkdp/bat/releases/download/v0.24.0/bat_0.24.0_amd64.deb
    sudo dpkg -i bat_0.24.0_amd64.deb
fi

# https://dandavison.github.io/delta/installation.html
if [ ! -f /usr/bin/delta ]; then
    # Due to https://github.com/dandavison/delta/issues/1250, we must use the musl variant; otherwise, on GitHub Codespaces:
    # git-delta depends on libc6 (>= 2.34); however: Version of libc6:amd64 on system is 2.31-0ubuntu9.9.
    wget https://github.com/dandavison/delta/releases/download/0.16.5/git-delta-musl_0.16.5_amd64.deb
    sudo dpkg -i git-delta-musl_0.16.5_amd64.deb
fi
# Alternative; but slower - and cargo is not available (see above) on GitHub Codespaces:
# if [ $(command -v cargo) ] && [ ! -f $HOME/.cargo/bin/delta ]; then
#    cargo install git-delta
# fi

# only DNF is here, other installations are in all-install.sh
"$(dirname "$0")"/all-install.sh
