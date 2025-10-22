commande docker ps# 🚀 Guide Rapide - Système de Likes et Commentaires

## ✅ Implémentation Complète

Le système de likes et commentaires pour le mur familial est maintenant **100% fonctionnel** !

## 📍 Où le trouver ?

**URL Frontend**: `http://localhost:3000/dashboard/mur-familial`

Dans la section **"Partage de Photos"** (3ème colonne)

## 🎯 Fonctionnalités

### Sur la grille de photos
- ✅ Survol d'une photo → Affiche les compteurs de likes et commentaires
- ✅ Clic sur une photo → Ouvre le modal de détails

### Dans le modal de détails
- ✅ Bouton ❤️ pour liker/unliker
- ✅ Compteur de likes en temps réel
- ✅ Section commentaires complète
- ✅ Formulaire d'ajout de commentaire
- ✅ Liste des commentaires avec auteur et date

## ⚠️ Problème courant : "Utilisateur non trouvé"

### Symptôme
```
Error 500: Utilisateur non trouvé dans la base de données
```

### Cause
Le `keycloakUserId` de votre utilisateur connecté n'existe pas dans la table `patient` ou `family_member`.

### Solution rapide

#### 1. Identifier votre keycloakUserId
Dans la console du navigateur (F12) :
```javascript
console.log(user?.sub)  // Votre keycloakUserId
console.log(user?.email) // Votre email
```

#### 2. Vérifier dans la base de données
```sql
-- Chercher par email
SELECT id, email, keycloak_user_id FROM patient WHERE email = 'VOTRE_EMAIL';
SELECT id, email, keycloak_user_id FROM family_member WHERE email = 'VOTRE_EMAIL';
```

#### 3. Mettre à jour le keycloakUserId
```sql
-- Si vous êtes un patient
UPDATE patient 
SET keycloak_user_id = 'VOTRE_KEYCLOAK_USER_ID' 
WHERE email = 'VOTRE_EMAIL';

-- OU si vous êtes un membre de famille
UPDATE family_member 
SET keycloak_user_id = 'VOTRE_KEYCLOAK_USER_ID' 
WHERE email = 'VOTRE_EMAIL';
```

#### 4. Script automatique
Utilisez le script SQL fourni :
```bash
mysql -u root -p my_caring_hubs < backend/fix_keycloak_user_id.sql
```

## 🔍 Vérifier que ça fonctionne

### Backend
```bash
# Suivre les logs
tail -f backend/var/log/dev.log

# Vous devriez voir :
# "FamilyPostCommentCreateProcessor - keycloakUserId: xxx"
# "Patient trouvé: OUI (ID: 1)" ou "FamilyMember trouvé: OUI (ID: 1)"
```

### Frontend
1. Ouvrir `http://localhost:3000/dashboard/mur-familial`
2. Cliquer sur une photo
3. Cliquer sur le bouton ❤️
4. Le compteur devrait augmenter
5. Ajouter un commentaire
6. Le commentaire devrait apparaître immédiatement

## 📚 Documentation complète

- **FAMILY_WALL_LIKES_COMMENTS.md** - Documentation technique détaillée
- **IMPLEMENTATION_SUMMARY.md** - Résumé de l'implémentation
- **backend/fix_keycloak_user_id.sql** - Script de diagnostic et correction

## 🎨 Composants créés

### Frontend
```
/frontend/components/family/
├── PhotoShare.tsx (mis à jour)
├── PhotoDetailModal.tsx (nouveau)
├── CommentsSection.tsx (nouveau)
└── PhotoCard.tsx (nouveau)
```

### Backend
```
/backend/src/State/
├── FamilyPostLike/
│   └── FamilyPostLikeCreateProcessor.php (nouveau)
└── FamilyPostComment/
    └── FamilyPostCommentCreateProcessor.php (nouveau)
```

## 🧪 Test rapide

### Test du like
```bash
curl -X POST http://localhost:8000/api/family_post_likes \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "familyPost": "/api/family_posts/UUID_DU_POST",
    "reactionType": "like"
  }'
```

### Test du commentaire
```bash
curl -X POST http://localhost:8000/api/family_post_comments \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "familyPost": "/api/family_posts/UUID_DU_POST",
    "content": "Super photo !"
  }'
```

## 💡 Astuces

### Fallback par email
Si le `keycloakUserId` n'est pas trouvé, le système essaie automatiquement de trouver l'utilisateur par email. C'est un filet de sécurité !

### Logs de debug
Les processors loggent automatiquement :
- Le keycloakUserId recherché
- Si un Patient est trouvé
- Si un FamilyMember est trouvé
- Si la recherche par email est utilisée

### Types de réactions
Le système supporte plusieurs types de réactions :
- `like` 👍
- `love` ❤️
- `care` 🤗
- `happy` 😊
- `wow` 😮
- `sad` 😢
- `angry` 😠

## 🐛 Debugging

### Erreur 500
1. Vérifier les logs backend : `tail -f backend/var/log/dev.log`
2. Chercher "FamilyPostCommentCreateProcessor" ou "FamilyPostLikeCreateProcessor"
3. Vérifier le keycloakUserId dans les logs
4. Corriger dans la base de données

### Compteurs incorrects
```sql
-- Resynchroniser les compteurs
UPDATE family_post fp
SET likes_count = (SELECT COUNT(*) FROM family_post_like WHERE family_post_id = fp.id);

UPDATE family_post fp
SET comments_count = (SELECT COUNT(*) FROM family_post_comment WHERE family_post_id = fp.id AND is_deleted = FALSE);
```

### Photo ne s'affiche pas
Vérifier que le backend est accessible et que les URLs des images sont correctes.

## ✨ C'est tout !

Le système est prêt à l'emploi. Il suffit de :
1. Corriger le keycloakUserId si nécessaire
2. Accéder au mur familial
3. Profiter des likes et commentaires !

---

**Besoin d'aide ?** Consultez les logs et la documentation complète.
