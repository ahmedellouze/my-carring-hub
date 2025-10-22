# Système de Likes et Commentaires - Mur Familial

## Vue d'ensemble

Ce document décrit l'implémentation complète du système de likes et commentaires pour le mur familial de l'application My Caring Hubs.

## Architecture Backend

### Entités

#### 1. FamilyPost
- **Localisation**: `/backend/src/Entity/FamilyPost.php`
- **Champs clés**:
  - `likesCount`: Compteur de likes (mis à jour automatiquement)
  - `commentsCount`: Compteur de commentaires (mis à jour automatiquement)
  - Relations: `likes` (OneToMany), `comments` (OneToMany)

#### 2. FamilyPostLike
- **Localisation**: `/backend/src/Entity/FamilyPostLike.php`
- **Champs clés**:
  - `familyPost`: Référence au post
  - `likedByPatient`: Patient qui a liké (nullable)
  - `likedByFamilyMember`: Membre de famille qui a liké (nullable)
  - `reactionType`: Type de réaction (like, love, care, happy, wow, sad, angry)
  - `createdAt`: Date de création
- **Contraintes**: Un utilisateur ne peut liker qu'une seule fois par post

#### 3. FamilyPostComment
- **Localisation**: `/backend/src/Entity/FamilyPostComment.php`
- **Champs clés**:
  - `familyPost`: Référence au post
  - `content`: Contenu du commentaire
  - `createdByPatient`: Patient créateur (nullable)
  - `createdByFamilyMember`: Membre de famille créateur (nullable)
  - `parentComment`: Commentaire parent pour les réponses (nullable)
  - `replies`: Collection de réponses
  - `isEdited`: Indicateur de modification
  - `isDeleted`: Soft delete
  - `likesCount`: Compteur de likes sur le commentaire

### API Resources

#### Endpoints FamilyPostLike
- **GET** `/api/family_post_likes` - Liste des likes
- **GET** `/api/family_post_likes/{id}` - Détails d'un like
- **POST** `/api/family_post_likes` - Créer un like
- **PUT** `/api/family_post_likes/{id}` - Modifier le type de réaction
- **DELETE** `/api/family_post_likes/{id}` - Supprimer un like

#### Endpoints FamilyPostComment
- **GET** `/api/family_post_comments` - Liste des commentaires
  - Paramètres: `familyPost`, `parentComment`, `rootOnly`
- **GET** `/api/family_post_comments/{id}` - Détails d'un commentaire
- **POST** `/api/family_post_comments` - Créer un commentaire
- **PUT** `/api/family_post_comments/{id}` - Modifier un commentaire
- **DELETE** `/api/family_post_comments/{id}` - Supprimer un commentaire (soft delete)

### State Processors

#### FamilyPostLikeCreateProcessor
- **Localisation**: `/backend/src/State/FamilyPostLike/FamilyPostLikeCreateProcessor.php`
- **Fonctionnalités**:
  - Détecte automatiquement l'utilisateur connecté (Patient ou FamilyMember)
  - Vérifie si l'utilisateur a déjà liké le post
  - Si oui, met à jour le type de réaction
  - Si non, crée un nouveau like
  - Met à jour le compteur `likesCount` du post

#### FamilyPostCommentCreateProcessor
- **Localisation**: `/backend/src/State/FamilyPostComment/FamilyPostCommentCreateProcessor.php`
- **Fonctionnalités**:
  - Détecte automatiquement l'utilisateur connecté
  - Associe le commentaire au bon créateur (Patient ou FamilyMember)
  - Met à jour le compteur `commentsCount` du post

### Groupes de Sérialisation

#### FamilyPost
- `family_post:read`: Lecture des posts (inclut likesCount, commentsCount)
- `family_post:write`: Écriture des posts
- `family_post:details`: Détails complets avec relations

#### FamilyPostLike
- `family_like:read`: Lecture des likes
- `family_like:write`: Écriture des likes

#### FamilyPostComment
- `family_comment:read`: Lecture des commentaires
- `family_comment:write`: Écriture des commentaires
- `family_comment:details`: Détails avec réponses imbriquées

## Architecture Frontend

### Services API

#### FamilyWallService
- **Localisation**: `/frontend/lib/api/familyWallService.ts`
- **Méthodes**:
  - `likePost(postIri, reactionType)`: Ajouter un like
  - `unlikeById(likeIri)`: Supprimer un like
  - `getComments(postId, rootOnly)`: Récupérer les commentaires
  - `addComment(postIri, content)`: Ajouter un commentaire

### Composants React

#### 1. PhotoShare
- **Localisation**: `/frontend/components/family/PhotoShare.tsx`
- **Fonctionnalités**:
  - Affiche la grille de photos
  - Overlay au survol avec compteurs de likes/commentaires
  - Ouvre le modal de détails au clic

#### 2. PhotoDetailModal
- **Localisation**: `/frontend/components/family/PhotoDetailModal.tsx`
- **Fonctionnalités**:
  - Affichage en grand format de la photo
  - Bouton like avec animation
  - Section commentaires intégrée
  - Compteurs de likes et commentaires

#### 3. CommentsSection
- **Localisation**: `/frontend/components/family/CommentsSection.tsx`
- **Fonctionnalités**:
  - Liste des commentaires avec auteur et date
  - Formulaire d'ajout de commentaire
  - Bouton like sur chaque commentaire
  - Support des réponses (à implémenter)

#### 4. PhotoCard
- **Localisation**: `/frontend/components/family/PhotoCard.tsx`
- **Fonctionnalités**:
  - Carte photo avec header utilisateur
  - Boutons like et commentaire
  - Affichage du caption
  - Menu d'options (signaler, masquer)

## Utilisation

### Côté Backend

#### Créer un like
```bash
POST /api/family_post_likes
Content-Type: application/json

{
  "familyPost": "/api/family_posts/123",
  "reactionType": "like"
}
```

Le processor détecte automatiquement l'utilisateur et l'associe au like.

#### Créer un commentaire
```bash
POST /api/family_post_comments
Content-Type: application/json

{
  "familyPost": "/api/family_posts/123",
  "content": "Super photo !"
}
```

#### Récupérer les commentaires d'un post
```bash
GET /api/family_post_comments?familyPost=123&rootOnly=true
```

### Côté Frontend

#### Utiliser le composant PhotoShare
```tsx
import PhotoShare from '@/components/family/PhotoShare'

<PhotoShare 
  patientId={patientId}
  patientUuid={patientUuid}
  careCircleId={careCircleId}
  careCircleIri={careCircleIri}
/>
```

#### Gérer les likes
```typescript
const handleLike = async (postId: number) => {
  const post = posts.find(p => p.id === postId)
  const postIri = post['@id'] || `/api/family_posts/${postId}`
  
  await FamilyWallService.likePost(postIri, 'like', authenticatedFetch)
  // Rafraîchir la liste
  await fetchPhotos(page)
}
```

#### Gérer les commentaires
```typescript
const handleAddComment = async (postIri: string, content: string) => {
  await FamilyWallService.addComment(postIri, content, authenticatedFetch)
  // Rafraîchir les commentaires
  await loadComments()
}
```

## Fonctionnalités Implémentées

### ✅ Likes
- [x] Ajouter un like sur une photo
- [x] Supprimer un like
- [x] Compteur de likes en temps réel
- [x] Animation du bouton like
- [x] Types de réactions multiples (like, love, care, etc.)
- [x] Un seul like par utilisateur par post
- [x] Mise à jour automatique du compteur

### ✅ Commentaires
- [x] Ajouter un commentaire
- [x] Afficher la liste des commentaires
- [x] Afficher l'auteur et la date
- [x] Compteur de commentaires
- [x] Formulaire d'ajout avec validation
- [x] Mise à jour automatique du compteur

### 🔄 À Implémenter (Optionnel)
- [ ] Réponses aux commentaires (threading)
- [ ] Édition de commentaires (dans les 15 minutes)
- [ ] Suppression de commentaires (soft delete)
- [ ] Likes sur les commentaires
- [ ] Notifications en temps réel
- [ ] Pagination des commentaires
- [ ] Filtrage par type de réaction
- [ ] Liste des utilisateurs qui ont liké

## Sécurit��

### Backend
- Tous les endpoints nécessitent l'authentification (`ROLE_USER`)
- Les processors vérifient automatiquement l'utilisateur connecté
- Les voters contrôlent les permissions (VIEW, EDIT, DELETE)
- Contraintes d'unicité sur les likes

### Frontend
- Utilisation de `authenticatedFetch` pour toutes les requêtes
- Validation des données avant envoi
- Gestion des erreurs avec messages utilisateur

## Tests

### Backend
Pour tester les endpoints :
```bash
# Liker un post
curl -X POST http://localhost:8000/api/family_post_likes \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"familyPost":"/api/family_posts/1","reactionType":"like"}'

# Commenter un post
curl -X POST http://localhost:8000/api/family_post_comments \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"familyPost":"/api/family_posts/1","content":"Super !"}'
```

### Frontend
Accéder à : `http://localhost:3000/dashboard/mur-familial`

## Dépendances

### Backend
- Symfony 6.x
- API Platform 3.x
- Doctrine ORM
- Symfony Security

### Frontend
- Next.js 14
- React 18
- TypeScript
- date-fns (pour le formatage des dates)
- Lucide React (pour les icônes)
- Tailwind CSS

## Maintenance

### Mise à jour des compteurs
Les compteurs sont mis à jour automatiquement via les méthodes :
- `FamilyPost::updateLikesCount()`
- `FamilyPost::updateCommentsCount()`

Si nécessaire, recalculer manuellement :
```php
$post->updateLikesCount();
$post->updateCommentsCount();
$entityManager->flush();
```

### Nettoyage des données
Pour supprimer les likes orphelins :
```sql
DELETE FROM family_post_like 
WHERE family_post_id NOT IN (SELECT id FROM family_post);
```

## Support

Pour toute question ou problème :
1. Vérifier les logs Symfony : `backend/var/log/dev.log`
2. Vérifier la console navigateur pour les erreurs frontend
3. Tester les endpoints avec Postman ou curl
4. Consulter la documentation API Platform : `/api/docs`
