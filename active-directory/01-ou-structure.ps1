<#
    01 - Arborescence des OU par tier
    Domaine : corp.novaris.internal  (NOVARIS)
    A lancer sur le controleur de domaine (PowerShell, module ActiveDirectory).

    Logique : ranger l'annuaire par niveau de privilege (Enterprise Access Model
    de Microsoft) pour pouvoir ensuite interdire qu'un compte d'un tier
    ouvre une session sur une machine d'un autre tier.
#>

Import-Module ActiveDirectory

$base = "DC=corp,DC=novaris,DC=internal"

# T0 = coeur du domaine (DC), T1 = serveurs, T2 = postes / helpdesk
# PAW = poste d'administration dedie, Desactives = comptes retires
$ous = @("Tier0","Tier1","Tier2","PAW","Utilisateurs","Groupes","Desactives")

foreach ($ou in $ous) {
    New-ADOrganizationalUnit -Name $ou -Path $base -ProtectedFromAccidentalDeletion $true
}

Get-ADOrganizationalUnit -Filter * | Select-Object Name | Sort-Object Name
