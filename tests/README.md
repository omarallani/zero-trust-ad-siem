# Campagne de tests - attaque -> detection -> alerte

Chaque test rejoue une attaque courante et verifie qu'elle produit une alerte
datee et classee dans le SIEM. Scripts dans ce dossier ; detail et preuves dans
[`../docs/test-plan.md`](../docs/test-plan.md).

| Test | Attaque | Attendu | MITRE |
|------|---------|---------|-------|
| T2 | Reutilisation d'un mot de passe admin local | Echec (LAPS) | T1078 |
| T3 | Compte Tier-0 sur un poste utilisateur | Refuse (tiering) | T1078 |
| T4 | Password spraying | Aucun compromis + verrouillage | T1110.003 |
| T5 | Ajout d'un compte a Domain Admins | Detecte (niv.12) | T1098 |
| T6 | Rebond DMZ -> interne | Bloque par OPNsense | TA0008 |
