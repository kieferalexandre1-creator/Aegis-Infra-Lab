# 03 · Renouveler le certificat du portail web.aegis.local

1. Vérifier la date d'expiration :
   ```bash
   sudo openssl x509 -in /etc/nginx/ssl/web.aegis.local.crt -noout -enddate
   ```
2. Générer un nouveau certificat signé par **Aegis Root CA** (l'autorité existante est conservée) :
   ```bash
   sudo ./scripts/linux/aegis-ca.sh web.aegis.local
   ```
3. Tester puis recharger NGINX :
   ```bash
   sudo nginx -t && sudo systemctl reload nginx
   ```
4. Depuis WIN-CLIENT01 : ouvrir `https://web.aegis.local`, vérifier le cadenas et la nouvelle date d'expiration. Les postes font déjà confiance à Aegis Root CA : rien à réinstaller.

La clé privée de l'autorité (`/root/aegis-ca/aegis-root-ca.key`) ne quitte jamais le serveur.
