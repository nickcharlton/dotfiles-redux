#!/bin/sh

set -eu

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if ! command -v docker > /dev/null; then
	if [ ! -f "/etc/apt/keyrings/docker.asc" ]; then
		curl -fsSL https://download.docker.com/linux/debian/gpg -o docker.asc
		sudo mv docker.asc /etc/apt/keyrings/docker.asc
		sudo chmod 644 /etc/apt/keyrings/docker.asc
	fi

	if [ ! -f "/etc/apt/sources.list.d/docker.sources" ]; then
	sudo tee /etc/apt/sources.list.d/docker.sources <<-EOF
		Types: deb
		URIs: https://download.docker.com/linux/debian
		Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
		Components: stable
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/docker.asc
EOF

		sudo chmod 644 /etc/apt/sources.list.d/docker.sources
	fi

	sudo apt-get update
	sudo apt-get install -y docker-ce docker-ce-cli containerd.io \
		docker-buildx-plugin docker-compose-plugin

	sudo usermod -aG docker "$USER"
	newgrp docker
fi
