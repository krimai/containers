# Ansible Skill

Workflow :
1. identifier les hosts ;
2. collecter les facts ;
3. chercher un rôle existant ;
4. choisir un module natif ;
5. créer/modifier defaults ;
6. créer tasks ;
7. ajouter handlers si nécessaire ;
8. lint ;
9. syntax-check ;
10. check-mode ;
11. exécuter ;
12. vérifier l'état final.

Privilégier une architecture par rôles.

Dans ce dépôt, toute modification d'une stack Podman doit aussi maintenir à
jour l'inventaire des ports dans `podman/README.md`.
