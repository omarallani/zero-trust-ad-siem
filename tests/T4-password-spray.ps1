<#
    Test T4 - Password spraying  (MITRE T1110.003)
    A lancer depuis ADMIN-PAW. Teste un mot de passe courant sur tous les
    comptes du domaine : on verifie qu'aucun n'est compromis, puis que le
    verrouillage se declenche. Wazuh doit voir la rafale d'echecs.
#>

Add-Type -AssemblyName System.DirectoryServices.AccountManagement
$ctx = New-Object System.DirectoryServices.AccountManagement.PrincipalContext('Domain','corp.novaris.internal')

$users = @("k.benali","s.durand","l.haddad","j.martin","adm-t2-kbenali",
           "administrator","svc-backup2","it.admin","adm-t0-kbenali","guest")

"=== Spray : Password1 sur $($users.Count) comptes ==="
foreach ($u in $users) {
    $ok = $ctx.ValidateCredentials($u,'Password1')
    "{0,-18} {1}" -f $u, ($(if ($ok) {'COMPROMIS'} else {'echec'}))
}

# Deuxieme phase : forcer le verrouillage de j.martin (12 mauvais essais)
"=== Verrouillage : 12 essais sur j.martin ==="
1..12 | ForEach-Object { [void]$ctx.ValidateCredentials('j.martin','Wrong!'+$_) }
Get-ADUser j.martin -Properties LockedOut,BadLogonCount |
    Select-Object SamAccountName,LockedOut,BadLogonCount

<#
    Resultat attendu :
      - tous les comptes en "echec" (la politique 14 car. defait le spray) ;
      - j.martin LockedOut = True, BadLogonCount >= 10 ;
    Alertes Wazuh : 60122 (x N), 60204 (rafale, niv.10), 60115 (lockout, niv.9).
#>
