# Containers

Ce dépôt regroupe des stacks Compose pour le homelab :

- `docker/` : stacks Docker destinées principalement au Synology et à Portainer ;
- `podman/` : variantes destinées à Podman rootless sur un hôte Linux.

Les variantes Podman, leurs variables d'environnement et leurs limites sont
détaillées dans [podman/README.md](./podman/README.md). La documentation de la
stack Wazuh Docker se trouve dans
[docker/wazuh/README.md](./docker/wazuh/README.md).

## Organisation

```text
containers/
├── docker/
│   └── <stack>/docker-compose.yml
├── podman/
│   ├── README.md
│   ├── <stack>/
│   │   ├── compose.yml
│   │   └── .env
│   └── DEV/
│       └── <stack>/
│           ├── compose.yml
│           └── .env
└── README.md
```

Les fichiers Compose se trouvent sous `docker/<stack>/`, `podman/<stack>/` et
`podman/DEV/<stack>/`.
Pour afficher les stacks disponibles :

```sh
find docker -mindepth 2 -maxdepth 2 -name docker-compose.yml -print | sort
find podman -mindepth 2 -maxdepth 3 -name compose.yml -print | sort
```

Le Compose Docker de Portainer est vide. Le dossier
`docker/nginx-proxy-manager.hold/` est conservé en attente et n'a pas
d'équivalent Podman.

## Cibles et données persistantes

| Moteur | Cible | Racine des montages de données |
|---|---|---|
| Docker | Synology / Portainer | `/volume1/docker/` |
| Podman rootless | Hôte Podman | `/home/svc-podman/containers/data/` |

Les chemins et certaines options réseau diffèrent entre les deux variantes.
Ne pas déployer une stack sur un moteur ou un hôte sans vérifier ses volumes,
ports, permissions et dépendances.

### Particularités Podman rootless

- Wazuh n'a actuellement pas d'équivalent Podman dans ce dépôt ; sa
  documentation et ses ports concernent la stack Docker.
- Home Assistant et qBittorrent conservent le réseau hôte ; la découverte
  locale peut être limitée selon l'hôte Podman, notamment sous WSL.
- L'inventaire des ports utilisés par les stacks Podman et les collisions
  possibles est détaillé dans
  [le README Podman](./podman/README.md#ports-utilisés).
- Les stacks qui montent l'API Podman nécessitent le socket rootless. L'accès à
  ce socket permet au conteneur de contrôler les conteneurs de l'utilisateur.

Voir [podman/README.md](./podman/README.md) avant de déployer ces stacks.

## Variables d'environnement et secrets

Chaque stack Podman dispose d'un `.env` local pour ses ports et les variables
propres aux conteneurs. Les nouveaux fichiers sont ignorés par Git. Dix `.env`
étaient déjà suivis par Git et le restent ; ne pas y ajouter de secrets.
Certaines stacks utilisent `PODMAN_UID` et `PODMAN_GID`, à vérifier avec
`id -u` et `id -g` sur l'hôte cible. Les secrets requis doivent être complétés
localement et ne jamais être ajoutés à un fichier suivi par le dépôt.

Certaines anciennes définitions sous `docker/` contiennent encore des valeurs
d'identification directement dans le Compose. Ne pas les recopier dans de
nouvelles stacks ; les retirer et renouveler les identifiants concernés avant
de publier ou partager ces configurations.

## Validation et déploiement

Valider la configuration depuis la racine du dépôt. Chaque commande s'exécute
dans le répertoire de la stack afin de charger son `.env` :

```sh
(cd docker/<stack> && docker compose -f docker-compose.yml config)
(cd podman/<stack> && podman-compose -f compose.yml config)
```

Après validation, déployer avec `docker compose up -d` ou
`podman-compose -f compose.yml up -d` dans le répertoire correspondant.

Vérifier également :

1. l'existence des chemins de données et les droits d'accès ;
2. l'absence de conflit sur les ports hôte ;
3. la disponibilité des certificats et des secrets nécessaires ;
4. l'état de santé réel des services après démarrage.
