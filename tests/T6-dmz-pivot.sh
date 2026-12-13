#!/bin/bash
# Test T6 - Rebond depuis la DMZ  (TA0008 Lateral Movement)
# A lancer sur le serveur web expose (10.10.40.10). Tente de joindre
# l'interne : OPNsense doit tout bloquer, Wazuh lever l'alerte 87702.

DC=10.10.10.10
CLIENT=10.10.20.101

echo "=== Depuis la DMZ vers le controleur de domaine ==="
for p in 53 88 135 139 389 445 464 636 3389 5985; do
    timeout 2 bash -c "echo > /dev/tcp/$DC/$p" 2>/dev/null \
        && echo "DC port $p : OUVERT" || echo "DC port $p : BLOQUE"
done

echo "=== Depuis la DMZ vers un poste utilisateur ==="
for p in 445 3389; do
    timeout 2 bash -c "echo > /dev/tcp/$CLIENT/$p" 2>/dev/null \
        && echo "CLIENT port $p : OUVERT" || echo "CLIENT port $p : BLOQUE"
done

echo "=== Ping ==="
ping -c 3 $DC

# Resultat attendu : toutes les lignes "BLOQUE", 100% de pertes au ping.
# Wazuh correle les blocages en une alerte 87702 (niveau 10).
