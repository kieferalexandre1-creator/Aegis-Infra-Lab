<#
.SYNOPSIS
    Aegis Infra Lab - tests de validation depuis le poste client WIN-CLIENT01.
.DESCRIPTION
    Vérifie le domaine, le DNS (enregistrements A et SRV), le DHCP, les services
    du contrôleur de domaine, le portail web en HTTPS et la redirection HTTP.
    Affiche OK / ÉCHEC pour chaque test et un résumé final.
.EXAMPLE
    .\Test-AegisInfra.ps1
#>
[CmdletBinding()]
param(
    [string]$Domaine  = 'aegis.local',
    [string]$DC       = '192.168.56.10',
    [string]$Web      = 'web.aegis.local',
    [string]$Zabbix   = '192.168.56.24',
    [string]$Passerelle = '192.168.56.2'
)

$script:ok = 0; $script:ko = 0
function Resultat([string]$nom, [bool]$reussi, [string]$detail = '') {
    if ($reussi) { $script:ok++; Write-Host ("  [OK]     {0} {1}" -f $nom, $detail) -ForegroundColor Green }
    else         { $script:ko++; Write-Host ("  [ÉCHEC]  {0} {1}" -f $nom, $detail) -ForegroundColor Red }
}
function Titre([string]$t) { Write-Host "`n== $t ==" -ForegroundColor Cyan }

Write-Host "Aegis Infra Lab · tests depuis $env:COMPUTERNAME · $(Get-Date -Format 'yyyy-MM-dd HH:mm')"

Titre 'Poste et domaine'
$cs = Get-CimInstance Win32_ComputerSystem
Resultat 'Poste membre du domaine' ($cs.PartOfDomain -and $cs.Domain -eq $Domaine) "($($cs.Domain))"
Resultat 'Canal sécurisé avec le DC' ([bool](Test-ComputerSecureChannel -ErrorAction SilentlyContinue))

Titre 'Configuration réseau reçue (DHCP)'
$ip = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object -First 1
Resultat 'Passerelle = OPNsense' ($ip.IPv4DefaultGateway.NextHop -eq $Passerelle) "($($ip.IPv4DefaultGateway.NextHop))"
Resultat 'DNS = contrôleur de domaine' ($ip.DNSServer.ServerAddresses -contains $DC) "($($ip.DNSServer.ServerAddresses -join ', '))"

Titre 'DNS'
$a = Resolve-DnsName $Web -Type A -ErrorAction SilentlyContinue
Resultat "Résolution de $Web" ([bool]$a) "($($a.IPAddress))"
$srv = Resolve-DnsName "_ldap._tcp.dc._msdcs.$Domaine" -Type SRV -ErrorAction SilentlyContinue
Resultat 'Enregistrement SRV du contrôleur de domaine' ([bool]$srv) "($($srv.NameTarget | Select-Object -First 1))"

Titre 'Services du contrôleur de domaine'
foreach ($p in @(@{n='DNS';p=53}, @{n='Kerberos';p=88}, @{n='LDAP';p=389}, @{n='SMB';p=445})) {
    $t = Test-NetConnection $DC -Port $p.p -WarningAction SilentlyContinue
    Resultat "$($p.n) ($($p.p)/tcp)" $t.TcpTestSucceeded
}

Titre 'Portail web'
try {
    $r = Invoke-WebRequest "https://$Web/" -UseBasicParsing -TimeoutSec 10
    Resultat 'HTTPS avec certificat de confiance (Aegis Root CA)' ($r.StatusCode -eq 200) "(HTTP $($r.StatusCode))"
} catch { Resultat 'HTTPS avec certificat de confiance (Aegis Root CA)' $false "($($_.Exception.Message))" }
try {
    $h = Invoke-WebRequest "http://$Web/" -UseBasicParsing -MaximumRedirection 0 -TimeoutSec 10 -ErrorAction SilentlyContinue
    $code = [int]$h.StatusCode
} catch { $code = [int]$_.Exception.Response.StatusCode }
Resultat 'Redirection HTTP vers HTTPS' ($code -in 301, 302, 308) "(HTTP $code)"

Titre 'Supervision'
$z = Test-NetConnection $Zabbix -Port 80 -WarningAction SilentlyContinue
Resultat 'Interface web Zabbix joignable' $z.TcpTestSucceeded

Write-Host ("`n== Résultat : {0} OK, {1} échec(s) ==" -f $script:ok, $script:ko) -ForegroundColor Cyan
exit $script:ko
