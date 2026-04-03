#!/data/data/com.termux/files/usr/bin/bash

echo
echo "==============================="
echo "WISHBRIDGE MORNING DIAGNOSTICS"
echo "==============================="
echo

echo "---- SYSTEM ----"
date
uptime
echo

echo "---- RAM ----"
free -h
echo

echo "---- LLM PROCESS ----"
ps aux | grep llama-server | grep -v grep
echo

echo "---- PYTHON PROCESSES ----"
ps aux | grep python | grep -v grep
echo

echo "---- PORTS ----"
ss -tuln | grep -E "8080|8082|9090"
echo

echo "---- MODELS ----"
ls -lh ~/WishBridge/models 2>/dev/null
echo

echo "---- AGENTS ----"
ls ~/agents 2>/dev/null
echo

echo "---- AGENTS.JSON ----"
cat ~/WishBridge/backend/core/agents.json 2>/dev/null
echo

echo "---- GIT STATUS ----"
cd ~/workspace/wishbridge-game 2>/dev/null && git status
echo

echo "---- LAST LOGS ----"
tail -n 20 ~/WishBridge/logs/* 2>/dev/null
echo

echo "---- GOALS ----"
cat ~/WishBridge/goals.json 2>/dev/null
echo

echo "==== END OF REPORT ===="
echo
