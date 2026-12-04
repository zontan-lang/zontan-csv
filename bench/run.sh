#!/bin/sh
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
zontan=${ZONTAN:?set ZONTAN to the zontan binary}
repo=${ZONTAN_REPO:?set ZONTAN_REPO to the zontan repository}
where=${1:?mac or docker}
runs=${2:-5}
records=${3:-200000}
work=${WORK:-$HOME/.cache/zontan-native/pilot-lib/bench}
mkdir -p "$work"
cp "$here/bench/measure.py" "$work/"

if [ "$where" = mac ]; then
    target="--target macos"
    goenv=""
else
    target="--target linux-arm64"
    goenv="GOOS=linux GOARCH=arm64"
fi
$zontan build "$repo/bench/perf/csv/csv.zt" $target -o "$work/std_csv"
(cd "$here" && $zontan build bench_csv.zt $target -o "$work/lib_csv")
(cd "$here/bench" && env $goenv go build -o "$work/go_csv" csv.go)

if [ "$where" = mac ]; then
    python3 "$work/measure.py" "$runs" "$records" "$work" std_csv lib_csv go_csv
else
    . "$repo/tools/verify/lock.sh"
    acquire_locks docker
    trap release_locks EXIT
    docker run --rm -v "$work:/w" zt-perf python3 /w/measure.py "$runs" "$records" /w std_csv lib_csv go_csv
fi
