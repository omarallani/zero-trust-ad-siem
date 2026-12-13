# Zero Trust sur Active Directory + SIEM

Lab que j'ai monté pour m'entraîner sur deux choses qui vont ensemble : appliquer une logique Zero Trust à un Active Directory, et brancher le tout sur un SIEM (Wazuh) pour vérifier que mes mesures se « voient » quand on attaque.

Le décor est une PME fictive, Novaris SAS, domaine `corp.novaris.internal`. Tout tourne dans un environnement de test isolé (VirtualBox) : les adresses, les comptes et les mots de passe ne servent qu'ici.

## L'idée de départ

Un AD « à plat » où tout le monde peut parler à tout le monde, ça se compromet vite. J'ai voulu partir dans l'autre sens :

- découper le réseau en zones (serveurs, utilisateurs, administration, DMZ) et tout fermer par défaut au pare-feu ;
- séparer les identités : comptes d'administration dédiés, poste d'admin à part (PAW), et un tiering T0/T1/T2 pour qu'un compte puissant ne se balade pas sur un poste utilisateur ;
- faire en sorte que les attaques classiques (réutilisation de mot de passe, élévation de privilèges, rebond depuis la DMZ) remontent dans un SIEM, datées et classées.

Je me suis appuyé sur NIST SP 800-207 et le modèle de maturité Zero Trust de la CISA, sans chercher à tout cocher — l'objectif était d'avoir une maquette cohérente et défendable à l'oral.

## Architecture

![Architecture du lab](docs/architecture.png)

Un pare-feu OPNsense sépare quatre segments. Chaque flux entre zones est filtré ; par défaut, rien ne passe.

| Segment | Interface | Réseau | Machines |
|---------|-----------|--------|----------|
| SRV | LAN  | 10.10.10.0/24 | Domain-Controller (Windows Server 2025) — 10.10.10.10 |
| USR | OPT1 | 10.10.20.0/24 | Client-PC (Windows 11) — 10.10.20.101 |
| ADM | OPT2 | 10.10.30.0/24 | Admin-PAW (Windows 11) — 10.10.30.10 · SIEM Wazuh (Ubuntu) — 10.10.30.20 |
| DMZ | OPT3 | 10.10.40.0/24 | Web-Server (Debian / nginx) — 10.10.40.10 |

Wazuh est le point de collecte : il reçoit les agents Windows et Linux, le syslog du pare-feu et les alertes Suricata.

## Contenu du dépôt

```
zero-trust-ad-siem/
├── active-directory/     Scripts PowerShell : OU/tiering, comptes admin, LAPS, GPO, verrouillage
├── opnsense/             Alias, matrice de flux (default-deny), syslog, règle Suricata
├── wazuh/                Bloc syslog ossec.conf + référence des règles de détection
├── tests/                Scripts des tests d'attaque T4 (spray) et T6 (rebond DMZ)
├── docs/                 Architecture, plan de tests et preuves, captures
├── docs/provenance.md    Provenance et intégrité (angle supply chain)
└── .github/workflows/    CI de sécurité : gitleaks, shellcheck, PSScriptAnalyzer
```

## Ce que j'ai mis en place

### Réseau — OPNsense
- Cinq interfaces (WAN + 4 segments), politique **default-deny**, règles inter-VLAN explicites — voir [`opnsense/firewall-rules.md`](opnsense/firewall-rules.md).
- **Suricata** activé comme IDS réseau, avec une règle de threat-intel que j'ai écrite moi-même — [`opnsense/suricata-lab-ids.rules`](opnsense/suricata-lab-ids.rules).
- Journaux du pare-feu envoyés à Wazuh en syslog (décodeur `pf` natif) — [`opnsense/remote-syslog.md`](opnsense/remote-syslog.md).

### Active Directory
- Découpage en OU et **tiering T0/T1/T2** : comptes d'admin séparés (`adm-t0-…`, `adm-t2-…`), poste d'administration dédié (PAW) — [`active-directory/`](active-directory/).
- **LAPS** pour les mots de passe administrateur local (un par poste, renouvelé après usage).
- GPO de durcissement (LLMNR off, SMB signing, NTLMv2, LSASS protégé, WDigest off…) et restrictions d'ouverture de session par tier.
- Nettoyage de l'état « avant » : un compte traînait dans Domain Admins, retiré et désactivé.

### Détection — Wazuh
- Agents sur le contrôleur de domaine, le PAW et le client ; collecte des Security logs Windows.
- Tableau de bord avec la ventilation **MITRE ATT&CK** et l'évolution des alertes par niveau.
- Règles déclenchées documentées dans [`wazuh/detection-rules-reference.md`](wazuh/detection-rules-reference.md).

## Les scénarios d'attaque et leur détection

J'ai joué quelques attaques et vérifié qu'elles produisaient bien une alerte dans le SIEM. Détail et preuves : [`docs/test-plan.md`](docs/test-plan.md).

| # | Attaque | Résultat | Détection |
|---|---------|----------|-----------|
| T2 | Réutilisation d'un mot de passe admin local | Échec (LAPS) | Événement 4625 |
| T3 | Compte Tier-0 sur un poste utilisateur | Refusé (tiering) | 4625 — statut 0xC000015B |
| T4 | Password spraying sur le domaine | Aucun compte compromis + verrouillage | Règles Wazuh 60122, 60204, 60115 |
| T5 | Ajout d'un compte à Domain Admins | Détecté immédiatement | Règle 60159 — niveau 12 |
| T6 | Rebond depuis la DMZ vers le LAN | Bloqué par OPNsense | Règle 87702 — niveau 10 |

Un petit détail qui m'a servi de leçon : au test T4, le compte visé ne se verrouillait pas. En regardant de plus près, la politique de verrouillage n'avait jamais été activée sur le domaine (par défaut Windows ne verrouille pas). Je l'ai corrigée (10 essais / 15 min), rejoué le test, et obtenu l'événement de verrouillage. Trouvé, compris, corrigé — c'est ce genre d'écart que je voulais voir ressortir.

## Quelques captures

### Réseau et segmentation (OPNsense)

La matrice de flux : politique **default-deny**, chaque flux inter-segment est explicite et journalisé (USR → DC pour l'AD, DMZ bloquée vers l'interne, etc.) :

![Règles du pare-feu OPNsense](docs/screenshots/opnsense-firewall-rules.png)

Les alias d'hôtes et de ports qui rendent les règles lisibles (`H_DC`, `H_WAZUH`, `P_AD`…) :

![Alias OPNsense](docs/screenshots/opnsense-aliases.png)

L'IDS Suricata, activé en mode PCAP sur les interfaces USR (OPT1) et WAN, alertes vers syslog :

![Configuration Suricata](docs/screenshots/opnsense-suricata-settings.png)

### Active Directory (Zero Trust)

L'état après durcissement : **Domain Admins** réduit à `Administrator` + `adm-t0-kbenali`, la politique de verrouillage activée (10 essais / 15 min, corrigée au test T4), et les **OU par tier** (Tier0/1/2, PAW, Utilisateurs, Groupes, Desactives) :

![Tiering AD, Domain Admins et verrouillage](docs/screenshots/ad-tiering-domain-admins.png)

### Collecte (Wazuh)

Les agents remontent au SIEM depuis chaque segment — ici le poste d'administration (ADMIN-PAW, segment ADM) et le contrôleur de domaine (DOMAIN-CTRL, segment SRV), tous deux actifs, à côté du syslog du pare-feu :

![Agents Wazuh connectés](docs/screenshots/wazuh-agents-connectes.png)

### Détection (Wazuh / Suricata)

Le tableau de bord Threat Hunting de Wazuh — ventilation MITRE ATT&CK et répartition par agent :

![Tableau de bord Wazuh](docs/screenshots/wazuh-dashboard-mitre.png)

Les attaques retrouvées dans le SIEM, avec leur règle et leur niveau — T4 (échecs répétés puis verrouillage) et T6 (blocages du pare-feu) :

![Attaques détectées dans Wazuh](docs/screenshots/wazuh-attaques-detectees.png)

L'ajout d'un compte à Domain Admins (T5), remonté en règle 60159, niveau 12 :

![Ajout à Domain Admins détecté](docs/screenshots/wazuh-t5-domain-admins.png)

Et l'IDS Suricata, qui lève une alerte sur le trafic vers l'IP marquée grâce à ma règle personnalisée :

![Alertes Suricata](docs/screenshots/suricata-alertes.png)

## Provenance et supply chain

Versions figées, empreintes SHA256 vérifiées, secrets hors dépôt, scripts analysés en CI. Détail dans [`docs/provenance.md`](docs/provenance.md).

## Limites et suites

C'est une maquette, pas une prod. Ce que je ferais ensuite, et dont je peux parler :

- Remonter Suricata dans Wazuh proprement : son format syslog n'a pas de décodeur natif côté Wazuh, la bonne approche est l'intégration via `eve.json` (agent) ou un décodeur/règle sur-mesure.
- MFA / SSO sur les identités, l'étape logique au-dessus du tiering.
- Côté supply chain : vérification des signatures GPG des paquets et un miroir interne plutôt qu'un `curl | bash`.

## Stack

VirtualBox · OPNsense 26.7 · Windows Server 2025 (AD DS, LAPS, GPO) · Windows 11 · Debian 13 / nginx · Ubuntu · Wazuh 4.14 · Suricata.

---

Lab personnel — Omar Allani. Environnement de test isolé ; aucune donnée réelle.
