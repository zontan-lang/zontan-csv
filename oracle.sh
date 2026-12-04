#!/bin/sh
set -eu

here=$(cd "$(dirname "$0")" && pwd)
zontan=${ZONTAN:?set ZONTAN to the zontan binary}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

(cd "$here/oracle" && go run oracle.go > "$work/go.txt")
(cd "$here" && $zontan run oracle_check.zt "$work/go.txt" "$work/written.txt")
(cd "$here/oracle" && go run oracle.go verify "$work/written.txt")
