#!/usr/bin/env bash
# Borealis Linux Lab - sauvegarde de /srv/borealis avec rotation et contrôle d'intégrité
# Usage : sudo ./backup.sh            -> crée une archive datée + empreinte SHA-256
#         sudo ./backup.sh --verifier -> vérifie la dernière archive (empreinte + lecture complète)
# Rotation : garde les RETENTION dernières archives.
set -euo pipefail

SOURCE=/srv/borealis
DEST=${DEST:-/var/backups/borealis}
RETENTION=${RETENTION:-7}
HOTE=$(hostname)
DATE=$(date '+%Y%m%d-%H%M%S')
ARCHIVE="$DEST/${HOTE}-borealis-${DATE}.tar.gz"

log() { printf '%s [backup] %s\n' "$(date '+%F %T')" "$*"; logger -t borealis-backup "$*" 2>/dev/null || true; }

[[ $EUID -eq 0 ]] || { echo "À lancer avec sudo (droits nécessaires sur /srv/borealis/backup)." >&2; exit 1; }

verifier() {
  local derniere
  derniere=$(find "$DEST" -maxdepth 1 -name '*-borealis-*.tar.gz' -printf '%T@ %p\n' 2>/dev/null | sort -n | tail -1 | cut -d' ' -f2-)
  [[ -n $derniere ]] || { log "aucune archive trouvée dans $DEST"; exit 1; }
  ( cd "$DEST" && sha256sum -c "$(basename "$derniere").sha256" )
  tar -tzf "$derniere" >/dev/null
  log "archive vérifiée : $(basename "$derniere") ($(tar -tzf "$derniere" | wc -l) éléments)"
}

if [[ ${1:-} == --verifier ]]; then verifier; exit 0; fi

install -d -m 0700 -o root -g root "$DEST"
log "début de la sauvegarde de $SOURCE"
# --numeric-owner et -p : propriétaires, groupes et droits (dont SetGID) conservés à l'identique
tar --numeric-owner -cpzf "$ARCHIVE" -C / "${SOURCE#/}"
chmod 0600 "$ARCHIVE"
( cd "$DEST" && sha256sum "$(basename "$ARCHIVE")" > "$(basename "$ARCHIVE").sha256" )
log "archive créée : $(basename "$ARCHIVE") ($(du -h "$ARCHIVE" | cut -f1))"

# Rotation : suppression des archives au-delà des RETENTION plus récentes
mapfile -t anciennes < <(find "$DEST" -maxdepth 1 -name '*-borealis-*.tar.gz' -printf '%T@ %p\n' | sort -rn | tail -n +$((RETENTION + 1)) | cut -d' ' -f2-)
for f in "${anciennes[@]}"; do
  rm -f -- "$f" "$f.sha256"
  log "rotation : $(basename "$f") supprimée"
done

verifier
