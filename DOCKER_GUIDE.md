# 🐳 Guide Docker - My Caring Hubs

## 📦 Containers actifs

Votre environnement My Caring Hubs utilise les containers suivants :

### Backend (Symfony)
- **php8-my-caring-hub** (port 9044) - PHP-FPM
- **nginx-my-caring-hub** (port 8044) - Serveur web
- **db-my-caring-hub** (port 3344) - MariaDB
- **phpmyadmin-my-caring-hub** (port 8046) - Interface DB

### Services
- **keycloak-my-caring-hub** (port 8045) - Authentification
- **mercure-my-caring-hub** (port 3005) - Temps réel
- **mailcatcher-my-caring-hub** (ports 8047, 8048) - Emails de test
- **jitsi-my-caring-hub** (port 8080) - Appels vidéo
- **jicofo-my-caring-hub** - Jitsi Focus
- **jvb-my-caring-hub** (port 10000 UDP) - Jitsi Video Bridge
- **prosody-my-caring-hub** - Jitsi XMPP

## 🔧 Commandes utiles

### Vérifier les containers
```bash
docker ps
```

### Accéder au container PHP (Backend)
```bash
docker exec -it php8-my-caring-hub bash
```

### Voir les logs
```bash
# Logs du container PHP
docker logs -f php8-my-caring-hub

# Logs Nginx
docker logs -f nginx-my-caring-hub

# Logs Keycloak
docker logs -f keycloak-my-caring-hub
```

### Redémarrer un container
```bash
# Redémarrer PHP
docker restart php8-my-caring-hub

# Redémarrer Nginx
docker restart nginx-my-caring-hub
```

### Exécuter des commandes Symfony dans le container
```bash
# Cache clear
docker exec -it php8-my-caring-hub php bin/console cache:clear

# Migrations
docker exec -it php8-my-caring-hub php bin/console doctrine:migrations:migrate

# Fixtures
docker exec -it php8-my-caring-hub php bin/console doctrine:fixtures:load
```

## 🗄️ Base de données

### Accès direct à MariaDB
```bash
# Via Docker
docker exec -it db-my-caring-hub mysql -u root -p

# Via PhpMyAdmin
http://localhost:8046
```

### Exécuter le script SQL de diagnostic
```bash
# Copier le script dans le container
docker cp backend/fix_keycloak_user_id.sql db-my-caring-hub:/tmp/

# Exécuter le script
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs < /tmp/fix_keycloak_user_id.sql
```

### Corriger le keycloakUserId
```bash
# Se connecter à la base
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs

# Puis exécuter les requêtes SQL
SELECT id, email, keycloak_user_id FROM patient;
UPDATE patient SET keycloak_user_id = 'VOTRE_KEYCLOAK_ID' WHERE email = 'VOTRE_EMAIL';
```

## 🔍 Debugging dans Docker

### Vérifier les logs Symfony
```bash
# Logs en temps réel
docker exec -it php8-my-caring-hub tail -f var/log/dev.log

# Rechercher les erreurs
docker exec -it php8-my-caring-hub grep "ERROR" var/log/dev.log

# Rechercher les logs de likes/commentaires
docker exec -it php8-my-caring-hub grep "FamilyPost" var/log/dev.log
```

### Vérifier la configuration PHP
```bash
docker exec -it php8-my-caring-hub php -v
docker exec -it php8-my-caring-hub php -m  # Modules installés
```

### Vérifier les permissions
```bash
docker exec -it php8-my-caring-hub ls -la var/
docker exec -it php8-my-caring-hub ls -la var/log/
```

## 🌐 URLs d'accès

### Application
- **Frontend** : http://localhost:3000 (si Next.js tourne localement)
- **Backend API** : http://localhost:8044/api
- **API Docs** : http://localhost:8044/api/docs

### Services
- **PhpMyAdmin** : http://localhost:8046
- **Keycloak** : http://localhost:8045
- **Mailcatcher** : http://localhost:8048
- **Jitsi** : http://localhost:8080
- **Mercure** : http://localhost:3005

## 🐛 Résolution des problèmes

### Erreur "Utilisateur non trouvé"

**Dans le container PHP** :
```bash
# Accéder au container
docker exec -it php8-my-caring-hub bash

# Vérifier les logs
tail -f var/log/dev.log | grep "FamilyPost"
```

**Dans la base de données** :
```bash
# Accéder à MariaDB
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs

# Vérifier les utilisateurs
SELECT id, email, keycloak_user_id FROM patient;
SELECT id, email, keycloak_user_id FROM family_member;

# Corriger si nécessaire
UPDATE patient SET keycloak_user_id = 'VOTRE_ID' WHERE email = 'VOTRE_EMAIL';
```

### Container ne démarre pas
```bash
# Voir les logs d'erreur
docker logs php8-my-caring-hub

# Redémarrer le container
docker restart php8-my-caring-hub

# Reconstruire si nécessaire
cd backend/my-caring-hub-infrastructure/my-caring-hub-dev
docker-compose down
docker-compose up -d --build
```

### Problème de permissions
```bash
# Donner les bonnes permissions
docker exec -it php8-my-caring-hub chown -R www-data:www-data var/
docker exec -it php8-my-caring-hub chmod -R 775 var/
```

## 📝 Commandes pour les likes et commentaires

### Tester l'API depuis le container
```bash
# Accéder au container
docker exec -it php8-my-caring-hub bash

# Tester un endpoint (nécessite un token)
curl -X GET http://localhost/api/family_posts \
  -H "Authorization: Bearer VOTRE_TOKEN"
```

### Vérifier les compteurs dans la DB
```bash
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs -e "
SELECT 
    id, 
    type, 
    likes_count, 
    comments_count,
    (SELECT COUNT(*) FROM family_post_like WHERE family_post_id = family_post.id) as likes_reels,
    (SELECT COUNT(*) FROM family_post_comment WHERE family_post_id = family_post.id) as comments_reels
FROM family_post 
WHERE type = 'photo' 
LIMIT 10;
"
```

### Resynchroniser les compteurs
```bash
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs -e "
UPDATE family_post fp
SET likes_count = (SELECT COUNT(*) FROM family_post_like WHERE family_post_id = fp.id);

UPDATE family_post fp
SET comments_count = (SELECT COUNT(*) FROM family_post_comment WHERE family_post_id = fp.id AND is_deleted = FALSE);
"
```

## 🔄 Workflow de développement

### 1. Modifier le code backend
```bash
# Le code est monté en volume, les changements sont immédiats
# Mais il faut parfois vider le cache
docker exec -it php8-my-caring-hub php bin/console cache:clear
```

### 2. Voir les logs en temps réel
```bash
docker exec -it php8-my-caring-hub tail -f var/log/dev.log
```

### 3. Tester les endpoints
```bash
# Via curl dans le container
docker exec -it php8-my-caring-hub bash
curl -X POST http://localhost/api/family_post_comments \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"familyPost":"/api/family_posts/UUID","content":"Test"}'
```

## 📊 Monitoring

### Vérifier l'utilisation des ressources
```bash
docker stats
```

### Vérifier l'espace disque
```bash
docker system df
```

### Nettoyer les ressources inutilisées
```bash
# Attention : ne pas faire en production !
docker system prune -a
```

## 🚀 Déploiement

### Reconstruire les containers
```bash
cd backend/my-caring-hub-infrastructure/my-caring-hub-dev
docker-compose down
docker-compose up -d --build
```

### Sauvegarder la base de données
```bash
docker exec db-my-caring-hub mysqldump -u root -p my_caring_hubs > backup.sql
```

### Restaurer la base de données
```bash
docker exec -i db-my-caring-hub mysql -u root -p my_caring_hubs < backup.sql
```

## 💡 Astuces

### Alias utiles
Ajoutez dans votre `~/.bashrc` ou `~/.zshrc` :
```bash
alias dps='docker ps'
alias dlogs='docker logs -f'
alias dexec='docker exec -it'
alias dphp='docker exec -it php8-my-caring-hub'
alias ddb='docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs'
```

### Script de diagnostic rapide
```bash
#!/bin/bash
echo "=== Containers ==="
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo -e "\n=== Logs PHP (dernières 20 lignes) ==="
docker logs --tail 20 php8-my-caring-hub

echo -e "\n=== Logs Nginx (dernières 20 lignes) ==="
docker logs --tail 20 nginx-my-caring-hub
```

## 📞 Support

### Logs à vérifier en cas de problème
1. **PHP** : `docker logs php8-my-caring-hub`
2. **Nginx** : `docker logs nginx-my-caring-hub`
3. **Symfony** : `docker exec -it php8-my-caring-hub cat var/log/dev.log`
4. **MariaDB** : `docker logs db-my-caring-hub`

### Informations système
```bash
docker version
docker-compose version
docker info
```

---

**Note** : Tous les containers sont préfixés par `my-caring-hub` pour éviter les conflits avec d'autres projets.
