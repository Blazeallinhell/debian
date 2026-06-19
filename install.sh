#!/bin/bash

set -e

echo "======================================"
echo " Debian Bootstrap"
echo "======================================"

# Проверка root

if [ "$EUID" -ne 0 ]; then
    echo "Запустите скрипт от root!"
    exit 1
fi

# Поиск обычного пользователя

USER_NAME=$(awk -F: '$3 >= 1000 && $3 < 65534 {print $1; exit}' /etc/passwd)

echo
echo "Найден пользователь: $USER_NAME"
echo

echo "=== Настройка репозиториев ==="

# Удаляем старый sources.list

rm -f /etc/apt/sources.list

cat > /etc/apt/sources.list << EOF
deb https://deb.debian.org/debian trixie main contrib non-free non-free-firmware

deb https://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware

deb https://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
EOF

echo "=== Обновление системы ==="

apt update

apt upgrade -y

echo "=== Установка полезных программ ==="

apt install -y \
sudo \
curl \
wget \
nano \
git \
mc \
htop \
ca-certificates \
gnupg \
lsb-release

echo "=== Добавление пользователя в sudo ==="

usermod -aG sudo $USER_NAME

echo "=== Установка Docker ==="

curl -fsSL https://get.docker.com | sh

echo "=== Добавление пользователя в группу docker ==="

usermod -aG docker $USER_NAME

echo "=== Проверка установки ==="

docker --version

docker compose version

echo

echo "======================================"
echo "Установка завершена!"
echo
echo "Пользователь: $USER_NAME"
echo
echo "Необходимо выйти из системы"
echo "или выполнить:"
echo
echo "reboot"
echo
echo "======================================"
