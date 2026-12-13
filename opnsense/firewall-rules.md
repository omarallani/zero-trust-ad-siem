# OPNsense - Matrice de flux (default-deny)

Politique : **tout est refuse par defaut**, chaque flux autorise est explicite.
Chaque regle de blocage est journalisee (`Log`) et envoyee en syslog a Wazuh.

## OPT1 - USR (postes utilisateurs, 10.10.20.0/24)

| # | Action | Source | Destination | Port | But |
|---|--------|--------|-------------|------|-----|
| 1 | Pass  | USR net | `H_DC`    | `P_AD`    | Authentification au domaine |
| 2 | Pass  | USR net | `H_WEB`   | `P_WEB`   | Acces au site vitrine DMZ |
| 3 | Pass  | USR net | `H_WAZUH` | `P_WAZUH` | Remontee agent Wazuh |
| 4 | Pass  | USR net | `!RFC1918`| `P_WEB`   | Navigation Internet (HTTP/S) |
| 5 | Block | USR net | any       | any       | Deny-all explicite + log |

## OPT2 - ADM (administration + SIEM, 10.10.30.0/24)

| # | Action | Source | Destination | Port | But |
|---|--------|--------|-------------|------|-----|
| 1 | Pass  | ADM net | any | any | Poste d'admin (PAW) + serveur Wazuh |

> Note : segment de confiance (PAW + SIEM). En production on restreindrait
> davantage ; ici l'enjeu est que l'administration parte d'un segment dedie.

## OPT3 - DMZ (serveur web expose, 10.10.40.0/24)

| # | Action | Source | Destination | Port | But |
|---|--------|--------|-------------|------|-----|
| 1 | Pass  | DMZ net | `H_WAZUH` | `P_WAZUH` | Remontee agent Wazuh |
| 2 | Block | DMZ net | `RFC1918` | any | **Interdit le rebond vers l'interne** (test T6) |
| 3 | Block | DMZ net | any | any | Deny-all explicite + log |

## LAN - SRV (serveurs, 10.10.10.0/24)

Regles par defaut conservees ; le DC initie DNS/NTP sortant vers le WAN.

---

Le test **T6** valide la ligne DMZ #2 : depuis le serveur web expose, toute
tentative vers l'interne (SMB, LDAP, Kerberos, RDP, WinRM, ping) est bloquee
et correlee par Wazuh (regle 87702, niveau 10).

## Captures

La vue unifiée des règles (toutes interfaces), politique default-deny :

![Règles du pare-feu OPNsense](../docs/screenshots/opnsense-firewall-rules.png)

### IDS Suricata

Suricata tourne dans OPNsense en mode IDS (PCAP) sur les interfaces USR (OPT1) et WAN ; ses alertes partent vers syslog :

![Configuration Suricata](../docs/screenshots/opnsense-suricata-settings.png)
