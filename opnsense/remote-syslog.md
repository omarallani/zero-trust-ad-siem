# OPNsense - Envoi des journaux vers Wazuh (syslog)

Le pare-feu devient une source du SIEM. Les evenements `filterlog` (blocages)
et `suricata` (IDS) sont pousses en syslog vers le serveur Wazuh.

## Configuration OPNsense

`System > Settings > Logging / targets`

| Champ | Valeur |
|-------|--------|
| Transport | UDP |
| Applications | `filter`, `suricata` |
| Hostname | 10.10.30.20 |
| Port | 514 |

## Cote Wazuh

Decodeur natif `pf` (format filterlog pfSense / OPNsense), regles 87701 / 87702.
Voir `../wazuh/ossec-remote-syslog.xml`.

Validation avec `wazuh-logtest` :

```
**Phase 3: Completed filtering (rules).
       Rule id: '87701'
       Level: '5'
       Description: 'pfSense firewall drop event'
       Groups: ['pfsense', 'firewall_block']
       Decoder: 'pf'
```
