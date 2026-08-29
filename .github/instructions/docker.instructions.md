# Instructions Docker / Synology

Docker est utilisé principalement sur le Synology DS1515+.

Avant toute modification :
- identifier le conteneur ;
- vérifier l'image ;
- vérifier volumes ;
- vérifier réseau ;
- vérifier ports ;
- vérifier UID/GID ;
- vérifier dépendances ;
- vérifier backup.

Éviter :
- `privileged: true` sans justification ;
- `network_mode: host` sans justification ;
- secrets dans Compose/Dockerfile ;
- `latest` lorsqu'une version explicite est possible.

Privilégier Compose/Container Manager et les mécanismes DSM lorsque disponibles.
