# Guide des Remotes Git - My Caring Hubs

## Configuration Actuelle

Ce projet est configuré avec **deux remotes Git** :

### 1. **origin** (Sifast - Dépôt principal de développement)
```
git@git.sifast.com:sifast-project/my-caring-hubs.git
```

### 2. **github** (GitHub - Dépôt public/backup)
```
git@github.com:ahmedellouze/my-carring-hub.git
```

## Vérifier les Remotes

Pour voir tous les remotes configurés :
```bash
git remote -v
```

## Pousser vers les Différents Remotes

### Pousser vers Sifast (origin)
```bash
# Pousser la branche actuelle
git push origin

# Pousser une branche spécifique
git push origin updateConception

# Pousser toutes les branches
git push origin --all
```

### Pousser vers GitHub
```bash
# Pousser la branche actuelle
git push github

# Pousser une branche spécifique (ex: main)
git push github updateConception:main

# Pousser toutes les branches
git push github --all

# Première fois : pousser et définir upstream
git push -u github updateConception
```

## Récupérer les Modifications

### Depuis Sifast
```bash
git pull origin updateConception
```

### Depuis GitHub
```bash
git pull github main
```

## Synchroniser les Deux Remotes

Pour garder les deux dépôts synchronisés :

```bash
# 1. Récupérer les dernières modifications de Sifast
git pull origin updateConception

# 2. Pousser vers GitHub
git push github updateConception:main
```

## Gestion des Submodules

Ce projet utilise des submodules pour `backend` et `frontend`. 

### Mettre à jour les submodules
```bash
git submodule update --init --recursive
```

### Pousser avec les submodules
```bash
# 1. Committer les changements dans les submodules
cd backend
git add .
git commit -m "Update backend"
git push

cd ../frontend
git add .
git commit -m "Update frontend"
git push

# 2. Revenir à la racine et committer les références des submodules
cd ..
git add backend frontend
git commit -m "Update submodule references"
git push github updateConception:main
```

## Commandes Utiles

### Voir l'état des submodules
```bash
git submodule status
```

### Changer de remote par défaut
```bash
# Définir github comme remote par défaut pour push
git config branch.updateConception.remote github
```

### Ajouter un nouveau remote
```bash
git remote add <nom> <url>
```

### Supprimer un remote
```bash
git remote remove <nom>
```

### Renommer un remote
```bash
git remote rename <ancien-nom> <nouveau-nom>
```

## Workflow Recommandé

1. **Développement quotidien** : Pousser vers `origin` (Sifast)
   ```bash
   git push origin updateConception
   ```

2. **Backup/Partage public** : Pousser vers `github` périodiquement
   ```bash
   git push github updateConception:main
   ```

3. **Synchronisation complète** :
   ```bash
   # Pousser vers les deux remotes
   git push origin updateConception
   git push github updateConception:main
   ```

## Notes Importantes

- ⚠️ Les submodules `backend` et `frontend` ont leurs propres dépôts Git
- 🔄 Pensez à synchroniser régulièrement les deux remotes
- 📝 Utilisez des messages de commit clairs pour faciliter le suivi
- 🔐 Assurez-vous d'avoir les droits d'accès aux deux dépôts

## Première Synchronisation vers GitHub

Pour pousser tout le projet vers GitHub pour la première fois :

```bash
# 1. S'assurer que tout est commité
git status

# 2. Pousser vers GitHub (créer la branche main si nécessaire)
git push github updateConception:main

# 3. Ou pousser toutes les branches
git push github --all --tags
```