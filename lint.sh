#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

QL="$(command -v qmllint || echo /usr/lib/qt6/bin/qmllint)"
bad=0
for f in "$(dirname "$0")"/*.qml; do
    out=$("$QL" "$f" 2>&1 | grep -iE "\[syntax\]")
    if [ -n "$out" ]; then echo "$out"; bad=1; fi
done
[ "$bad" = 0 ] && echo "Syntaxe : tous les fichiers sont valides."
exit $bad
