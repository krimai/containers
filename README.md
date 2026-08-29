# Containers

Ce dépôt contient une collection de stacks Docker Compose destinées à être déployées sur un NAS Synology via Portainer ou Docker Compose.

Le but du repo est de centraliser les services utiles pour un homelab simple et maintenable : observabilité, outils réseau, gestion de conteneurs, media, sécurité et services internes.

## Structure du dépôt

```text
containers/
├── Makefile
├── README.md
├── .github/
├── stacks/
│   ├── adguard/
│   ├── dashy/
│   ├── dockhand/
│   ├── dozzle/
│   ├── gitea/
│   ├── homeassistant/
│   ├── homepage/
│   ├── ittools/
│   ├── jackett/
│   ├── kavita/
│   ├── metube/
│   ├── myspeed/
│   ├── networking-toolbox/
│   ├── nginx-proxy-manager.hold/
│   ├── omnitools/
│   ├── portainer/
│   ├── prowlarr/
│   ├── qbittorent/
│   ├── searxng/
│   ├── semaphoreui/
│   ├── speedtest/
│   ├── speedtesttracker/
│   ├── uptimekuma/
│   ├── vaultwarden/
│   ├── wallos/
│   ├── watchtower/
│   ├── wazuh/
│   └── youtubedl-material/
└── ...
```

## Vue d’ensemble des stacks

| Stack | Description | Accès principal | Notes |
|---|---|---:|---|
| AdGuard | Blocage DNS et contrôle du trafic | host network | `network_mode: host` |
| Dashy | Dashboard personnel | `http://NAS:1114` |  |
| Dockhand | Interface Docker simple | `http://NAS:3866` |  |
| Dozzle | Logs Docker temps réel | `http://NAS:2892` |  |
| Gitea | Forge Git autohébergée | `http://NAS:3030` | SSH sur `2222` |
| Home Assistant | Domotique | host network | Service de maison connectée |
| Homepage | Dashboard de services | `http://NAS:1113` |  |
| IT-Tools | Outils pour devs | `http://NAS:5545` |  |
| Jackett | Indexeurs torrents | `http://NAS:9117` |  |
| Kavita | Lecture de livres / manga / comics | `http://NAS:5471` | `komf` sur `8085` |
| MeTube | Téléchargement YouTube | `http://NAS:5992` |  |
| MySpeed | Test de vitesse internet | `http://NAS:5216` |  |
| Networking Toolbox | Outils réseau en web | `http://NAS:8888` |  |
| nginx-proxy-manager.hold | Proxy inverse / TLS | `http://NAS:81` et `https://NAS:8443` | Dossier conservé en attente |
| OmniTools | Outils utiles | `http://NAS:8678` |  |
| Portainer | Gestion de conteneurs | hors repo | Dossier présent mais vide |
| Prowlarr | Gestion indexeurs | `http://NAS:9696` |  |
| qBittorrent | Client torrent | `http://NAS:9865` | Ports torrent `6881` |
| SearXNG | Moteur de recherche privé | `http://NAS:5147` |  |
| Semaphore UI | Interface Ansible / CI | `http://NAS:3000` | Base Postgres locale |
| Speedtest | Test de vitesse réseau | `http://NAS:8004` |  |
| Speedtest Tracker | Suivi de vitesse | `http://NAS:8080` |  |
| Uptime Kuma | Monitoring | `http://NAS:3444` |  |
| Vaultwarden | Mots de passe Bitwarden | `http://NAS:4080` |  |
| Wallos | Suivi des abonnements | `http://NAS:3500` |  |
| Watchtower | Mises à jour automatiques | `http://NAS:8081` |  |
| Wazuh | SIEM / sécurité / monitoring | `https://NAS:8443` | Stack plus complète |
| YouTubeDL-Material | Téléchargements médias | `http://NAS:8998` |  |

## Services actifs et ports observés

Les stacks sont configurées avec les ports suivants dans le dépôt :

- `1113:3000` — Homepage
- `1114:8080` — Dashy
- `2892:8080` — Dozzle
- `3030:3000` + `2222:22` — Gitea
- `3866:3000` — Dockhand
- `5147:8080` — SearXNG
- `5216:5216` — MySpeed
- `5471:5000` — Kavita
- `5545:80` — IT-Tools
- `5992:8081` — MeTube
- `6881:6881` + `6881:6881/udp` + `9865:9865` — qBittorrent
- `8004:3000` — Speedtest
- `8080:80` — Speedtest Tracker
- `8081:8080` — Watchtower
- `8678:80` — OmniTools
- `8888:3000` — Networking Toolbox
- `9117:9117` — Jackett
- `9696:9696` — Prowlarr
- `3444:3001` — Uptime Kuma
- `3500:80/tcp` — Wallos
- `4080:4020` — Vaultwarden
- `8998:17442` — YouTubeDL-Material
- `9200:9200`, `1514:1514`, `1515:1515`, `514:514/udp`, `55000:55000`, `8443:5601` — Wazuh

> Certaines stacks utilisent `network_mode: host` ou des ports non standards ; il faut toujours vérifier les besoins réseau avant un déploiement sur un environnement différent.

## Prérequis

- NAS Synology avec Docker ou Portainer installé
- Accès au dossier de données Docker sur le NAS, typiquement `/volume1/docker/`
- Un fuseau horaire cohérent (`America/Montreal` est utilisé dans les stacks)
- Un réseau de type LAN / homelab stable
- Les secrets sensibles doivent être gérés via variables d’environnement ou secrets externes

## Répertoires de données attendus

Les stacks utilisent généralement des montages du type :

```text
/volume1/docker/
├── adguard/
├── dashy/
├── dockhand/
├── dozzle/
├── gitea/
├── homepage/
├── ittools/
├── jackett/
├── kavita/
├── metube/
├── myspeed/
├── networking-toolbox/
├── omnitools/
├── prowlarr/
├── qbittorent/
├── searxng/
├── semaphore/
├── speedtest-tracker/
├── uptimekuma/
├── vaultwarden/
├── wallos/
├── watchtower/
├── wazuh/
└── youtubedl-material/
```

## Déploiement avec Portainer

### Méthode 1 : depuis le dépôt Git

1. Ouvrir Portainer
2. Aller dans `Stacks` > `Add stack`
3. Choisir `Repository`
4. Saisir l’URL du dépôt GitHub :
   `https://github.com/krimai/containers`
5. Sélectionner la branche `main`
6. Définir le chemin du compose :
   `stacks/<nom-du-stack>/docker-compose.yml`
7. Déployer le stack

### Méthode 2 : copier-coller directement

1. Ouvrir le fichier `docker-compose.yml` du bon stack
2. Dans Portainer, aller dans `Stacks` > `Add stack` > `Web editor`
3. Coller le contenu et lancer le déploiement

## Variables d’environnement communes

Les stacks utilisent des variables d’environnement standard, notamment :

| Variable | Exemple | Description |
|---|---|---|
| `TZ` | `America/Montreal` | Fuseau horaire |
| `PUID` | `1027` | UID Synology habituel |
| `PGID` | `100` | GID Synology habituel |
| `INDEXER_PASSWORD` | `${INDEXER_PASSWORD}` | Mot de passe Wazuh / indexer |
| `GITEA_SECRET_KEY` | `${GITEA_SECRET_KEY}` | Clé secrète Gitea |
| `SEMAPHORE_ADMIN_PASSWORD` | `${SEMAPHORE_ADMIN_PASSWORD}` | Mot de passe Semaphore |

> Les secrets ne doivent pas être stockés en clair dans le dépôt. Préférer des variables d’environnement ou un secret manager.

## Bonnes pratiques de sécurité

- Utiliser `no-new-privileges:true` lorsque c’est prévu dans les stacks
- Ne pas utiliser `latest` si une version explicite est possible
- Séparer les données des conteneurs dans des volumes persistants
- Limiter les ports exposés au strict nécessaire
- Vérifier les accès HTTP/HTTPS avant ouverture au monde extérieur
- Garder les dépendances et services exploités sous un réseau maîtrisé

## Notes importantes

- Le dossier `stacks/portainer/` existe, mais son `docker-compose.yml` est vide. Le service Portainer doit donc être provisionné en dehors de ce repo ou ajouté ensuite.
- Le dossier `stacks/nginx-proxy-manager.hold/` est conservé comme dossier hors service/archivé.
- Certaines stacks exposent des services sur `host network` ou des ports non standard : vérifier le réseau cible avant déploiement.
- Les stacks disposent de healthchecks et redémarrages pour la plupart des services, mais il faut toujours valider le comportement réel sur la cible.

## Validation recommandée

Avant un déploiement réel sur Synology, il est conseillé de vérifier :

1. Les ports n’entrent pas en conflit avec des services déjà présents
2. Les chemins `/volume1/docker/...` existent et sont accessibles
3. Les secrets nécessaires sont bien définis
4. Les services dépendants sont démarrés dans le bon ordre
5. Les ports web sont accessibles après démarrage du stack

## Commandes utiles

```bash
# Lister les stacks disponibles
find stacks -maxdepth 2 -name docker-compose.yml | sort

# Vérifier la syntaxe YAML
yamllint .

# Vérifier les fichiers Compose
docker compose -f stacks/<nom-du-stack>/docker-compose.yml config
```

---

Ce dépôt sert de base de configuration et de référence pour un environnement homelab Docker/Portainer, avec une logique de stabilité, de persistance et de sécurité adaptée à Synology DSM.
