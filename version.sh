#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
NEW="${1:-}"

if [ -z "$NEW" ]; then
    echo "Usage : ./version.sh 8.2"
    echo
    echo "Met à jour le numéro de version dans Legal.qml, ControlCenter.qml"
    echo "et le badge du README, puis rappelle ce qui reste à faire."
    exit 1
fi

if ! printf '%s' "$NEW" | grep -qE '^[0-9]+\.[0-9]+$'; then
    echo "ERREUR : version attendue au format 8.2" >&2
    exit 1
fi

OLD="$(grep -oE 'version: "[0-9]+\.[0-9]+"' "$DIR/Legal.qml" | grep -oE '[0-9]+\.[0-9]+')"

if [ "$OLD" = "$NEW" ]; then
    echo "La version est déjà $NEW."
    exit 0
fi

sed -i "s|readonly property string version: \"$OLD\"|readonly property string version: \"$NEW\"|" \
    "$DIR/Legal.qml"
sed -i "s|text: \"Aura $OLD\"|text: \"Aura $NEW\"|" "$DIR/ControlCenter.qml"
sed -i "s|badge/version-$OLD-|badge/version-$NEW-|" "$DIR/README.md"

mapfile -t RESTE < <(grep -rlF "$OLD" "$DIR"/*.qml "$DIR"/README.md 2>/dev/null || true)

echo "Version : $OLD -> $NEW"
echo "  Legal.qml"
echo "  ControlCenter.qml"
echo "  README.md (badge)"
echo

if [ "${#RESTE[@]}" -gt 0 ]; then
    echo "Mentions restantes de $OLD, à vérifier :"
    printf '  %s\n' "${RESTE[@]##*/}"
    echo
fi

if ! grep -q "^## $NEW " "$DIR/CHANGELOG.md"; then
    echo "Il reste à :"
    echo "  1. ajouter une entrée « ## $NEW — $(date +%Y-%m-%d) » dans CHANGELOG.md"
    echo "  2. ./lint.sh"
    echo "  3. git commit puis git tag v$NEW"
fi
