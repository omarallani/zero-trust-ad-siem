# Plan de tests et preuves

Environnement de test isole. Comptes, adresses et mots de passe fictifs.

## T2 - Reutilisation d'un mot de passe admin local (LAPS)
- **But** : prouver qu'un mot de passe admin local vole sur un poste ne vaut
  rien ailleurs (LAPS = un mot de passe unique par machine, renouvele apres usage).
- **Resultat** : echec d'authentification sur un autre poste - event 4625.

## T3 - Compte Tier-0 sur un poste utilisateur (tiering)
- **But** : un compte a privileges ne doit pas pouvoir ouvrir de session sur un
  poste Tier 2.
- **Resultat** : refuse, statut `0xC000015B` (logon type non autorise) - event 4625.

## T4 - Password spraying
- **Script** : [`../tests/T4-password-spray.ps1`](../tests/T4-password-spray.ps1)
- **Resultat** : aucun compte compromis ; j.martin verrouille (BadLogonCount 14).
- **Decouverte** : la politique de verrouillage n'etait pas activee par defaut.
  Trouvee, comprise, corrigee (10 essais / 15 min) - voir
  [`../active-directory/06-lockout-policy.ps1`](../active-directory/06-lockout-policy.ps1).
- **Alertes Wazuh** : 60122 (x13), 60204 (niv.10), 60115 (niv.9), 60133.

## T5 - Ajout d'un compte a Domain Admins
- **But** : simuler une persistance (MITRE T1098) en ajoutant un compte au
  groupe Domain Admins depuis ADMIN-PAW.
- **Resultat** : detecte immediatement - event 4728, **regle Wazuh 60159, niveau 12**.

## T6 - Rebond depuis la DMZ
- **Script** : [`../tests/T6-dmz-pivot.sh`](../tests/T6-dmz-pivot.sh)
- **Resultat** : 10 ports du DC + 2 ports d'un poste + ping -> tout bloque.
- **Alerte Wazuh** : **regle 87702, niveau 10** (rafale de blocages pare-feu),
  ~19 s apres le debut de l'attaque. Les 13 paquets bloques sont correles en
  une seule alerte (reduction du bruit pour l'analyste).
