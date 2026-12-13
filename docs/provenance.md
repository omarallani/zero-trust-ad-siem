# Provenance et integrite

Demarche "supply chain" appliquee a la construction du lab : savoir d'ou vient
chaque brique, et le prouver.

## Sources officielles et empreintes

Chaque ISO est telechargee depuis sa source officielle et son empreinte SHA256
est verifiee avant usage (fichiers `SHA256SUMS` conserves hors depot).

| Composant | Version figee | Source |
|-----------|---------------|--------|
| OPNsense | 26.7 | opnsense.org |
| Wazuh | 4.14.11 | wazuh.com |
| Windows Server | 2025 | Microsoft Eval Center |
| Windows 11 | 23H2 | Microsoft |
| Debian | 13 | debian.org |
| Ubuntu Server | 24.04.x | ubuntu.com |

## Bonnes pratiques retenues

- **Versions figees** : pas de "latest", chaque composant est epingle.
- **Secrets hors depot** : aucun mot de passe ni cle n'est commite
  (verifie en CI par gitleaks, voir `.github/workflows/security.yml`).
- **Scripts analyses** : shellcheck + PSScriptAnalyzer en CI.
- **Commits signes** recommandes (`git commit -S`).

## Limite assumee (a discuter a l'oral)

L'installation de Wazuh via `curl | bash` est pratique mais contestable du point
de vue supply chain. En production : verification de la signature GPG des paquets,
ou depot interne miroir, plutot qu'un script telecharge et execute a la volee.
