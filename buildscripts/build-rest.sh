#!/bin/bash -e
# Build one dependency: ./build-rest.sh <name> [build|clean]
cd "$(dirname "$0")"
. ./env.sh
name=$1
action=${2:-build}
cd "deps/$name"
../../scripts/$name.sh "$action"
