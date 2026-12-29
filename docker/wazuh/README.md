# Wazuh

> Plateforme open-source de sécurité unifiée : détection d'intrusion, monitoring d'intégrité, conformité (PCI-DSS, HIPAA, GDPR) et corrélation d'événements (SIEM/XDR).

[![Docker](https://img.shields.io/badge/docker-wazuh-blue?logo=docker)](https://hub.docker.com/u/wazuh)
[![Docs](https://img.shields.io/badge/docs-documentation.wazuh.com-blue)](https://documentation.wazuh.com/current/deployment-options/docker/index.html)

---

## Architecture

Cette stack déploie un nœud unique composé de 3 conteneurs :

```
┌─────────────────────────────────────────────────┐
│                  wazuh.dashboard                │
│         Interface web HTTPS → port 8443         │
└───────────────────┬─────────────────────────────┘
                    │ depends_on (healthy)
          ┌─────────┴──────────┐
          │                    │
  wazuh.manager        wazuh.indexer
  Moteur de détection  Base de données
  + API REST           (OpenSearch)
  ports: 1514, 1515    port: 9200
         514/udp
         55000 (API)
```

| Conteneur | Image | Rôle | RAM |
|---|---|---|---|
| `Wazuh-Indexer` | `wazuh/wazuh-indexer` | Stockage & recherche des alertes (OpenSearch) | 4 Go |
| `Wazuh-Manager` | `wazuh/wazuh-manager` | Analyse, règles de détection, API REST | 2 Go |
| `Wazuh-Dashboard` | `wazuh/wazuh-dashboard` | Interface web de visualisation | 1 Go |

## Ports exposés

| Port | Protocole | Usage |
|---|---|---|
| `8443` | HTTPS | Dashboard web |
| `1514` | TCP | Réception des événements agents |
| `1515` | TCP | Enregistrement des agents |
| `514` | UDP | Syslog (appareils réseau, etc.) |
| `55000` | HTTPS | API REST Wazuh |
| `9200` | HTTPS | API OpenSearch (interne, exposé optionnel) |

### Variante Podman rootless

La stack équivalente se trouve dans `podman/wazuh/compose.yml`. Les ports
Dashboard, agents et API restent identiques. Pour Syslog UDP, le port hôte est
`5514`, redirigé vers le port conteneur `514` : les équipements Syslog doivent
donc viser le port `5514`. Ce décalage évite de publier un port privilégié
depuis un conteneur rootless.

Les certificats Podman doivent être placés dans
`/home/svc-podman/container-data/wazuh/certs/`. Le modèle d'environnement est
`podman/wazuh/.env.example`; les mots de passe doivent être renseignés dans un
`.env` local, ignoré par Git. La documentation générale Podman est dans
[`podman/README.md`](../../podman/README.md).

---

## Prérequis avant déploiement

### 1. Paramètre système `vm.max_map_count`

OpenSearch (Indexer) requiert une valeur élevée. Sur le Synology, ajouter dans `/etc/sysctl.conf` :

```
vm.max_map_count=262144
```

Appliquer sans redémarrer :

```bash
sudo sysctl -p
```

> [!WARNING]
> Cette modification est perdue au redémarrage du NAS. La persister via un script de démarrage dans le **Gestionnaire des tâches** (tâche déclenchée au démarrage).

La stack Podman a aussi besoin de cette valeur sur son hôte. Vérifier la
configuration effective avec `sysctl -n vm.max_map_count`; la méthode de
persistance dépend du système de l'hôte.

---

### 2. Générer les certificats SSL

Wazuh utilise mTLS entre tous ses composants. Les certificats doivent être
générés avant le premier démarrage et placés dans le répertoire correspondant
au moteur :

- Docker : `/volume1/docker/wazuh/certs/`
- Podman : `/home/svc-podman/container-data/wazuh/certs/`

<details>
<summary>Fichiers requis</summary>

```
/volume1/docker/wazuh/certs/
├── root-ca.pem
├── admin.pem
├── admin-key.pem
├── wazuh.manager.pem
├── wazuh.manager-key.pem
├── wazuh.indexer.pem
├── wazuh.indexer-key.pem
├── wazuh.dashboard.pem
└── wazuh.dashboard-key.pem
```

</details>

Utiliser le générateur officiel :

```bash
# Télécharger la configuration des certificats
curl -so /tmp/certs.yml https://packages.wazuh.com/4.7/config.yml

# Éditer certs.yml pour matcher les hostnames :
# wazuh.manager, wazuh.indexer, wazuh.dashboard

# Lancer le générateur
docker run --rm \
  -v /tmp/certs.yml:/config/certs.yml \
  -v /volume1/docker/wazuh/certs:/certificates \
  wazuh/wazuh-certs-generator:latest

# Variante Podman rootless
podman run --rm \
  -v /tmp/certs.yml:/config/certs.yml:ro,Z \
  -v /home/svc-podman/container-data/wazuh/certs:/certificates:Z \
  docker.io/wazuh/wazuh-certs-generator:latest
```

> [!NOTE]
> Documentation complète : https://documentation.wazuh.com/current/deployment-options/docker/wazuh-container.html

---

### 3. Configurer le fichier `.env`

Depuis le répertoire de la stack choisie, copier son `.env.example` en `.env`
et renseigner les valeurs :

```bash
cp .env.example .env
```

Pour Podman, le modèle est `podman/wazuh/.env.example`. Éditer le `.env` local
avec des mots de passe forts ; ne pas le committer.

> [!IMPORTANT]
> Les mots de passe doivent respecter : **8+ caractères, majuscule, minuscule, chiffre, caractère spécial**.

---

## Déploiement

```bash
# Depuis la racine du dépôt :
(cd docker/wazuh && docker compose up -d)
(cd podman/wazuh && podman-compose -f compose.yml up -d)
```

L'ordre de démarrage est géré automatiquement par les healthchecks :

1. `wazuh.indexer` démarre en premier
2. `wazuh.manager` attend que l'indexer soit `healthy`
3. `wazuh.dashboard` attend que l'indexer **et** le manager soient `healthy`

---

## Accès

| Service | URL | Identifiants |
|---|---|---|
| Dashboard | `https://<IP-HOTE>:8443` | `admin` / `${INDEXER_PASSWORD}` |
| API REST | `https://<IP-HOTE>:55000` | `${API_USERNAME}` / `${API_PASSWORD}` |

> [!NOTE]
> Le certificat est auto-signé par défaut — accepter l'exception de sécurité dans le navigateur.

---

## Installer un agent Wazuh

Sur chaque machine à surveiller :

```bash
# Ubuntu/Debian — pointer vers l'IP de l'hôte Wazuh
WAZUH_MANAGER=<IP-HOTE> WAZUH_AGENT_NAME=<nom-machine> \
  bash <(curl -s https://packages.wazuh.com/4.x/unix/install-agent.sh)

systemctl enable --now wazuh-agent
```

Le port d'enrôlement `1515` et le port agent `1514/TCP` ne changent pas sous
Podman. Seuls les appareils qui envoient du Syslog UDP doivent utiliser le port
hôte `5514`.

Documentation complète : https://documentation.wazuh.com/current/installation-guide/wazuh-agent/index.html

---

## Volumes

| Volume / Chemin | Contenu |
|---|---|
| `wazuh-indexer-data` (named) | Données OpenSearch (alertes, indices) |
| `wazuh-manager-api-config` (named) | Configuration API |
| `wazuh-manager-etc` (named) | Configuration du manager |
| `wazuh-manager-logs` (named) | Logs du manager |
| `wazuh-manager-queue` (named) | File d'événements |
| `wazuh-dashboard-config` (named) | Configuration du dashboard |
| `/volume1/docker/wazuh/certs/` (bind Docker) | Certificats SSL (à créer manuellement) |
| `/home/svc-podman/container-data/wazuh/certs/` (bind Podman) | Certificats SSL (à créer manuellement) |

---

## Liens

- [Documentation Docker officielle](https://documentation.wazuh.com/current/deployment-options/docker/index.html)
- [Docker Hub — wazuh](https://hub.docker.com/u/wazuh)
- [GitHub — wazuh-docker](https://github.com/wazuh/wazuh-docker)
