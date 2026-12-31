# Stacks Podman

Les stacks de ce répertoire ciblent Podman rootless. Les données persistantes
sont généralement stockées sous `/home/svc-podman/containers/data`.
Tous les services définissent le fuseau horaire `America/Montreal`.
Le panorama des stacks Docker et Podman est dans le
[README racine](../README.md).

Les plafonds `mem_limit` des services de ce répertoire, Vault compris,
totalisent 7,5 GiB pour un hôte de 8 GiB. La marge théorique restante pour
l'hôte est donc d'environ 512 MiB, ce qui est faible. Ce sont des plafonds par
conteneur, pas un quota global : surveiller l'utilisation réelle, les OOM et
les redémarrages. Si les services approchent simultanément leurs plafonds,
réduire leur mémoire ou augmenter la RAM de l'hôte.

### Vault

La stack `vault/` est un nœud unique Vault avec stockage intégré Raft
persistant. L'image officielle `docker.io/hashicorp/vault:2.2.3` charge sa
configuration depuis `VAULT_LOCAL_CONFIG` (JSON pris en charge par l'image) ;
aucun fichier HCL séparé ni secret n'est requis dans le dépôt. Le listener
conteneur `8200` est en HTTP et `api_addr` annonce
`https://vault.lab.krimai.synology.me`. Le reverse proxy Synology doit envoyer
les requêtes vers `podman01.lab.krimai.synology.me:5555`.

TLS est terminé uniquement au reverse proxy : le segment reverse proxy →
Vault est en HTTP sans chiffrement. N'exposer le port `5555` qu'au reverse
proxy sur un réseau de confiance et filtrer les accès directs par pare-feu.
Ne pas considérer le listener backend comme une liaison TLS.

Avant le premier démarrage, créer les répertoires `config`, `data` et
`backups` sous `/home/svc-podman/containers/data/vault/`, avec propriétaire
`315600006:315600006` et accès privé (mode `0700`), puis vérifier qu'ils sont
accessibles en lecture/écriture par cette identité rootless. Vault écrit son
`local.json` généré dans `config`.
Les volumes ont un label SELinux privé (`:Z`). Le `.env.example` documente
les identifiants et le port ; le `.env` local contient les valeurs par défaut
sans secret et peut être adapté sur l'hôte.

Initialiser Vault une seule fois après le démarrage, via l'URL publique ou la
CLI configurée avec `VAULT_ADDR=https://vault.lab.krimai.synology.me`.
Utiliser le scellement Shamir par défaut (par exemple 5 parts, seuil 3),
distribuer et conserver les parts séparément et hors de l'hôte, et protéger le
token initial/root comme un secret. Ne jamais placer ces valeurs dans Git.
Après chaque redémarrage, le nœud reste scellé jusqu'à la saisie du seuil de
parts avec `vault operator unseal` (sauf configuration ultérieure d'un
auto-unseal).

Pour sauvegarder Raft, créer périodiquement un snapshot avec
`vault operator raft snapshot save /vault/backups/<date>.snap`, puis copier ce
fichier vers un emplacement distinct, chiffré et protégé ; le snapshot contient
des données sensibles et un exemplaire sur le même hôte/disque n'est pas une
sauvegarde suffisante. Tester périodiquement la restauration selon la
procédure Vault et préserver séparément les parts Shamir nécessaires.

### Semaphore UI et PostgreSQL

La stack `semaphoreui/` utilise l'image `postgres:19-alpine`. Depuis PostgreSQL
18, l'image officielle range les données dans un sous-répertoire versionné sous
`/var/lib/postgresql` ; le bind mount doit donc cibler ce répertoire parent,
pas `/var/lib/postgresql/data`. L'image Alpine utilise l'utilisateur
`postgres` avec l'UID/GID `70`, repris dans le mapping rootless `keep-id`.
Le répertoire hôte est `/home/svc-podman/containers/data/semaphore/postgres`
et le montage utilise le label SELinux privé `:Z`.

Le port hôte de l'interface Semaphore est `5500` ; PostgreSQL utilise `5433`.
Un changement de version majeure PostgreSQL nécessite une migration des données
et ne se fait pas en changeant uniquement le tag de l'image.

Avant validation ou déploiement, dans le shell de l'utilisateur Podman :

```sh
export PODMAN_SOCKET="${XDG_RUNTIME_DIR}/podman/podman.sock"
```

Chaque stack a son propre `.env`, qui regroupe les ports et les variables
propres aux conteneurs. Les stacks utilisant `PODMAN_UID` et `PODMAN_GID` sont
configurées avec les identifiants de `svc-podman` (`315600006`) ; vérifier avec
`id -u` et `id -g` sur l'hôte cible et adapter si l'identité change.

Pour les stacks qui le montent, le socket API rootless doit être disponible à
`PODMAN_SOCKET` (par exemple via `podman.socket` si systemd utilisateur est
disponible). Ces stacks donnent au conteneur l'accès à l'API Podman, qui permet
de contrôler les conteneurs de l'utilisateur.

Les nouveaux fichiers `.env` sont ignorés par Git. Dix `.env` étaient déjà
suivis par Git avant cette uniformisation ; ils restent suivis et ne doivent
contenir aucun secret. Les secrets requis laissés vides doivent être complétés
localement avant validation ou déploiement.

Lancer les commandes depuis le répertoire de la stack afin que son fichier
`.env` soit chargé :

```sh
cd podman/<stack>
podman-compose -f compose.yml config
# Après validation :
podman-compose -f compose.yml up -d
```

Home Assistant et qBittorrent conservent le réseau hôte pour préserver leurs
comportements réseau ; la découverte locale peut dépendre de l'hôte Podman et
ne pas fonctionner sous WSL.

Toutes les stacks utilisent maintenant le fichier `compose.yml`. Les valeurs
de ports sont surchargées par des variables du `.env`; certaines stacks
nécessitent également `PODMAN_UID` et `PODMAN_GID`. Valider chaque stack avec
`podman-compose -f compose.yml config` avant le déploiement. Aucun conteneur
n'a été déployé dans le cadre de ce dépôt.

### Ports utilisés

Les ports ci-dessous sont les ports hôtes configurés dans les `.env` actuels.
La notation `hôte → conteneur` indique le port publié par Compose et le port
écouté dans le conteneur. Ces valeurs peuvent être modifiées dans le `.env` de
chaque stack.

| Stack | Ports hôte → conteneur |
| --- | --- |
| DEV / Calibre | `8080 → 8080`, `8181 → 8181`, `8081 → 8081` |
| DEV / Calibre-Web | `8083 → 8083` |
| DEV / Kapowarr | `5656 → 5656` |
| DEV / Lidarr | `8686 → 8686` |
| DEV / LiveBook | `8590 → 8080`, `8591 → 8591` |
| DEV / Obsidian | `3000 → 3000`, `3001 → 3001` |
| DEV / Prowlarr | `9696 → 9696` |
| DEV / qBittorrent | WebUI `9865` (réseau hôte) |
| DEV / Radarr | `7878 → 7878` |
| DEV / Sonarr | `8989 → 8989` |
| DEV / TinyMediaManager | `5900 → 5900` (VNC), `4000 → 4000` (Web) |
| Dozzle | `2892 → 8080` |
| IT Tools | `5545 → 80` |
| Jackett | `9117 → 9117` |
| Kavita / Komf | `5471 → 5000`, `8085 → 8085` |
| MeTube | `5992 → 8081` |
| MySpeed | `5216 → 5216` |
| Networking Toolbox | `8888 → 3000` |
| OmniTools | `8678 → 80` |
| SearXNG | `5148 → 8080` |
| Semaphore PostgreSQL | `5433 → 5432` |
| Semaphore UI | `5500 → 3000` |
| Speedtest | `8004 → 3000` |
| Speedtest Tracker | `8080 → 80` |
| Uptime Kuma | `3444 → 3001` |
| Vault | `5555 → 8200` |
| Wallos | `3500 → 80` |

Home Assistant utilise aussi le réseau hôte et n'a pas de publication de port
Compose ; son interface utilise le port HTTP par défaut `8123`.
qBittorrent est en réseau hôte également ; seul son port WebUI `9865` est
configuré dans Compose.

Attention aux ports hôtes en doublon si les stacks concernées sont lancées
simultanément : `8080` entre Speedtest Tracker et DEV / Calibre. Modifier l'un
des ports dans le `.env` correspondant avant de démarrer les deux stacks.
