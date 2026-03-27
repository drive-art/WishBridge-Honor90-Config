#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# WISHBRIDGE BACKUP SYSTEM v2.3.3 (PURE ROLLS-ROYCE)
# =============================================================================
set -e

# Настройки путей (БЕЗ ЛОГОВ И ЦВЕТОВ)
readonly WB_VERSION="v2.3.3-final"
readonly B_DIR="/data/data/com.termux/files/home/WishBridge/backups"
readonly S_DIR="/data/data/com.termux/files/home/WishBridge/snapshots"
readonly CLOUD="drive:WishBridge_Backups"

# Цвета для терминала
readonly G='\033[0;32m'
readonly C='\033[0;36m'
readonly NC='\033[0m'

msg() { echo -e "${C}[$(date "+%H:%M:%S")]${NC} $1"; }

main() {
    echo -e "${G}=== WishBridge Backup ${WB_VERSION} ===${NC}"
    
    # 1. Подготовка
    mkdir -p "$B_DIR" "$S_DIR"
    local TS=$(date +"%Y%m%d_%H%M%S")
    local SNAP="${S_DIR}/snap_${TS}"
    local ARCHIVE="${B_DIR}/wb_${TS}.tar.gz"
    
    # 2. Снимок
    msg "Создание снимка..."
    mkdir -p "$SNAP"
    [ -d "$HOME/.wishbridge" ] && cp -r "$HOME/.wishbridge" "$SNAP/"
    [ -d "$HOME/AI" ] && cp -r "$HOME/AI" "$SNAP/"
    
    # 3. Сжатие
    msg "Сжатие данных..."
    tar -czf "$ARCHIVE" -C "$SNAP" .
    
    # 4. Облако
    msg "Отправка в Google Drive..."
    if rclone copy "$ARCHIVE" "$CLOUD"; then
        echo -e "${G}✅ Успешно загружено!${NC}"
    else
        echo -e "❌ Ошибка загрузки"
    fi
    
    # 5. Чистка
    rm -rf "$SNAP"
    msg "Готово."
}

main
