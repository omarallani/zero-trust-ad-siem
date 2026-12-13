# Active Directory — Zero Trust

Mise en place du tiering et du durcissement (détail dans chaque script `.ps1`) :
OU par tier, comptes d'administration séparés, LAPS, GPO de durcissement,
restrictions d'ouverture de session par tier et politique de verrouillage.

Résultat vérifié : **Domain Admins** réduit à `Administrator` + `adm-t0-kbenali`,
politique de **verrouillage** active (10 essais / 15 min, découverte au test T4),
et les **OU rangées par tier** (Tier0/1/2, PAW, Utilisateurs, Groupes, Desactives) :

![Tiering AD, Domain Admins et verrouillage](../docs/screenshots/ad-tiering-domain-admins.png)
