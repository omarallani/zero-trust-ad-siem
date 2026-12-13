<#
    06 - Politique de verrouillage de comptes
    Decouverte au test T4 : par defaut, Windows ne verrouille JAMAIS les comptes.
    On active un verrouillage apres 10 echecs, pour casser le password spraying.
#>

Set-ADDefaultDomainPasswordPolicy -Identity corp.novaris.internal `
    -LockoutThreshold 10 `
    -LockoutDuration (New-TimeSpan -Minutes 15) `
    -LockoutObservationWindow (New-TimeSpan -Minutes 15)

Get-ADDefaultDomainPasswordPolicy |
    Select-Object LockoutThreshold, LockoutDuration, LockoutObservationWindow
