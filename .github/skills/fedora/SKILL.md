# Fedora Skill

Privilégier :
- dnf ;
- systemd ;
- NetworkManager/nmcli ;
- firewalld ;
- SELinux ;
- Podman.

Avant modification :
- vérifier version Fedora ;
- vérifier systemd ;
- vérifier SELinux ;
- vérifier NetworkManager ;
- vérifier le gestionnaire de paquets.

Ne pas désactiver SELinux pour contourner un problème.

Dans ce dépôt, toute modification d'une stack Podman doit aussi maintenir à
jour l'inventaire des ports dans `podman/README.md`.
