#!/usr/bin/env bash
# Borealis Linux Lab - rapport de supervision (chapitre 6)
# Usage : ./monitoring.sh            -> rapport à l'écran
#         ./monitoring.sh >> logs/monitoring.log 2>&1   (via cron)
# Code retour : 0 = OK, 1 = au moins une alerte (disque, RAM ou SSH)
set -uo pipefail

SEUIL_DISQUE=85   # % d'occupation de / au-delà duquel on alerte
SEUIL_RAM=90      # % de RAM utilisée au-delà duquel on alerte
alertes=0

ligne() { printf '%s\n' "=================================="; }

ligne
echo "     BOREALIS LINUX LAB"
echo "     Rapport de supervision"
ligne
echo "Date    : $(date '+%Y-%m-%d %H:%M:%S')"
echo "Serveur : $(hostname)"
echo

echo "=== CHARGE SYSTEME ==="
uptime
echo

echo "=== MEMOIRE RAM ==="
free -h
ram=$(free | awk '/^Mem:/ {printf "%d", ($2-$7)*100/$2}')
echo "RAM utilisée : ${ram} %"
if (( ram >= SEUIL_RAM )); then echo "[ALERTE] RAM >= ${SEUIL_RAM} %"; alertes=1; fi
echo

echo "=== ESPACE DISQUE ==="
df -h /
disque=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if (( disque >= SEUIL_DISQUE )); then echo "[ALERTE] disque / à ${disque} %"; alertes=1; fi
echo

echo "=== SERVICE SSH ==="
if systemctl is-active --quiet ssh; then
  echo "SSH : ACTIF"
else
  echo "[ALERTE] SSH : INACTIF"; alertes=1
fi
echo

echo "=== TENTATIVES SSH REFUSEES (24 h) ==="
if command -v journalctl >/dev/null; then
  journalctl -u ssh --since "24 hours ago" --no-pager 2>/dev/null \
    | grep -cEi "Failed|Invalid user" || true
fi
echo

if (( alertes )); then echo "=== FIN DU RAPPORT : ALERTE(S) ==="; else echo "=== FIN DU RAPPORT : OK ==="; fi
exit "$alertes"
