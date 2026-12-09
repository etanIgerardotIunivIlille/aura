#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

find_qmllint() {
    if command -v qmllint >/dev/null 2>&1; then
        command -v qmllint
        return 0
    fi
    local c
    for c in \
        /usr/lib/qt6/bin/qmllint \
        /usr/lib64/qt6/bin/qmllint \
        /usr/lib/qt/bin/qmllint \
        /usr/lib/x86_64-linux-gnu/qt6/bin/qmllint \
        /opt/qt6/bin/qmllint \
        "$HOME/.local/bin/qmllint"
    do
        [ -x "$c" ] && { printf '%s\n' "$c"; return 0; }
    done
    for c in /usr/lib*/qt6/libexec/qmllint /usr/lib*/qt6/bin/qmllint; do
        [ -x "$c" ] && { printf '%s\n' "$c"; return 0; }
    done
    return 1
}

QL="$(find_qmllint)" || {
    echo "ERREUR : qmllint est introuvable." >&2
    echo "La syntaxe n'a donc PAS été vérifiée." >&2
    echo >&2
    echo "Installe-le :" >&2
    echo "  Arch    : sudo pacman -S qt6-declarative" >&2
    echo "  Fedora  : sudo dnf install qt6-qtdeclarative-devel" >&2
    echo "  Debian  : sudo apt install qml6-module-qtqml qt6-declarative-dev-tools" >&2
    echo "  Python  : pip install PySide6-Essentials" >&2
    exit 2
}

shopt -s nullglob
files=( "$DIR"/*.qml )
shopt -u nullglob

if [ "${#files[@]}" -eq 0 ]; then
    echo "ERREUR : aucun fichier .qml trouvé dans $DIR" >&2
    exit 2
fi

bad=0
failed=()
for f in "${files[@]}"; do
    out="$("$QL" "$f" 2>&1 | grep -iE '\[syntax\]')"
    if [ -n "$out" ]; then
        printf '%s\n' "$out"
        failed+=( "$(basename "$f")" )
        bad=1
    fi
done

echo
if [ "$bad" -eq 0 ]; then
    echo "Syntaxe : ${#files[@]} fichiers QML valides."
else
    echo "Syntaxe : ${#failed[@]} fichier(s) en erreur sur ${#files[@]} :" >&2
    printf '  %s\n' "${failed[@]}" >&2
fi
exit "$bad"
