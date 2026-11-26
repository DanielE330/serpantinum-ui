#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
packages=true
services=true
sddm=false
configure_fn=true
destination=$HOME

while (($#)); do
    case "$1" in
        --no-packages) packages=false ;;
        --no-services) services=false ;;
        --with-sddm) sddm=true ;;
        --skip-fn) configure_fn=false ;;
        --target)
            [[ ${2:-} == /* ]] || { echo 'Укажите абсолютный путь после --target.' >&2; exit 2; }
            destination=$(realpath -m -- "$2")
            shift
            ;;
        -h|--help)
            echo 'Использование: ./install.sh [--no-packages] [--no-services] [--with-sddm] [--skip-fn] [--target /путь]'
            exit 0
            ;;
        *) echo "Неизвестный параметр: $1" >&2; exit 2 ;;
    esac
    shift
done

((EUID != 0)) || { echo 'Запустите установщик обычным пользователем.' >&2; exit 1; }
[[ $destination != / ]] || { echo 'Корень системы нельзя использовать как домашний каталог.' >&2; exit 1; }
if [[ $destination != "$HOME" ]]; then
    packages=false
    services=false
    configure_fn=false
    if $sddm; then
        echo 'Системные параметры доступны при установке в домашний каталог.' >&2
        exit 2
    fi
fi

if $packages; then
    command -v pacman >/dev/null || { echo 'Установка пакетов рассчитана на CachyOS и Arch Linux.' >&2; exit 1; }
    dependencies=(
        hyprland hypridle hyprlock hyprpicker xdg-desktop-portal-hyprland uwsm
        qt6-5compat qt6-multimedia-ffmpeg qt6-imageformats qt6ct
        jq python curl rsync wl-clipboard cliphist grim slurp wf-recorder
        imagemagick ffmpeg zbar brightnessctl ddcutil playerctl easyeffects cava
        matugen networkmanager upower power-profiles-daemon libnotify fuzzel
        adwaita-fonts ttf-jetbrains-mono kitty zsh btop nautilus firefox
        gnome-calculator gnome-text-editor tesseract tesseract-data-eng tesseract-data-rus fprintd
    )
    if ! command -v quickshell >/dev/null || ! command -v qs >/dev/null; then
        dependencies+=(quickshell)
    fi
    if $configure_fn; then
        dependencies+=(python-evdev)
    fi
    if $sddm; then
        dependencies+=(sddm)
    fi
    sudo pacman -S --needed "${dependencies[@]}"
fi

mkdir -p -- "$destination"
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
cp -a -- "$repo/home/." "$stage/"
chmod --reference="$destination" "$stage"
python3 - "$stage" "$destination" <<'PY'
import json
from pathlib import Path
import sys

stage = Path(sys.argv[1])
destination = sys.argv[2]
marker = b"@SERPANTINUM_HOME@"
for path in stage.rglob("*"):
    if path.is_symlink() or not path.is_file():
        continue
    data = path.read_bytes()
    if marker not in data:
        continue
    replacement = json.dumps(destination, ensure_ascii=False)[1:-1] if path.suffix == ".json" else destination
    path.write_bytes(data.replace(marker, replacement.encode()))
PY

if $configure_fn && [[ -t 0 ]]; then
    if /usr/bin/python3 -I -c 'import evdev' 2>/dev/null; then
        echo 'Назначение Fn для смены раскладки. Доступ к событиям клавиатуры запрашивается через sudo.'
        if sudo -v && fn_code=$(sudo -n /usr/bin/python3 -I "$repo/scripts/capture-fn.py") &&
            [[ $fn_code =~ ^[0-9]+$ ]]; then
            printf '%s\n' "$fn_code" > "$stage/.config/hypr/config/serpantinum-fn-key"
            echo "Клавиша назначена (код Hyprland $fn_code)."
        else
            echo 'Назначение Fn пропущено.'
        fi
    else
        echo 'Для назначения Fn установите python-evdev или запустите установку с пакетами.'
    fi
fi

backup_base="$destination/.local/state/serpantinum-ui/backups"
install -d -m 700 -- "$backup_base"
backup=$(mktemp -d "$backup_base/install-XXXXXXXX")
echo "Резервная копия заменённых файлов: $backup"
rsync -rlpt --checksum --omit-dir-times --backup --backup-dir="$backup/home" -- "$stage/" "$destination/"

if $sddm; then
    system_backup=$(sudo mktemp -d /var/backups/serpantinum-ui-XXXXXXXX)
    echo "Резервная копия системных файлов: $system_backup"
    install -d "$stage/system/etc/sddm.conf.d" "$stage/system/usr/share/sddm/themes"
    printf '[Theme]\nCurrent=serpantinum\n' > "$stage/system/etc/sddm.conf.d/90-serpantinum.conf"
    cp -a "$stage/.local/share/sddm/themes/serpantinum" "$stage/system/usr/share/sddm/themes/"
    sudo rsync -rlt --backup --backup-dir="$system_backup" -- "$stage/system/" /
fi

if $services; then
    units=(desktop-auto-profiles.service desktop-game-runtime.service desktop-profile-discord.service)
    if systemctl --user daemon-reload 2>/dev/null; then
        systemctl --user enable "${units[@]}"
        # Restart active workers so they pick up the installed scripts.
        systemctl --user try-restart "${units[@]}"
    else
        mkdir -p "$HOME/.config/systemd/user/default.target.wants"
        for unit in "${units[@]}"; do
            ln -sfn "../$unit" "$HOME/.config/systemd/user/default.target.wants/$unit"
        done
    fi
fi

echo 'Готово. При следующем входе выберите сеанс Hyprland (uwsm-managed).'
