#!/bin/sh

# Install Neovim v0.11.7
#
# Debian Trixie ships with 0.10.4, but releases past 0.12 aren't supported by
# the frozen `master` branch of `nvim-treesitter` which means we're stuck with
# fetching our own until we fix the treesitter configuration.
#

set -eu

system_architecture() {
	architecture=$(dpkg --print-architecture)

	case "$architecture" in
		amd64)
			echo "x86_64"
			;;
		arm64)
			echo "arm64"
			;;
		*)
			echo "Unknown architecture: $architecture"
			exit 1
			;;
	esac
}

nvim_version=0.11.7
nvim_archive="neovim-$nvim_version"
arch=$(system_architecture)
tmp_dir=$(mktemp -d)

echo "$tmp_dir"

cleanup() {
	rm -rf "$tmp_dir"
}

trap cleanup EXIT

if ! command -v /usr/bin/nvim > /dev/null; then
	original_dir=$(pwd)
	cd "$tmp_dir"

	curl -Lo $nvim_archive.tar.gz \
		https://github.com/neovim/neovim/archive/refs/tags/v$nvim_version.tar.gz

	tar -xzf $nvim_archive.tar.gz
	cd $nvim_archive

	sudo apt-get install -yq cmake curl build-essential git

	make CMAKE_BUILD_TYPE=RelWithDebInfo
	cd build
	cpack -G DEB
	sudo dpkg -i "nvim-linux-$arch.deb"
	cd "$original_dir"
fi
