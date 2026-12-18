#!/bin/sh

# Setup Azure CLI from the Microsoft repo
#
# Azure is in the new product specific repos, using the newer GPG key.
# As of 2026-09-14, a distribution doesn't exist for trixie
# https://packages.microsoft.com/repos/azure-cli/dists/

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if ! command -v gpg > /dev/null; then
	echo "gnupg is required" >&2
	exit 1
fi

if [ ! -f "/etc/apt/keyrings/microsoft.gpg" ]; then
	curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | \
		sudo gpg --dearmor -o /etc/apt/keyrings/microsoft.gpg
	sudo chmod 644 /etc/apt/keyrings/microsoft.gpg
fi

if [ ! -f "/etc/apt/sources.list.d/microsoft-azurecli.sources" ]; then
	sudo tee /etc/apt/sources.list.d/microsoft-azurecli.sources <<-EOF
		Types: deb
		URIs: https://packages.microsoft.com/repos/azure-cli/
		Suites: bookworm
		Components: main
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/microsoft.gpg
EOF

	sudo chmod 644 /etc/apt/sources.list.d/microsoft-azurecli.sources
	sudo apt-get -q update
fi

if ! command -v az > /dev/null; then
	sudo apt-get -q update
	sudo apt-get install -qy azure-cli
fi
