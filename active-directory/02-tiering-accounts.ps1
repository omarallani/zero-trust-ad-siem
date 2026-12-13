<#
    02 - Comptes d'administration separes par tier
    Principe Zero Trust : un administrateur n'utilise JAMAIS son compte
    du quotidien pour administrer. Karim Benali (k.benali) recoit en plus
    deux comptes d'admin dedies, ranges dans leur OU de tier.
#>

Import-Module ActiveDirectory
$base = "DC=corp,DC=novaris,DC=internal"
$t0 = "OU=Tier0,$base"
$t2 = "OU=Tier2,$base"

# --- Compte d'admin de niveau 0 (administre le DC) ---
New-ADUser -Name "adm-t0-kbenali" -SamAccountName adm-t0-kbenali -Path $t0 `
    -AccountPassword (Read-Host -AsSecureString "Mot de passe adm-t0") -Enabled $true

# --- Compte d'admin de niveau 2 (administre les postes) ---
New-ADUser -Name "adm-t2-kbenali" -SamAccountName adm-t2-kbenali -Path $t2 `
    -AccountPassword (Read-Host -AsSecureString "Mot de passe adm-t2") -Enabled $true

# Seuls Administrator et adm-t0-kbenali restent Domain Admins
Add-ADGroupMember "Domain Admins" -Members adm-t0-kbenali

# Protected Users : empeche la mise en cache des identifiants et NTLM pour le T0
Add-ADGroupMember "Protected Users" -Members adm-t0-kbenali

# --- Nettoyage de l'etat "avant" : it.admin trainait dans Domain Admins ---
Remove-ADGroupMember "Domain Admins" -Members it.admin -Confirm:$false
Disable-ADAccount it.admin
Move-ADObject (Get-ADUser it.admin) -TargetPath "OU=Desactives,$base"

Get-ADGroupMember "Domain Admins" | Select-Object SamAccountName
