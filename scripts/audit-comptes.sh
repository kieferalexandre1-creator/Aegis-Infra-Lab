#!/usr/bin/env bash
# Borealis Linux Lab - audit rapide des comptes et des accès
# Usage : sudo ./audit-comptes.sh
# Signale : UID 0 en double, comptes sans mot de passe, comptes avec shell de connexion,
#           membres de sudo et borealis-admin, clés SSH autorisées, comptes jamais connectés.
set -uo pipefail
[[ $EUID -eq 0 ]] || { echo "À lancer avec sudo." >&2; exit 1; }

alertes=0
alerte() { printf '  [ALERTE] %s\n' "$*"; alertes=$((alertes+1)); }
info()   { printf '  - %s\n' "$*"; }
titre()  { printf '\n== %s ==\n' "$*"; }

echo "Audit des comptes · $(hostname) · $(date '+%F %T')"

titre "Comptes avec UID 0 (seul root attendu)"
while IFS=: read -r nom _ uid _; do
  [[ $uid == 0 ]] || continue
  if [[ $nom == root ]]; then info "root"; else alerte "$nom a l'UID 0"; fi
done < /etc/passwd

titre "Comptes sans mot de passe"
vides=0
while IFS=: read -r nom mdp _; do
  if [[ -z $mdp ]]; then alerte "$nom n'a aucun mot de passe"; vides=1; fi
done < /etc/shadow
(( vides )) || info "aucun"

titre "Comptes avec un shell de connexion"
while IFS=: read -r nom _ uid _ _ home shell; do
  case $shell in */nologin|*/false|*/sync|"") continue ;; esac
  derniere=$(lastlog -u "$nom" 2>/dev/null | awk 'NR==2 { if ($0 ~ /Never|Jamais|\*\*/) print "jamais"; else print $4" "$5" "$6" "$9 }')
  info "$nom (uid $uid, $shell, dernière connexion : ${derniere:-inconnue})"
  if [[ -f $home/.ssh/authorized_keys ]]; then
    n=$(grep -cvE '^\s*(#|$)' "$home/.ssh/authorized_keys" || true)
    info "    clés SSH autorisées : $n"
  fi
done < /etc/passwd

titre "Groupes à privilèges"
for g in sudo borealis-admin; do
  membres=$(getent group "$g" | cut -d: -f4)
  info "$g : ${membres:-(aucun membre)}"
done

titre "Règles sudo sans mot de passe"
if grep -RhsE '^[^#].*NOPASSWD' /etc/sudoers /etc/sudoers.d/ ; then
  info "(à justifier : acceptable en lab pour Ansible, à éviter en production)"
else
  info "aucune"
fi

printf '\n== Résultat : %d alerte(s) ==\n' "$alertes"
exit "$alertes"
