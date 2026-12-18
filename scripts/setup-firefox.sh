#!/bin/sh

# Setup Firefox via the Mozilla apt repo

set -eu

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

if dpkg --get-selections | grep -v deinstall | grep firefox-esr > /dev/null; then
	sudo apt-get remove -y firefox-esr
fi

if [ ! -f "/etc/apt/keyrings/packages.mozilla.org.asc" ]; then
	curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg \
		-o packages.mozilla.org.asc
	sudo mv packages.mozilla.org.asc /etc/apt/keyrings/packages.mozilla.org.asc
	sudo chmod 644 /etc/apt/keyrings/packages.mozilla.org.asc
fi

if [ ! -f "/etc/apt/sources.list.d/mozilla.sources" ]; then
	sudo tee /etc/apt/sources.list.d/mozilla.sources <<-EOF
		Types: deb
		URIs: https://packages.mozilla.org/apt
		Suites: mozilla
		Components: main
		Signed-By: /etc/apt/keyrings/packages.mozilla.org.asc
EOF

	sudo chmod 644 /etc/apt/sources.list.d/mozilla.sources
	sudo apt-get update
fi

if [ ! -f "/etc/apt/preferences.d/mozilla" ]; then
	sudo tee /etc/apt/preferences.d/mozilla > /dev/null <<-EOF
		Package: *
		Pin: origin packages.mozilla.org
		Pin-Priority: 1000
EOF

	sudo chmod 644 /etc/apt/preferences.d/mozilla
	sudo apt-get update
fi

if ! command -v firefox > /dev/null; then
	sudo apt-get update
	sudo apt-get install -y firefox
fi
