#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# WISHBRIDGE BACKUP SYSTEM v2.3 (FINAL PERFECT HYBRID)
# =============================================================================
set -euo pipefail
IFS=$'\n\t'

readonly WB_VERSION="v2.3-final"

# PATHS
readonly BASE_DIR="${HOME}/WishBridge"
readonly BACKUP_DIR="${BASE_DIR}/backups"
readonly SNAPSHOT_DIR="${BASE_DIR}/snapshots"
readonly LOG_DIR="${BASE_DIR}/logs"
readonly METRICS_FILE="${BASE_DIR}/metrics.log"

# SETTINGS
readonly KEEP_BACKUPS=7
readonly KEEP_CLOUD_BACKUPS=14
readonly MIN_FREE_MB=500
readonly CLOUD_REMOTE="drive:WishBridge_Backups"

# TARGETS (Пути из твоей диагностики)
readonly BACKUP_TARGETS=( ".wishbridge" "AI" )

# COLORS
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

log() {
    local level="$1" msg="$2"
    local ts=$(date "+%Y-%m-%d %H:%M:%S")
    mkdir -p "$LOG_DIR"
    echo "${ts} [$level] $msg" >> "${LOG_DIR}/backup.log"
    case "$level" in
        INFO) echo -e "${CYAN}[INFO]${NC} $msg" ;;
        OK)   echo -e "${GREEN}[OK]${NC} $msg" ;;
        WARN) echo -e "${YELLOW}[WARN]${NC} $msg" ;;
        ERROR) echo -e "${RED}[ERROR]${NC} $msg" ;;
    esac
}

on_error() {
    local code=$?
    if [ $code -eq 130 ]; then log "WARN" "Прервано"; exit 0; fi
    log "ERROR" "Ошибка на строке $LINENO"
    exit $code
}
trap on_error ERR INT

check_env() {
    log "INFO" "Проверка окружения..."
    mkdir -p "$BACKUP_DIR" "$SNAPSHOT_DIR" "$LOG_DIR"
    for cmd in tar rsync sha256sum rclone; do
        command -v "$cmd" >/dev/null || { log "ERROR" "Установи: pkg install $cmd"; exit 1; }
    done
}

check_disk() {
    local kb=$(df "$HOME" | tail -1 | awk '{print $4}')
    local mb=$((kb / 1024))
    log "INFO" "Свободно: ${mb}MB"
    [ "$mb" -lt "$MIN_FREE_MB" ] && { log "ERROR" "Мало места!"; exit 1; }
}

create_snapshot() {
    local ts=$(date +"%Y%m%d_%H%M%S")
    local snap="${SNAPSHOT_DIR}/snap_${ts}"
    mkdir -p "$snap"
    log "INFO" "Снапшот в $snap"
    for t in "${BACKUP_TARGETS[@]}"; do
        if [ -e "${HOME}/$t" ]; then
            mkdir -p "$(dirname "$snap/$t")"
            rsync -a --delete --exclude="__pycache__" --exclude="*.so" "$HOME/$t" "$snap/$(dirname "$t")"
            log "INFO" " + $t скопирован"
        else
            log "WARN" " - пропуск: $t (не найден)"
        fi
    done
    echo "$snap"
}

create_archive() {
    local snap="$1"
    local file="${BACKUP_DIR}/wb_$(date +%Y%m%d_%H%M%S).tar.gz"
    log "INFO" "Сжатие..."
    tar -czf "$file" -C "$snap" .
    log "OK" "Архив создан: $(basename "$file")"
    echo "$file"
}

sign_backup() {
    sha256sum "$1" > "${1}.sha256"
    log "OK" "Хеш-сумма создана"
}

upload_cloud() {
    log "INFO" "Облако: $CLOUD_REMOTE"
    if rclone copy "$1" "$CLOUD_REMOTE"; then
        rclone copy "${1}.sha256" "$CLOUD_REMOTE"
        log "OK" "Загружено успешно"
    else
        log "WARN" "Облако недоступно"
    fi
}

cleanup() {
    log "INFO" "Очистка старых файлов..."
    find "$BACKUP_DIR" -type f -mtime +$KEEP_BACKUPS -delete
    find "$SNAPSHOT_DIR" -maxdepth 1 -type d -mtime +2 -exec rm -rf {} +
}

main() {
    echo -e "${CYAN}=== WishBridge Backup ${WB_VERSION} ===${NC}"
    check_env
    check_disk
    local snap=$(create_snapshot)
    local archive=$(create_archive "$snap")
    sign_backup "$archive"
    upload_cloud "$archive"
    cleanup
    log "OK" "Миссия выполнена"
}

main "$@"
