# Homelab Skill

## Objectif
Comprendre l'architecture du homelab avant toute modification.

## Topologie logique
Windows
→ VS Code
→ WSL2 Fedora
→ Ansible / Git / Bash / AWK / Podman / libvirt
→ Synology DS1515+ / autres hôtes

Routeur :
Synology RT6600ax

NAS :
Synology DS1515+
DSM 7+
Docker/Container Manager

## Règle de localisation
Toujours déterminer où une commande doit être exécutée :
- Windows ;
- WSL Fedora ;
- Synology ;
- VM ;
- conteneur.

Ne jamais exécuter une commande Docker sur WSL si le conteneur appartient au Synology.
