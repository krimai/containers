# Stacks Podman

Les stacks de ce répertoire ciblent Podman rootless. Les données persistantes
sont généralement stockées sous `/home/svc-podman/containers/data`.
Tous les services définissent le fuseau horaire `America/Montreal`.
Le panorama des stacks Docker et Podman est dans le
[README racine](../README.md).

Hors Wazuh, les plafonds `mem_limit` totalisent 7 GiB pour un hôte de 8 GiB,
laissant environ 1 GiB à l'hôte. Ce sont des plafonds par conteneur, pas un
quota global : surveiller l'utilisation réelle et les redémarrages mémoire.
Wazuh n'est pas inclus dans ce budget et ne doit pas tourner avec les autres
stacks avant son retrait.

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

Wazuh publie son Syslog UDP sur le port hôte `5514` vers le port conteneur
`514`, car un processus rootless ne peut généralement pas publier le port
privilégié `514`. Les clients Syslog concernés doivent utiliser `5514`.

La stack Wazuh nécessite aussi les certificats attendus dans
`/home/svc-podman/containers/data/wazuh/certs`.

Home Assistant et qBittorrent conservent le réseau hôte pour préserver leurs
comportements réseau ; la découverte locale peut dépendre de l'hôte Podman et
ne pas fonctionner sous WSL.

Toutes les stacks utilisent maintenant le fichier `compose.yml`. Les valeurs
de ports sont surchargées par des variables du `.env`; certaines stacks
nécessitent également `PODMAN_UID` et `PODMAN_GID`. Les fichiers Compose ont
été validés, mais aucun conteneur n'a été déployé.
