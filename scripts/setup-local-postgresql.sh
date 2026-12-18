#!/bin/sh

set -eu

if ! command -v curl > /dev/null; then
	echo "curl is required" >&2
	exit 1
fi

version=18

if [ ! -f "/etc/apt/keyrings/postgresql.asc" ]; then
	curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
		-o postgresql.asc
	sudo mv postgresql.asc /etc/apt/keyrings/postgresql.asc
	sudo chmod 644 /etc/apt/keyrings/postgresql.asc
fi

if [ ! -f "/etc/apt/sources.list.d/postgresql.sources" ]; then
	sudo tee /etc/apt/sources.list.d/postgresql.sources <<-EOF
		Types: deb
		URIs: https://apt.postgresql.org/pub/repos/apt
		Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")-pgdg
		Components: main
		Architectures: $(dpkg --print-architecture)
		Signed-By: /etc/apt/keyrings/postgresql.asc
EOF

	sudo chmod 644 /etc/apt/sources.list.d/postgresql.sources
	sudo apt-get -q update
fi

if ! command -v psql > /dev/null; then
	sudo apt-get -q update
	sudo apt-get install -qy postgresql-$version postgresql-client-$version
fi

existing_users=$(sudo -u postgres psql -c "SELECT rolname FROM pg_roles  \
	WHERE rolcanlogin AND rolname = 'nickcharlton';")

if ! echo "$existing_users" | grep "$(whoami)" > /dev/null; then
	sudo -u postgres psql -c "CREATE USER $(whoami) CREATEDB CREATEROLE;"
	sudo -u postgres psql -c "CREATE DATABASE $(whoami) OWNER $(whoami);"
fi
