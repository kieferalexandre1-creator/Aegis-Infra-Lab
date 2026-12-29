# 01 · Créer un utilisateur Active Directory

1. Sur SRV-AEGISAD (PowerShell administrateur) :
   ```powershell
   $mdp = Read-Host -AsSecureString "Mot de passe temporaire"
   New-ADUser -SamAccountName "pdurand" -UserPrincipalName "pdurand@aegis.local" `
              -Name "Paul Durand" -GivenName "Paul" -Surname "Durand" `
              -Path "OU=Utilisateurs,OU=AEGIS-ENTREPRISE,DC=aegis,DC=local" `
              -AccountPassword $mdp -Enabled $true -ChangePasswordAtLogon $true
   Add-ADGroupMember -Identity "Comptabilite" -Members "pdurand"
   ```
2. **Les droits passent par le groupe**, jamais directement par l'utilisateur.
3. Vérifier : `Get-ADUser pdurand -Properties MemberOf | Select-Object Name, MemberOf`
4. Le compte étant dans l'OU `Utilisateurs`, il reçoit automatiquement les GPO liées (Panneau de configuration interdit, verrouillage à 300 s).

**Départ** : `Disable-ADAccount pdurand`, déplacement dans une OU « Désactivés », suppression après récupération des données.

Pour plusieurs comptes d'un coup : [`scripts/windows/New-AegisAD.ps1`](../../scripts/windows/New-AegisAD.ps1).
