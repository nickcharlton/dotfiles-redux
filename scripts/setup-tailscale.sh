#!/bin/sh

set -eu

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if [ ! -f "/etc/apt/keyrings/tailscale.gpg" ]; then
	curl -fsSL https://pkgs.tailscale.com/stable/debian/trixie.noarmor.gpg \
		-o tailscale.gpg
	sudo mv tailscale.gpg /etc/apt/keyrings/tailscale.gpg
	sudo chmod 644 /etc/apt/keyrings/tailscale.gpg
fi

if [ ! -f "/etc/apt/sources.list.d/tailscale.sources" ]; then
	sudo tee /etc/apt/sources.list.d/tailscale.sources <<-EOF
		Types: deb
		URIs: https://pkgs.tailscale.com/stable/debian
		Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
		Components: main
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/tailscale.gpg
EOF

	sudo chmod 644 /etc/apt/sources.list.d/tailscale.sources

	sudo apt-get update
fi

if ! command -v tailscale > /dev/null; then
	sudo apt-get update
	sudo apt-get install -y tailscale
fi
