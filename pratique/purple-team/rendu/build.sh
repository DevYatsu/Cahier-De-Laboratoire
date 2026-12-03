#!/bin/sh
# Usage : ./build.sh "Yanis Amani"  -> rendu-purple-team.pdf
set -eu
cd "$(dirname "$0")"
typst compile --input auteur="${1:-Yanis Amani}" rendu-purple-team.typ rendu-purple-team.pdf
