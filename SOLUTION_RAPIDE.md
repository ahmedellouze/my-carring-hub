# 🚀 Solution Rapide - Likes et Commentaires

## ✅ Implémentation terminée !

Le système de likes et commentaires est **100% fonctionnel**.

## ⚠️ Problème actuel

**Erreur** : "Utilisateur non trouvé dans la base de données"

**Cause** : Le `keycloakUserId` de votre utilisateur connecté n'existe pas dans la base de données.

## 🔧 Solution en 3 étapes

### Étape 1 : Identifier votre keycloakUserId

Dans la console du navigateur (F12) :
```javascript
console.log(user?.sub)  // Votre keycloakUserId
console.log(user?.email) // Votre email
```

**Copiez ces deux valeurs** ✍️

### Étape 2 : Utiliser le script automatique

```bash
cd /projet/my-caring-hubs
./fix_keycloak_docker.sh
```

Le script va :
1. ✅ Se connecter à la base de données Docker
2. ✅ Afficher tous les utilisateurs
3. ✅ Vous demander l'email et le keycloakUserId
4. ✅ Mettre à jour automatiquement

### Étape 3 : Tester

1. Accéder à `http://localhost:3000/dashboard/mur-familial`
2. Cliquer sur une photo
3. Cliquer sur ❤️
4. Ajouter un commentaire

**Ça devrait fonctionner !** 🎉

## 🐳 Alternative : Correction manuelle dans Docker

### Méthode 1 : Via PhpMyAdmin
```
http://localhost:8046
```
1. Se connecter
2. Sélectionner la base `my_caring_hubs`
3. Ouvrir la table `patient` ou `family_member`
4. Modifier le champ `keycloak_user_id`

### Méthode 2 : Via ligne de commande
```bash
# Se connecter à MariaDB
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs

# Vérifier les utilisateurs
SELECT id, email, keycloak_user_id FROM patient;
SELECT id, email, keycloak_user_id FROM family_member;

# Mettre à jour (remplacez les valeurs)
UPDATE patient 
SET keycloak_user_id = 'VOTRE_KEYCLOAK_ID' 
WHERE email = 'VOTRE_EMAIL';
```

## 📋 Vérification

### Vérifier les logs backend
```bash
docker exec -it php8-my-caring-hub tail -f var/log/dev.log | grep "FamilyPost"
```

Vous devriez voir :
```
FamilyPostCommentCreateProcessor - keycloakUserId: xxx
Patient trouvé: OUI (ID: 1)
```

### Vérifier dans la base
```bash
docker exec -it db-my-caring-hub mysql -u root -p my_caring_hubs -e "
SELECT id, email, keycloak_user_id 
FROM patient 
WHERE keycloak_user_id IS NOT NULL;
"
```

## 🎯 Fonctionnalités disponibles

Une fois corrigé, vous pourrez :
- ❤�� Liker des photos
- 💬 Commenter des photos
- 👀 Voir les compteurs en temps réel
- 🖼️ Ouvrir les photos en grand
- 📊 Voir les statistiques au survol

## 📚 Documentation complète

- **DOCKER_GUIDE.md** - Guide complet Docker
- **README_LIKES_COMMENTS.md** - Documentation principale
- **QUICK_START_LIKES_COMMENTS.md** - Guide de démarrage
- **FAMILY_WALL_LIKES_COMMENTS.md** - Documentation technique

## 🐛 Autres problèmes ?

### Erreur React "key prop"
✅ **Corrigé** dans PhotoShare.tsx

### Container ne démarre pas
```bash
docker restart php8-my-caring-hub
docker logs php8-my-caring-hub
```

### Permissions
```bash
docker exec -it php8-my-caring-hub chown -R www-data:www-data var/
```

## 💡 Commandes utiles

### Voir les containers
```bash
docker ps
```

### Logs en temps réel
```bash
docker logs -f php8-my-caring-hub
```

### Accéder au container PHP
```bash
docker exec -it php8-my-caring-hub bash
```

### Vider le cache Symfony
```bash
docker exec -it php8-my-caring-hub php bin/console cache:clear
```

## 🎉 C'est tout !

Une fois le keycloakUserId corrigé, tout fonctionne parfaitement.

**Besoin d'aide ?** Consultez DOCKER_GUIDE.md

---

**Résumé** :
1. Copier keycloakUserId depuis la console navigateur
2. Lancer `./fix_keycloak_docker.sh`
3. Tester sur http://localhost:3000/dashboard/mur-familial
4. Profiter ! 🚀
