<#
.SYNOPSIS
    Aegis Infra Lab - création de la structure Active Directory du domaine aegis.local.
.DESCRIPTION
    Crée l'OU principale AEGIS-ENTREPRISE et ses sous-OU, les groupes de sécurité par service,
    puis des comptes de test rattachés à leur groupe.
    Le mot de passe temporaire est demandé à l'exécution (jamais écrit dans le script)
    et doit être changé à la première connexion.
    Le script est idempotent : relancé, il ne recrée pas ce qui existe déjà.
.EXAMPLE
    .\New-AegisAD.ps1
    .\New-AegisAD.ps1 -WhatIf      # simulation, aucune modification
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$RootOU = 'AEGIS-ENTREPRISE'
)

Import-Module ActiveDirectory -ErrorAction Stop

$domainDN = (Get-ADDomain).DistinguishedName
$rootDN   = "OU=$RootOU,$domainDN"
$upnSuffix = (Get-ADDomain).DNSRoot

$sousOU  = 'Utilisateurs', 'Groupes', 'Ordinateurs', 'Serveurs'
$groupes = 'Informatique', 'RH', 'Comptabilite'
$comptes = @(
    @{ Login = 'jdupont';  Prenom = 'Jean';    Nom = 'Dupont';  Groupe = 'Informatique' }
    @{ Login = 'cmartin';  Prenom = 'Claire';  Nom = 'Martin';  Groupe = 'RH' }
    @{ Login = 'tbernard'; Prenom = 'Thomas';  Nom = 'Bernard'; Groupe = 'Comptabilite' }
)

function Test-OU([string]$dn) {
    [bool](Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'" -ErrorAction SilentlyContinue)
}

# 1. Unités d'organisation
if (-not (Test-OU $rootDN)) {
    if ($PSCmdlet.ShouldProcess($rootDN, 'Créer l''OU')) {
        New-ADOrganizationalUnit -Name $RootOU -Path $domainDN -ProtectedFromAccidentalDeletion $true
        Write-Host "[+] OU $RootOU créée"
    }
} else { Write-Host "[=] OU $RootOU déjà présente" }

foreach ($ou in $sousOU) {
    $dn = "OU=$ou,$rootDN"
    if (-not (Test-OU $dn)) {
        if ($PSCmdlet.ShouldProcess($dn, 'Créer l''OU')) {
            New-ADOrganizationalUnit -Name $ou -Path $rootDN -ProtectedFromAccidentalDeletion $true
            Write-Host "[+] OU $ou créée"
        }
    } else { Write-Host "[=] OU $ou déjà présente" }
}

# 2. Groupes de sécurité
foreach ($g in $groupes) {
    if (-not (Get-ADGroup -Filter "Name -eq '$g'" -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess($g, 'Créer le groupe')) {
            New-ADGroup -Name $g -GroupScope Global -GroupCategory Security -Path "OU=Groupes,$rootDN"
            Write-Host "[+] Groupe $g créé"
        }
    } else { Write-Host "[=] Groupe $g déjà présent" }
}

# 3. Comptes de test (mot de passe temporaire demandé une seule fois)
$motDePasse = Read-Host -AsSecureString 'Mot de passe temporaire des comptes de test'
foreach ($c in $comptes) {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$($c.Login)'" -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess($c.Login, 'Créer l''utilisateur')) {
            New-ADUser -SamAccountName $c.Login `
                       -UserPrincipalName "$($c.Login)@$upnSuffix" `
                       -Name "$($c.Prenom) $($c.Nom)" -GivenName $c.Prenom -Surname $c.Nom `
                       -Path "OU=Utilisateurs,$rootDN" `
                       -AccountPassword $motDePasse -Enabled $true `
                       -ChangePasswordAtLogon $true
            Write-Host "[+] Utilisateur $($c.Login) créé"
        }
    } else { Write-Host "[=] Utilisateur $($c.Login) déjà présent" }

    if ($PSCmdlet.ShouldProcess("$($c.Login) -> $($c.Groupe)", 'Ajouter au groupe')) {
        Add-ADGroupMember -Identity $c.Groupe -Members $c.Login -ErrorAction SilentlyContinue
    }
}

Write-Host "`nStructure en place :"
Get-ADOrganizationalUnit -SearchBase $rootDN -Filter * | Select-Object Name | Format-Table -AutoSize
foreach ($g in $groupes) {
    $membres = (Get-ADGroupMember $g | Select-Object -ExpandProperty SamAccountName) -join ', '
    Write-Host ("  {0,-13} : {1}" -f $g, $membres)
}
