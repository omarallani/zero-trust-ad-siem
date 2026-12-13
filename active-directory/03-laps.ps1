<#
    03 - Windows LAPS (Local Administrator Password Solution)
    Un mot de passe d'administrateur local different par poste, stocke
    chiffre dans l'AD et renouvele automatiquement apres usage.
    Configure via une GPO (GPO_LAPS) liee aux OU des postes.
#>

# Prerequis : schema AD etendu pour LAPS
Update-LapsADSchema -Confirm:$false

# Droit pour les ordinateurs d'ecrire leur mot de passe dans l'AD
Set-LapsADComputerSelfPermission -Identity "OU=Tier2,DC=corp,DC=novaris,DC=internal"

<#
    Reglages appliques par la GPO_LAPS (cles sous
    HKLM\Software\Microsoft\Policies\LAPS) :

    BackupDirectory            = 2    # 2 = Active Directory
    ADPasswordEncryptionEnabled= 1    # mot de passe chiffre dans l'AD
    PasswordComplexity         = 4    # majuscules + minuscules + chiffres + speciaux
    PasswordLength             = 20
    PasswordAgeDays            = 30
    PostAuthenticationActions  = 3    # reset du mot de passe apres usage
    AdministratorAccountName   = windows11   # compte admin local gere
#>

# Lecture d'un mot de passe LAPS (geste helpdesk, trace dans l'AD)
# Get-LapsADPassword -Identity CLIENT-PC -AsPlainText

# Forcer le renouvellement immediat apres une intervention
# Set-LapsADPasswordExpirationTime -Identity CLIENT-PC
