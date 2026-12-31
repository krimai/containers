# Docker Skill

Workflow :
1. identifier le service ;
2. identifier l'hôte ;
3. inspecter image ;
4. inspecter volumes ;
5. inspecter réseau ;
6. inspecter ports ;
7. vérifier healthcheck ;
8. sauvegarder les données importantes ;
9. appliquer la modification ;
10. vérifier le service.

Ne jamais supprimer volume ou données sans validation explicite.

Dans ce dépôt, toute modification d'une stack Podman doit aussi maintenir à
jour l'inventaire des ports dans `podman/README.md`.
