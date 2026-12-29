# Stacks Podman

Les stacks de ce répertoire ciblent Podman rootless. Leurs volumes persistants
sont sous `/home/svc-podman/container-data`.
Le panorama des stacks Docker et Podman est dans le
[README racine](../README.md).

Avant validation ou déploiement, dans le shell de l'utilisateur Podman :

```sh
export PODMAN_SOCKET="${XDG_RUNTIME_DIR}/podman/podman.sock"
```

Pour chaque stack avec un `.env.example`, créer un `.env` local à partir du
modèle et renseigner les champs requis. Les modèles des stacks qui utilisent
`PODMAN_UID` et `PODMAN_GID` contiennent les identifiants de `svc-podman`
(`315600006`) ; vérifier avec `id -u` et `id -g` sur l'hôte cible et adapter si
l'identité change.

Pour les stacks qui le montent, le socket API rootless doit être disponible à
`PODMAN_SOCKET` (par exemple via `podman.socket` si systemd utilisateur est
disponible). Ces stacks donnent au conteneur l'accès à l'API Podman, qui permet
de contrôler les conteneurs de l'utilisateur.

Les fichiers `.env` sont ignorés par Git. Ne pas déployer avec des valeurs
vides ou d'exemple. Une stack peut combiner les secrets et les identifiants
Podman dans le même `.env`.

Lancer les commandes depuis le répertoire de la stack afin que son fichier
`.env` soit chargé :

```sh
cd podman/<stack>
podman-compose -f compose.yml config
# Après validation :
podman-compose -f compose.yml up -d
```

Les ports hôte AdGuard DNS et Wazuh UDP sont décalés respectivement vers
`5353` et `5514`, car un processus rootless ne peut généralement pas publier
les ports privilégiés `53` et `514`. Les clients concernés doivent être
configurés en conséquence.

La stack Wazuh nécessite aussi les certificats attendus dans
`/home/svc-podman/container-data/wazuh/certs`.

Home Assistant et qBittorrent conservent le réseau hôte pour préserver leurs
comportements réseau ; la découverte locale peut dépendre de l'hôte Podman et
ne pas fonctionner sous WSL.

La stack `nginx-proxy-manager.hold` n'est pas convertie. La source Docker de
Portainer est vide et ne fournit donc pas de configuration à convertir.
Les fichiers Compose ont été validés, mais aucun conteneur n'a été déployé.
