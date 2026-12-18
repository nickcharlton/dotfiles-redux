#!/bin/sh

# Setup the Hashicorp repos for tools like Packer and Terraform

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if ! command -v gpg > /dev/null; then
	echo "gnupg is required" >&2
	exit 1
fi

if [ ! -f "/etc/apt/keyrings/hashicorp.gpg" ]; then
	curl -fsSL https://apt.releases.hashicorp.com/gpg | \
		sudo gpg --dearmor -o /etc/apt/keyrings/hashicorp.gpg
	sudo chmod 644 /etc/apt/keyrings/hashicorp.gpg
fi

if [ ! -f "/etc/apt/sources.list.d/hasicorp.sources" ]; then
	sudo tee /etc/apt/sources.list.d/hashicorp.sources <<-EOF
		Types: deb
		URIs: https://apt.releases.hashicorp.com
		Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
		Components: main
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/hashicorp.gpg
EOF

	sudo chmod 644 /etc/apt/sources.list.d/hashicorp.sources
	sudo apt-get -q update
fi

if ! command -v packer > /dev/null; then
	sudo apt-get -q update
	sudo apt-get install -qy packer
fi

if ! command -v terraform > /dev/null; then
	sudo apt-get -q update
	sudo apt-get install -qy terraform
fi
