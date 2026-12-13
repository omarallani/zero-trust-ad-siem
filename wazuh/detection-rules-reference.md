# Wazuh - Regles declenchees par les tests

Wazuh correle les evenements bruts (events Windows, syslog pare-feu) en alertes
classees et horodatees. Les regles ci-dessous sont **natives** (ruleset Wazuh) ;
elles n'ont pas eu besoin d'etre ecrites, seulement activees par les bonnes sources.

## Sources de collecte

| Source | Transport | Decodeur |
|--------|-----------|----------|
| Agent Windows (DC, PAW, CLIENT-PC) | 1514/tcp | eventchannel (Security) |
| OPNsense (filterlog) | 514/udp syslog | `pf` |
| Suricata (OPNsense) | 514/udp syslog | voir "Limites" |

## Regles observees

| Regle | Niveau | Description | Test |
|-------|--------|-------------|------|
| 60122 | 5  | Logon failure - bad password (event 4625) | T4 |
| 60204 | 10 | Multiple Windows logon failures (rafale) | T4 |
| 60115 | 9  | User account locked out | T4 |
| 60133 | 5  | User account unlocked | T4 |
| 60159 | 12 | Domain Admins group changed (event 4728/4729) | T5 |
| 87701 | 5  | pfSense firewall drop event | T6 |
| 87702 | 10 | Multiple pfSense firewall blocks from same source | T6 |

## Correspondance MITRE ATT&CK

| Technique | ID | Test |
|-----------|----|----|
| Brute Force: Password Spraying | T1110.003 | T4 |
| Account Manipulation | T1098 | T5 |
| Valid Accounts | T1078 | T2 / T3 |
| Lateral Movement (pivot DMZ) | TA0008 | T6 |

## Limites - integration Suricata -> Wazuh

Le format syslog de Suricata sous OPNsense n'a **pas** de decodeur natif cote
Wazuh (le support Suricata de Wazuh attend le format `eve.json` lu par un agent
local). L'IDS fonctionne et alerte (preuve dans l'onglet Alerts d'OPNsense) ;
la remontee propre dans Wazuh se ferait via :
- integration `eve.json` par un agent sur un collecteur, ou
- un decodeur/regle Wazuh sur-mesure pour le format syslog Suricata, ou
- une regle derivee de Sigma.

## Captures

Les agents connectés (collecte multi-segments : poste d'admin + contrôleur de domaine) :

![Agents Wazuh connectés](../docs/screenshots/wazuh-agents-connectes.png)

Le tableau de bord avec la ventilation MITRE ATT&CK :

![Tableau de bord MITRE](../docs/screenshots/wazuh-dashboard-mitre.png)

Les attaques retrouvées dans le SIEM (T4 échecs + verrouillage, T6 blocages pare-feu) :

![Attaques détectées](../docs/screenshots/wazuh-attaques-detectees.png)

L'ajout d'un compte à Domain Admins (T5), règle 60159 niveau 12 :

![T5 Domain Admins](../docs/screenshots/wazuh-t5-domain-admins.png)

L'alerte Suricata sur la règle de threat-intel personnalisée :

![Alertes Suricata](../docs/screenshots/suricata-alertes.png)
