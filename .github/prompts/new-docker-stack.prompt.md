---
description: "Créer une nouvelle stack Docker Compose pour Portainer sur Synology"
name: "Nouvelle Stack Docker"
argument-hint: "Nom et description du service à ajouter"
agent: "agent"
---

Crée une nouvelle stack Docker Compose pour ce dépôt Portainer/Synology.

## Paramètre

Service à créer : `$input`

## Tâches

1. Chercher l'image Docker officielle ou recommandée pour ce service
2. Créer le fichier `stacks/<nom-service>/docker-compose.yml` en suivant les conventions du projet
3. Créer le fichier `stacks/<nom-service>/.env.example` avec toutes les variables/secrets nécessaires
4. Mettre à jour le tableau des stacks dans le [README](../../README.md)

## Conventions à respecter (basées sur les stacks existantes)

### Structure obligatoire
- `image:` toujours avec le tag `latest` (ex: `monimage/service:latest`)
- `container_name:` en PascalCase (ex: `My-Service`)
- `restart: on-failure:5` ou `unless-stopped`
- `security_opt: - no-new-privileges:true`
- `mem_limit:` adapté (512m / 1g / 2g / 4g / 6g / 8g selon l'usage)
- `cpu_shares:` (512 = faible, 768 = normal, 1024 = prioritaire, 2048 = max)
- `environment: TZ: 'America/Montreal'`

### Volumes
- Toujours dans `/volume1/docker/<nom-service>/` sur le NAS Synology
- Format : `/volume1/docker/<service>/<sous-dossier>:/chemin/conteneur:rw`

### Utilisateurs (si applicable)
- `PUID: 1027` / `PGID: 100` (utilisateur Synology)

### Healthcheck (si l'image le supporte)
```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:<port>/"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 15s
```

### Sécurité
- Ne jamais hardcoder des mots de passe ou tokens — utiliser `${VARIABLE}` pour tous les secrets
- Toute variable sensible doit être référencée via `${MA_VARIABLE}` dans le compose et listée dans `.env.example`
- Limiter les volumes montés au strict nécessaire
- Utiliser `read_only: true` si le conteneur n'écrit pas sur le système de fichiers

### Fichier .env.example
Créer `stacks/<nom-service>/.env.example` avec toutes les variables utilisées :
```env
# <Nom du service> - Variables d'environnement
# Copier ce fichier en .env et remplir les valeurs

# Exemple :
# MA_VARIABLE=valeur_par_defaut
# MON_SECRET=changeme
```

## Exemple de structure attendue

```yaml
services:
  <nom-service>:
    image: <image>:latest
    container_name: <Nom-Service>
    hostname: <nom-service>
    mem_limit: 1g
    cpu_shares: 768
    security_opt:
      - no-new-privileges:true
    restart: on-failure:5
    ports:
      - <port-hote>:<port-conteneur>
    volumes:
      - /volume1/docker/<nom-service>:/data:rw
    environment:
      TZ: 'America/Montreal'
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:<port>/"]
      interval: 30s
      timeout: 10s
      retries: 3
```

## Mise à jour du README

Après avoir créé le fichier, ajouter une ligne dans le tableau du README :
```
| **<Nom Affiché>** | <Description courte> | `<port>` |
```

Trier le tableau par ordre alphabétique.
