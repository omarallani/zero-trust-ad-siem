# OPNsense - Alias

Les alias regroupent hotes et ports pour ecrire des regles lisibles et
maintenables. Ils sont references par les regles de filtrage (`firewall-rules.md`).

## Interfaces

| Interface | Role | Segment | Adresse |
|-----------|------|---------|---------|
| em0 | WAN | Internet (NAT) | DHCP (10.0.2.15) |
| em1 | LAN  | SRV 10.10.10.0/24 | 10.10.10.254 |
| em2 | OPT1 | USR 10.10.20.0/24 | 10.10.20.254 |
| em3 | OPT2 | ADM 10.10.30.0/24 | 10.10.30.254 |
| em4 | OPT3 | DMZ 10.10.40.0/24 | 10.10.40.254 |

## Hotes

| Alias | Valeur | Description |
|-------|--------|-------------|
| `H_DC`    | 10.10.10.10 | Controleur de domaine |
| `H_WAZUH` | 10.10.30.20 | SIEM Wazuh |
| `H_WEB`   | 10.10.40.10 | Serveur web DMZ |

## Ports

| Alias | Ports | Usage |
|-------|-------|-------|
| `P_AD`    | 53, 88, 123, 135, 389, 445, 464, 636, 3268, 3269, 49152:65535 | DNS, Kerberos, NTP, RPC, LDAP(S), SMB, GC, ports dynamiques |
| `P_WAZUH` | 1514, 1515 | Agent Wazuh (events + enrolment) |
| `P_WEB`   | 80, 443 | HTTP / HTTPS |
| `RFC1918` | 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 | Reseaux prives (pour distinguer interne / Internet) |

## Capture

![Alias OPNsense](../docs/screenshots/opnsense-aliases.png)
