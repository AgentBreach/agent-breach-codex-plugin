#!/usr/bin/env bash
# Builds the ZIP uploaded to the OpenAI plugin portal from cloud/agent-breach (plugin root = ZIP root).
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(python3 -c "import json;print(json.load(open('cloud/agent-breach/plugin.json'))['version'])")"
out="$PWD/dist/agent-breach-${version}.zip"
mkdir -p dist && rm -f "$out"
(cd cloud/agent-breach && zip -q -r -X "$out" . -x '.DS_Store' -x '*/.DS_Store')
echo "$out"
