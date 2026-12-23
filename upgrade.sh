#!/usr/bin/env bash
exec "$(cd "$(dirname "$0")" && pwd)/installer/upgrade.sh" "$@"
