<#
    05 - Restrictions d'ouverture de session par tier (GPO_T2_Restriction-Connexion)
    Coeur du tiering : un compte a privileges (Domain Admins, admins T0) ne doit
    PAS pouvoir ouvrir de session sur un poste utilisateur (Tier 2).
    Ces droits "Deny logon" sont pousses par GPO sur les OU des postes.

    SID bien connus :
      S-1-5-21-<domaine>-512   = Domain Admins
      S-1-5-21-<domaine>-1112  = GG_T0_Admins (groupe de role T0)

    Droits refuses sur les machines Tier 2 :
      SeDenyInteractiveLogonRight          (ouverture de session locale)
      SeDenyRemoteInteractiveLogonRight    (RDP)
      SeDenyNetworkLogonRight              (acces reseau)
      SeDenyBatchLogonRight / SeDenyServiceLogonRight
#>

# Exemple de GptTmpl.inf genere par la GPO (section Privilege Rights) :
@"
[Privilege Rights]
SeDenyInteractiveLogonRight = *S-1-5-21-DOMAIN-512,*S-1-5-21-DOMAIN-1112
SeDenyRemoteInteractiveLogonRight = *S-1-5-21-DOMAIN-512,*S-1-5-21-DOMAIN-1112
SeDenyNetworkLogonRight = *S-1-5-21-DOMAIN-512,*S-1-5-21-DOMAIN-1112
"@ | Out-Null

# Validation (test T3) : une session adm-t0 sur un poste Tier 2 doit etre refusee
# avec le statut 0xC000015B (logon type non autorise) -> event 4625.
