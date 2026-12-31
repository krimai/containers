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
