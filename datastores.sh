#!/usr/bin/env bash
# Install data stores with Homebrew. Start one with e.g. `brew services start redis`.

set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"

ensure_homebrew
run brew update

run brew install mysql
run brew install postgresql@17
run brew install redis

# MongoDB lives in its own tap since its license change.
run brew tap mongodb/brew
run brew install mongodb-community

# Elasticsearch was removed from Homebrew core; it's easiest to run it in Docker:
#   docker run -p 9200:9200 -e discovery.type=single-node docker.elastic.co/elasticsearch/elasticsearch:<version>

run brew install --cask mysqlworkbench

run brew cleanup
