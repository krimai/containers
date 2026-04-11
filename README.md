# 🐳 Containers - Stacks Docker pour Portainer

Collection de stacks Docker prêtes à déployer via Portainer sur un NAS Synology.

## 📁 Structure

```
containers/
├── configs/          # Fichiers de configuration (si nécessaire)
└── stacks/           # Stacks Docker Compose
    ├── adguard/
    ├── dashy/
    ├── dockhand/
    ├── dozzle/
    ├── gitea/
    ├── homeassistant/
    ├── homepage/
    ├── ittools/
    ├── jackett/
    ├── kavita/
    ├── metube/
    ├── myspeed/
    ├── networking-toolbox/
    ├── nginx-proxy-manager.hold/
    ├── omnitools/
    ├── portainer/
    ├── prowlarr/
    ├── qbittorent/
    ├── searxng/
    ├── semaphoreui/
    ├── speedtest/
    ├── speedtesttracker/
    ├── uptimekuma/
    ├── vaultwarden/
    ├── wallos/
    ├── watchtower/
    ├── wazuh/
    └── youtubedl-material/
```

## 📋 Stacks disponibles

| Stack | Description | Port |
|-------|-------------|------|
| **AdGuard Home** | Bloqueur DNS de publicités et tracking | `host network` (53, 3000) |
| **Dashy** | Dashboard personnalisable | `1114` |
| **Gitea** | Forge Git auto-hébergée (dépôts, issues, CI/CD) | `3030` (web), `2222` (SSH) |
| **Dockhand** | Interface de gestion Docker simplifiée | `3866` |
| **Dozzle** | Visualiseur de logs Docker en temps réel | `2892` |
| **Home Assistant** | Plateforme domotique | `host network` (8123) |
| **Homepage** | Dashboard avec intégrations services | `1113` |
| **IT-Tools** | Collection d'outils pour développeurs | `5545` |
| **Jackett** | Proxy d'indexeurs de torrents (Sonarr, Radarr, etc.) | `9117` |
| **Kavita** | Serveur de lecture (manga, comics, livres) | `5471` |
| **Komf** | Gestionnaire de métadonnées pour Kavita | `8085` |
| **MeTube** | Téléchargeur YouTube (yt-dlp) | `5992` |
| **MySpeed** | Surveillance vitesse internet | `5216` |
| **Networking Toolbox** | Outils réseau (ping, traceroute, DNS, etc.) via interface web | `8888` |
| **OmniTools** | Suite d'outils utilitaires | `8678` |
| **OpenSpeedTest** | Test de vitesse réseau local | `8004` |
| **Portainer** | Interface de gestion Docker | - |
| **Prowlarr** | Gestionnaire d'indexeurs pour Sonarr, Radarr, Lidarr, etc. | `9696` |
| **qBittorrent** | Client torrent | `9865` |
| **SearXNG** | Métamoteur de recherche privé | `5147` |
| **Semaphore UI** | Interface Ansible (CI/CD) | `3000` |
| **Speedtest Tracker** | Suivi automatique vitesse internet | `8080` |
| **Uptime Kuma** | Monitoring de services | `3444` |
| **Vaultwarden** | Gestionnaire de mots de passe (Bitwarden) | `4080` |
| **Wallos** | Suivi des abonnements | `3500` |
| **Wazuh** | Plateforme SIEM/XDR (sécurité, monitoring, détection d'intrusion) | `8443` (HTTPS) |
| **Watchtower** | Mise à jour automatique des conteneurs | `8081` |
| **YoutubeDL-Material** | Téléchargeur YouTube/médias (interface Material Design) | `8998` |

## 🚀 Utilisation avec Portainer

### Méthode 1 : Déploiement via Git

1. Dans Portainer, aller dans **Stacks** > **Add stack**
2. Sélectionner **Repository**
3. Configurer :
   - **Repository URL** : `https://github.com/krimai/containers`
   - **Compose path** : `stacks/<nom-du-stack>/docker-compose.yml`
   - **Branch** : `main`
4. Cliquer sur **Deploy the stack**

### Méthode 2 : Copier-coller

1. Ouvrir le fichier `docker-compose.yml` du stack souhaité
2. Dans Portainer : **Stacks** > **Add stack** > **Web editor**
3. Coller le contenu et déployer

## ⚙️ Prérequis

- **NAS Synology** avec Docker installé
- **Portainer** déployé
- **Volumes** : Les données sont stockées dans `/volume1/docker/<nom-service>/`

### Structure des volumes Synology

```bash
/volume1/docker/
├── adguard/
├── dashy/
├── dockhand/
├── dozzle/
├── homeassistant/
├── homepage/
├── kavita/
├── metube/
├── myspeed/
├── qbittorrent/
├── searxng/
├── semaphore/
├── speedtest-tracker/
├── uptimekuma/
├── vaultwarden/
└── wallos/
```

## 🔧 Variables d'environnement communes

| Variable | Valeur | Description |
|----------|--------|-------------|
| `TZ` | `America/Montreal` | Fuseau horaire |
| `PUID` | `1027` | User ID Synology |
| `PGID` | `100` | Group ID |

## 🔒 Sécurité

Tous les conteneurs utilisent :
- `security_opt: no-new-privileges:true` - Empêche l'escalade de privilèges
- `restart: on-failure:5` ou `unless-stopped` - Politique de redémarrage
- `mem_limit` - Limite de mémoire pour éviter les fuites

## 📝 Notes

- Les fichiers contiennent des exemples de credentials - **à modifier avant déploiement**
- Certains services nécessitent `network_mode: host` (AdGuard, Home Assistant, qBittorrent)
- Les healthchecks sont configurés pour la plupart des services

## 🔄 Mise à jour des conteneurs

Watchtower est configuré pour mettre à jour automatiquement les conteneurs toutes les 4 heures.

---

**Timezone** : America/Montreal | **Host** : Synology DS1515+
