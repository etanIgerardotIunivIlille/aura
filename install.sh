#!/usr/bin/env bash
# SPDX-FileCopyrightText: © 2026 Etan Gerardot
# SPDX-License-Identifier: GPL-3.0-or-later

set -euo pipefail

BLUE=$'\e[38;5;75m'; PURPLE=$'\e[38;5;141m'; GREEN=$'\e[38;5;79m'
DIM=$'\e[2m'; BOLD=$'\e[1m'; OFF=$'\e[0m'

say()  { printf "%s▸%s %s\n" "$BLUE" "$OFF" "$1"; }
ok()   { printf "%s✓%s %s\n" "$GREEN" "$OFF" "$1"; }
warn() { printf "%s!%s %s\n" "$PURPLE" "$OFF" "$1"; }

# ask "question" "o"|"n"  -> 0 si oui, 1 si non.
# Hors terminal (pipe, CI, session automatisée), on ne devine pas :
# on applique la valeur par défaut et on le dit.
ask() {
    local q="$1" def="${2:-n}" ans=""
    if [ ! -t 0 ]; then
        warn "Entrée non interactive : réponse par défaut « $def » pour « $q »"
        [ "$def" = "o" ]
        return
    fi
    if [ "$def" = "o" ]; then
        read -rp "  $q [O/n] " ans || ans=""
        ans=${ans:-o}
    else
        read -rp "  $q [o/N] " ans || ans=""
        ans=${ans:-n}
    fi
    case "$ans" in
        o|O|y|Y|oui|OUI|yes|YES) return 0 ;;
        *) return 1 ;;
    esac
}

printf "\n%s%s  AURA SHELL%s %s— installation%s\n\n" "$BOLD" "$PURPLE" "$OFF" "$DIM" "$OFF"

if command -v pacman >/dev/null 2>&1; then
    DISTRO=arch
elif command -v dnf >/dev/null 2>&1; then
    DISTRO=fedora
else
    warn "Distribution non reconnue. Installe à la main :"
    warn "  hyprland quickshell pipewire wireplumber brightnessctl"
    warn "  networkmanager wl-clipboard mako hyprlock"
    exit 1
fi
ok "Distribution détectée : $DISTRO"

FREE=$(df -BG --output=avail / | tail -1 | tr -dc '0-9')
if [ "${FREE:-99}" -lt 8 ]; then
    warn "Seulement ${FREE} Go libres sur /. Libère de la place avant de continuer."
    ask "Continuer quand même ?" n || exit 1
else
    ok "Espace disque : ${FREE} Go libres"
fi

CORES=$(nproc)
LIGHT=0
if [ "$CORES" -le 4 ]; then LIGHT=1; fi
if lspci 2>/dev/null | grep -qiE "radeon (vega )?(graphics|2|3)|UHD Graphics 6|HD Graphics 5"; then LIGHT=1; fi
if [ "$LIGHT" = 1 ]; then
    warn "Machine modeste détectée ($CORES cœurs) : profil léger appliqué"
fi

PKGS_COMMON=(
    hyprland pipewire wireplumber brightnessctl networkmanager wl-clipboard
    mako grim slurp libnotify playerctl hyprsunset hyprpicker hypridle
    pavucontrol bluez bluez-utils blueman cliphist curl wf-recorder
    power-profiles-daemon swww pacman-contrib
)

if [ "$DISTRO" = arch ]; then
    say "Installation des paquets (sudo requis)…"
    sudo pacman -S --needed --noconfirm "${PKGS_COMMON[@]}" hyprlock xdg-desktop-portal-hyprland \
        qt6-base qt6-declarative qt6-wayland ttf-jetbrains-mono-nerd inter-font foot

    if ! command -v quickshell >/dev/null 2>&1 && ! sudo pacman -S --needed --noconfirm quickshell 2>/dev/null; then
        say "Quickshell n'est pas dans les dépôts officiels de cette distribution."
        echo

        if grep -q "chaotic-aur" /etc/pacman.conf 2>/dev/null; then
            ok "Chaotic-AUR déjà configuré sur cette machine"
        else
            warn "Deux façons de l'obtenir :"
            echo "    1. Ajouter Chaotic-AUR, un dépôt binaire tiers. Cela importe"
            echo "       une clé de signature et ajoute une source de paquets"
            echo "       compilés par des tiers à ton système, pour toujours."
            echo "    2. Compiler depuis l'AUR. Rien n'est ajouté à ton système,"
            if [ "$LIGHT" = 1 ]; then
            echo "       mais sur $CORES cœurs cela peut dépasser une heure."
            else
            echo "       mais cela prend du temps et de l'espace disque."
            fi
            echo

            if ask "Ajouter le dépôt tiers Chaotic-AUR ?" n; then
                CHAOTIC_OK=1
                sudo pacman-key --recv-key 3056513887B78AEB \
                    --keyserver keyserver.ubuntu.com || CHAOTIC_OK=0
                [ "$CHAOTIC_OK" = 1 ] && { sudo pacman-key --lsign-key 3056513887B78AEB \
                    || CHAOTIC_OK=0; }
                [ "$CHAOTIC_OK" = 1 ] && { sudo pacman -U --noconfirm \
                    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
                    'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst' \
                    || CHAOTIC_OK=0; }
                # Le fichier pacman.conf n'est modifié qu'en dernier, une fois
                # la clé et le miroir en place : pas de source de paquets
                # déclarée vers un dépôt qu'on ne saurait pas vérifier.
                if [ "$CHAOTIC_OK" = 1 ] && ! grep -q "chaotic-aur" /etc/pacman.conf; then
                    printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' \
                        | sudo tee -a /etc/pacman.conf >/dev/null || CHAOTIC_OK=0
                fi
                if [ "$CHAOTIC_OK" = 1 ] && sudo pacman -Sy; then
                    ok "Chaotic-AUR actif"
                else
                    warn "Chaotic-AUR n'a pas pu être configuré entièrement."
                    warn "Vérifie /etc/pacman.conf avant de relancer. On continue sans."
                fi
            else
                ok "Chaotic-AUR non ajouté : ton système reste inchangé"
            fi
        fi

        if ! sudo pacman -S --needed --noconfirm quickshell 2>/dev/null; then
            echo
            say "Quickshell doit donc être compilé depuis l'AUR."
            if [ "$LIGHT" = 1 ]; then
                warn "Sur $CORES cœurs, compte plus d'une heure."
            fi
            if ! ask "Lancer la compilation maintenant ?" o; then
                echo
                warn "Installation interrompue : Quickshell est indispensable."
                warn "Rien n'a été modifié dans ta configuration Hyprland."
                echo
                say "Pour l'installer toi-même, au choix :"
                echo "    paru -S quickshell"
                echo "    yay -S quickshell"
                echo "    https://quickshell.org/docs/guide/install"
                echo
                say "Puis relance ./install.sh"
                exit 1
            fi
            if command -v paru >/dev/null 2>&1;  then AUR=paru
            elif command -v yay >/dev/null 2>&1; then AUR=yay
            else
                say "Aucun assistant AUR trouvé : installation de paru."
                sudo pacman -S --needed --noconfirm base-devel git
                tmp=$(mktemp -d); git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru"
                (cd "$tmp/paru" && makepkg -si --noconfirm)
                AUR=paru
            fi
            if ! $AUR -S --needed quickshell; then
                echo
                warn "La compilation de Quickshell a échoué."
                warn "Rien n'a été modifié dans ta configuration Hyprland."
                say "Voir https://quickshell.org/docs/guide/install"
                exit 1
            fi
        fi
    fi
    ok "Quickshell installé"
else
    say "Installation des paquets (sudo requis)…"
    sudo dnf install -y "${PKGS_COMMON[@]}" qt6-qtbase qt6-qtdeclarative qt6-qtwayland \
        jetbrains-mono-fonts rsms-inter-fonts foot
    warn "Quickshell n'est pas packagé pour Fedora : compilation depuis les sources."
    warn "Voir https://quickshell.org/docs/guide/install"
fi
ok "Paquets en place"

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.config/quickshell/aura-shell"

say "Installation du shell dans $DEST"
mkdir -p "$DEST"
USERCFG="$HOME/.config/aura"
mkdir -p "$USERCFG"
OLDJSON="$DEST/settings.json"
if [ -f "$OLDJSON" ] && [ ! -f "$USERCFG/settings.json" ]; then
    cp "$OLDJSON" "$USERCFG/settings.json"
    ok "Réglages repris depuis l'ancien emplacement"
fi
if [ -f "$USERCFG/settings.json" ]; then
    cp "$USERCFG/settings.json" "$USERCFG/settings.json.bak-$(date +%Y%m%d-%H%M%S)"
    backups=( "$USERCFG"/settings.json.bak-* )
    if [ "${#backups[@]}" -gt 5 ]; then
        for old in "${backups[@]:0:$(( ${#backups[@]} - 5 ))}"; do
            [ -f "$old" ] && rm -f "$old"
        done
    fi
    ok "Réglages conservés ($USERCFG/settings.json)"
fi

QLINT="$(command -v qmllint || true)"
[ -z "$QLINT" ] && [ -x /usr/lib/qt6/bin/qmllint ] && QLINT=/usr/lib/qt6/bin/qmllint
if [ -n "$QLINT" ]; then
    SYNTAX_BAD=""
    for f in "$SRC"/*.qml; do
        if "$QLINT" "$f" 2>&1 | grep -qiE "\[syntax\]"; then
            SYNTAX_BAD="$SYNTAX_BAD $(basename "$f")"
        fi
    done
    if [ -n "$SYNTAX_BAD" ]; then
        warn "Erreur de syntaxe dans :$SYNTAX_BAD"
        warn "Installation interrompue — ton interface actuelle est intacte."
        exit 1
    fi
    ok "Syntaxe vérifiée"
else
    warn "qmllint absent : syntaxe non vérifiée (paquet qt6-declarative)"
fi

STAGE="$DEST.nouveau"
rm -rf "$STAGE"
mkdir -p "$STAGE"

abandon() {
    rm -rf "$STAGE"
    echo
    warn "Installation interrompue."
    if [ -d "$DEST" ]; then
        warn "Ton interface actuelle est intacte : rien n'a été remplacé."
    else
        warn "Aucune interface n'était installée, aucune ne l'est."
    fi
    exit 130
}
trap abandon INT TERM

cp "$SRC"/*.qml "$SRC"/qmldir "$STAGE"/
cp "$SRC"/lint.sh "$SRC"/start.sh "$SRC"/screenshot.sh "$STAGE"/
chmod +x "$STAGE"/lint.sh "$STAGE"/start.sh "$STAGE"/screenshot.sh
cp "$SRC"/grain.png "$STAGE"/ 2>/dev/null || true
cp "$SRC"/LICENSE "$SRC"/THIRD-PARTY-LICENSES.md "$SRC"/README.md "$STAGE"/ 2>/dev/null || true
IDLE_CONF="$HOME/.config/hypr/hypridle.conf"
if [ ! -f "$IDLE_CONF" ]; then
    mkdir -p "$HOME/.config/hypr"
    cat > "$IDLE_CONF" <<'IDLE'
# Veille et verrouillage automatiques — Aura
general {
    lock_cmd = pidof hyprlock || hyprlock
    before_sleep_cmd = loginctl lock-session
}

# 5 min : l'écran baisse, pour prévenir
listener {
    timeout = 300
    on-timeout = brightnessctl -s set 10%
    on-resume = brightnessctl -r
}

# 10 min : verrouillage
listener {
    timeout = 600
    on-timeout = loginctl lock-session
}

# 15 min : extinction de l'écran
listener {
    timeout = 900
    on-timeout = hyprctl dispatch "hl.dsp.dpms({ state = \"off\" })"
    on-resume = hyprctl dispatch "hl.dsp.dpms({ state = \"on\" })"
}
IDLE
    ok "Veille automatique configurée (5 / 10 / 15 min)"
fi

MAKO_DIR="$HOME/.config/mako"
if [ ! -f "$MAKO_DIR/config" ]; then
    mkdir -p "$MAKO_DIR"
    cat > "$MAKO_DIR/config" <<'MAKO'
font=Inter 10
background-color=#12141aee
text-color=#e8ecf4
border-color=#5e9eff
border-size=1
border-radius=14
padding=12
margin=10
default-timeout=5000
anchor=top-right
width=330
layer=overlay

[urgency=critical]
border-color=#e5534b
default-timeout=0
MAKO
fi

systemctl --user disable --now mako.service 2>/dev/null || true
ok "Notifications gérées par Aura"

if [ -f "$SRC/hypr/hyprlock.conf" ]; then
    LOCK="$HOME/.config/hypr/hyprlock.conf"
    mkdir -p "$(dirname "$LOCK")"
    if [ ! -f "$LOCK" ]; then
        cp -f "$SRC/hypr/hyprlock.conf" "$LOCK"
        ok "Écran de verrouillage installé"
    elif cmp -s "$SRC/hypr/hyprlock.conf" "$LOCK"; then
        :
    else
        cp -f "$SRC/hypr/hyprlock.conf" "$LOCK.aura-nouveau"
        warn "hyprlock.conf modifié : nouvelle version dans hyprlock.conf.aura-nouveau"
    fi
fi

HYPRLUA="$HOME/.config/hypr/hyprland.lua"
if [ -f "$HYPRLUA" ] && grep -q "pgrep -f 'quickshell" "$HYPRLUA"; then
    cp "$HYPRLUA" "$HYPRLUA.bak-$(date +%s)"
    sed -i '/-- Aura Shell : lance la barre/,+3d' "$HYPRLUA"
    sed -i "/os.execute.*quickshell/d" "$HYPRLUA"
    ok "Ancien démarrage automatique retiré de hyprland.lua"
fi

if command -v cliphist >/dev/null 2>&1; then
    pgrep -f "wl-paste --watch cliphist" >/dev/null 2>&1 || {
        (wl-paste --type text --watch cliphist store >/dev/null 2>&1 &)
        ok "Historique du presse-papier activé"
    }
fi

if command -v systemctl >/dev/null 2>&1; then
    systemctl is-enabled bluetooth.service >/dev/null 2>&1 \
        || sudo systemctl enable --now bluetooth.service 2>/dev/null \
        && ok "Service Bluetooth actif"

    if command -v powerprofilesctl >/dev/null 2>&1; then
        systemctl is-enabled power-profiles-daemon.service >/dev/null 2>&1 \
            || sudo systemctl enable --now power-profiles-daemon.service 2>/dev/null \
            && ok "Profils d'alimentation actifs"
    fi
fi

mkdir -p "$HOME/Images/Captures" "$HOME/Vidéos" 2>/dev/null

if [ ! -f "$STAGE/shell.qml" ] || [ ! -f "$STAGE/qmldir" ]; then
    rm -rf "$STAGE"
    warn "La copie est incomplète. Rien n'a été remplacé."
    exit 1
fi

rm -rf "$DEST.ancien"
[ -d "$DEST" ] && mv "$DEST" "$DEST.ancien"
mv "$STAGE" "$DEST"
rm -rf "$DEST.ancien"
trap - INT TERM
ok "Shell installé d'un bloc"

UNIT_DIR="$HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"
cat > "$UNIT_DIR/aura-shell.service" <<UNIT
[Unit]
Description=Aura Shell
PartOf=graphical-session.target
After=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.config/quickshell/aura-shell/start.sh
Restart=no

[Install]
WantedBy=graphical-session.target
UNIT

if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload 2>/dev/null || true
    if systemctl --user enable aura-shell.service 2>/dev/null; then
        ok "Service utilisateur activé (filet de sécurité)"
    else
        warn "Service systemd non activé : aura.lua reste la voie principale"
    fi
fi
ok "Fichiers QML copiés"

mkdir -p "$HOME/.config/hypr"
HYPRLUA="$HOME/.config/hypr/hyprland.lua"
HYPRCONF="$HOME/.config/hypr/hyprland.conf"

if [ -f "$HYPRLUA" ] || [ ! -f "$HYPRCONF" ]; then
    if [ -f "$HOME/.config/hypr/aura.lua" ] \
       && ! cmp -s "$SRC/hypr/aura.lua" "$HOME/.config/hypr/aura.lua"; then
        cp "$HOME/.config/hypr/aura.lua" \
           "$HOME/.config/hypr/aura.lua.bak-$(date +%Y%m%d-%H%M%S)"
    fi
    cp "$SRC/hypr/aura.lua" "$HOME/.config/hypr/aura.lua"
    ok "aura.lua copié dans ~/.config/hypr/"

    if [ ! -f "$HOME/.config/hypr/aura-perso.lua" ]; then
        cp "$SRC/hypr/aura-perso.lua" "$HOME/.config/hypr/aura-perso.lua"
        ok "aura-perso.lua créé — tes raccourcis à toi, jamais écrasés"
    else
        ok "aura-perso.lua laissé intact"
    fi

    if [ ! -f "$HYPRLUA" ]; then
        cat > "$HYPRLUA" <<'BASE'
-- Configuration Hyprland — créée par Aura
hl.config({
    general = { gaps_in = 4, gaps_out = 8, border_size = 2 },
    input   = { kb_layout = "fr", follow_mouse = 1 },
})
BASE
        warn "hyprland.lua était absent : une configuration minimale a été créée"
    fi

    BK="$HYPRLUA.bak-$(date +%s)"
    cp "$HYPRLUA" "$BK"

    if grep -v '^-- Aura Shell$' "$BK" | grep -v '^require("aura")$' > "$HYPRLUA.part" \
       && { printf -- '-- Aura Shell\nrequire("aura")\n\n'; cat "$HYPRLUA.part"; } > "$HYPRLUA.new" \
       && [ -s "$HYPRLUA.new" ]; then
        mv -f "$HYPRLUA.new" "$HYPRLUA"
        chmod 644 "$HYPRLUA"
        rm -f "$HYPRLUA.part"
        ok "require(\"aura\") placé en tête de hyprland.lua (sauvegarde : $(basename "$BK"))"
    else
        rm -f "$HYPRLUA.new" "$HYPRLUA.part"
        cp "$BK" "$HYPRLUA"
        warn "Modification annulée, hyprland.lua laissé intact"
    fi

else
    cp "$SRC/hypr/aura.conf" "$HOME/.config/hypr/aura.conf"
    ok "aura.conf copié dans ~/.config/hypr/"
    if [ -f "$HYPRCONF" ]; then
        if ! grep -q "aura.conf" "$HYPRCONF"; then
            cp "$HYPRCONF" "$HYPRCONF.bak-$(date +%s)"
            printf '\n# Aura Shell\nsource = ~/.config/hypr/aura.conf\n' >> "$HYPRCONF"
            ok "Ligne source ajoutée (sauvegarde faite)"
        else
            ok "hyprland.conf inclut déjà aura.conf"
        fi
    else
        printf 'monitor=,preferred,auto,1\n\n# Aura Shell\nsource = ~/.config/hypr/aura.conf\n' > "$HYPRCONF"
        ok "hyprland.conf créé"
    fi
fi

if [ "$LIGHT" = 1 ]; then
    if [ -f "$HOME/.config/hypr/aura.lua" ]; then
        ok "Profil léger déjà actif dans aura.lua (flou 2 passes, taille 6)"
    elif [ -f "$HOME/.config/hypr/aura.conf" ]; then
        CONF="$HOME/.config/hypr/aura.conf"
        sed -i 's/^        size = 10/        size = 6/'   "$CONF"
        sed -i 's/^        passes = 4/        passes = 2/' "$CONF"
        sed -i 's/^        noise = 0.025/        noise = 0.015/' "$CONF"
        ok "Flou réduit à 2 passes, taille 6 — adapté à ton GPU intégré"
    fi
fi

for c in /sys/class/drm/card*/device/gpu_busy_percent; do
    [ -e "$c" ] || continue
    CARD=$(echo "$c" | sed -E 's|.*/(card[0-9]+)/.*|\1|')
    if [ "$CARD" != "card1" ]; then
        sed -i "s|/sys/class/drm/card1/|/sys/class/drm/$CARD/|g" "$DEST/FpsOverlay.qml"
        ok "Overlay FPS pointé sur $CARD (ta carte AMD)"
    else
        ok "Overlay FPS : card1 détectée"
    fi
    break
done

printf "\n%s%s  Vérification du démarrage automatique%s\n\n" "$BOLD" "$BLUE" "$OFF"

BOOT_OK=0

if [ -f "$HYPRLUA" ] && grep -q '^require("aura")' "$HYPRLUA"; then
    ok "hyprland.lua appelle aura.lua — voie principale"
    BOOT_OK=1
elif [ -f "$HOME/.config/hypr/hyprland.conf" ] \
     && grep -q "aura.conf" "$HOME/.config/hypr/hyprland.conf"; then
    ok "hyprland.conf inclut aura.conf — voie principale"
    BOOT_OK=1
else
    warn "Aucune voie principale : ni require(\"aura\"), ni source aura.conf"
fi

if command -v systemctl >/dev/null 2>&1 \
   && systemctl --user is-enabled aura-shell.service >/dev/null 2>&1; then
    ok "Service systemd activé — filet de sécurité"
    BOOT_OK=1
else
    warn "Service systemd non activé"
fi

if [ -f "$DEST/shell.qml" ] && [ -f "$DEST/qmldir" ] && [ -x "$DEST/start.sh" ]; then
    ok "Shell en place dans $DEST"
else
    warn "Fichiers manquants dans $DEST"
    BOOT_OK=0
fi

if [ -f "$USERCFG/settings.json" ]; then
    ok "Réglages conservés dans $USERCFG"
fi

echo
if [ "$BOOT_OK" = 1 ]; then
    printf "%s%s  Terminé. Aura reviendra à chaque démarrage.%s\n\n" "$BOLD" "$GREEN" "$OFF"
else
    printf "%s%s  Terminé, mais le démarrage automatique n'est pas garanti.%s\n\n" \
        "$BOLD" "$PURPLE" "$OFF"
    printf "  %sAjoute cette ligne en tête de ~/.config/hypr/hyprland.lua :%s\n" "$DIM" "$OFF"
    printf "    require(\"aura\")\n\n"
fi

printf "  %sPour lancer maintenant, sans redémarrer :%s\n" "$DIM" "$OFF"
printf "    ~/.config/quickshell/aura-shell/start.sh --restart\n\n"
printf "  %sDéveloppement (erreurs affichées dans le terminal) :%s\n" "$DIM" "$OFF"
printf "    qs -p ~/.config/quickshell/aura-shell\n\n"
printf "  %sRaccourcis :%s  Super+Espace lanceur · Super+I paramètres · Super+K aide\n\n" "$DIM" "$OFF"
