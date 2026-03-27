#!/data/data/com.termux/files/usr/bin/bash
# =============================================================================
# WISHBRIDGE CONFIG SYNC (GITHUB AUTO-SAVE)
# =============================================================================
set -e

# Цвета
readonly G='\033[0;32m'
readonly C='\033[0;36m'
readonly NC='\033[0m'

echo -e "${C}>>> Синхронизация конфигурации WishBridge...${NC}"

cd ~

# 1. Добавляем изменения (только те, что не в .gitignore)
git add .bashrc wb_memory.py wb-backup.sh .wishbridge/ wb-save.sh .gitignore

# 2. Спрашиваем описание изменений
echo -ne "${G}Что именно ты изменил? (Enter для 'Update config'): ${NC}"
read msg
if [ -z "$msg" ]; then msg="Update config $(date '+%Y-%m-%d %H:%M')"; fi

# 3. Коммит и Пуш
git commit -m "$msg" || echo "Изменений не найдено."
git push origin main

echo -e "${G}✅ Все изменения сохранены на GitHub!${NC}"
