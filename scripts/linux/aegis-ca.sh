#!/usr/bin/env bash
# Aegis Infra Lab - autorité de certification interne et certificat du portail
# Usage : sudo ./aegis-ca.sh [nom_du_site]     (par défaut : web.aegis.local)
# Crée (une seule fois) l'autorité "Aegis Root CA", puis un certificat serveur signé par elle.
# La clé privée de la CA reste dans /root/aegis-ca (0700) : elle ne doit jamais quitter le serveur.
set -euo pipefail

SITE=${1:-web.aegis.local}
CA_DIR=${CA_DIR:-/root/aegis-ca}
CERT_DIR=${CERT_DIR:-/etc/nginx/ssl}
JOURS_CA=3650
JOURS_SITE=825

[[ $EUID -eq 0 ]] || { echo "À lancer avec sudo." >&2; exit 1; }
install -d -m 0700 "$CA_DIR"
install -d -m 0755 "$CERT_DIR"

# 1. Autorité racine (créée une seule fois)
if [[ ! -f $CA_DIR/aegis-root-ca.key ]]; then
  openssl genrsa -out "$CA_DIR/aegis-root-ca.key" 4096
  chmod 0600 "$CA_DIR/aegis-root-ca.key"
  openssl req -x509 -new -key "$CA_DIR/aegis-root-ca.key" -sha256 -days "$JOURS_CA" \
    -subj "/C=FR/O=Aegis Infra Lab/CN=Aegis Root CA" \
    -addext "basicConstraints=critical,CA:TRUE" \
    -addext "keyUsage=critical,keyCertSign,cRLSign" \
    -out "$CA_DIR/aegis-root-ca.crt"
  echo "[+] Autorité Aegis Root CA créée"
else
  echo "[=] Autorité Aegis Root CA déjà présente"
fi

# 2. Certificat serveur pour le portail
openssl genrsa -out "$CERT_DIR/$SITE.key" 2048
chmod 0600 "$CERT_DIR/$SITE.key"
openssl req -new -key "$CERT_DIR/$SITE.key" -subj "/C=FR/O=Aegis Infra Lab/CN=$SITE" -out "$CA_DIR/$SITE.csr"
cat > "$CA_DIR/$SITE.ext" <<EXT
basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:$SITE
EXT
openssl x509 -req -in "$CA_DIR/$SITE.csr" -CA "$CA_DIR/aegis-root-ca.crt" -CAkey "$CA_DIR/aegis-root-ca.key" \
  -CAcreateserial -days "$JOURS_SITE" -sha256 -extfile "$CA_DIR/$SITE.ext" -out "$CERT_DIR/$SITE.crt"

# 3. Vérifications
openssl verify -CAfile "$CA_DIR/aegis-root-ca.crt" "$CERT_DIR/$SITE.crt"
openssl x509 -in "$CERT_DIR/$SITE.crt" -noout -subject -issuer -enddate -ext subjectAltName
echo "[+] Certificat $SITE signé par Aegis Root CA"
echo "    À installer sur les postes clients (autorités racines de confiance) : $CA_DIR/aegis-root-ca.crt"
