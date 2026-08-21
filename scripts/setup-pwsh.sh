#!/bin/sh

# Setup Powershell from the Microsoft APT repo
#
# PowerShell is in the "prod" repo, which uses the older GPG key for signing.

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if ! command -v gpg > /dev/null; then
	echo "gnupg is required" >&2
	exit 1
fi

if [ ! -f "/etc/apt/keyrings/microsoft-2025.gpg" ]; then
	curl -fsSL https://packages.microsoft.com/keys/microsoft-2025.asc | \
		sudo gpg --dearmor -o /etc/apt/keyrings/microsoft-2025.gpg
	sudo chmod 644 /etc/apt/keyrings/microsoft-2025.gpg
fi

if [ ! -f "/etc/apt/sources.list.d/microsoft-prod.sources" ]; then
	sudo tee /etc/apt/sources.list.d/microsoft-prod.sources <<-EOF
		Types: deb
		URIs: https://packages.microsoft.com/debian/13/prod
		Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
		Components: main
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/microsoft-2025.gpg
EOF

	sudo chmod 644 /etc/apt/sources.list.d/microsoft-prod.sources
	sudo apt-get -q update
fi

if ! command -v pwsh > /dev/null; then
	sudo apt-get -q update
	sudo apt-get install -qy powershell
fi
