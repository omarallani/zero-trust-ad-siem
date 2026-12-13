<#
    04 - GPO de durcissement du domaine (GPO_SEC_Domaine)
    Reduction de la surface d'attaque Windows / AD, appliquee au niveau du domaine.
#>

function Set-Reg($path, $name, $value, $type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type
}

# LLMNR desactive (empeche l'empoisonnement de noms, outil Responder)
Set-Reg "HKLM:\Software\Policies\Microsoft\Windows NT\DNSClient" "EnableMulticast" 0

# Signature SMB obligatoire (anti relais SMB)
Set-Reg "HKLM:\System\CurrentControlSet\Services\LanmanServer\Parameters" "RequireSecuritySignature" 1
Set-Reg "HKLM:\System\CurrentControlSet\Services\LanmanWorkstation\Parameters" "RequireSecuritySignature" 1

# NTLMv2 uniquement, refus de LM et NTLMv1
Set-Reg "HKLM:\System\CurrentControlSet\Control\Lsa" "LmCompatibilityLevel" 5

# LSASS en processus protege (anti vol d'identifiants type Mimikatz)
Set-Reg "HKLM:\System\CurrentControlSet\Control\Lsa" "RunAsPPL" 1

# WDigest desactive (pas de mot de passe en clair en memoire)
Set-Reg "HKLM:\System\CurrentControlSet\Control\SecurityProviders\WDigest" "UseLogonCredential" 0

# Journalisation PowerShell (ScriptBlock) + ligne de commande dans l'event 4688
Set-Reg "HKLM:\Software\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" "EnableScriptBlockLogging" 1
Set-Reg "HKLM:\System\CurrentControlSet\Control\Lsa\Audit" "ProcessCreationIncludeCmdLine_Enabled" 1

Write-Host "Durcissement applique. Un gpupdate /force puis un redemarrage sont necessaires."
