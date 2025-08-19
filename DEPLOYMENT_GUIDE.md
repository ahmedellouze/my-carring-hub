# Guide de Déploiement GitLab SIFAST

## 🎯 Objectif
Publier le projet My Caring Hubs sur GitLab SIFAST avec une architecture en sous-modules.

## 📋 Prérequis sur GitLab SIFAST
1. Se connecter à https://git.sifast.com/
2. Créer 3 nouveaux projets :
   - `my-caring-hubs` (repository principal)
   - `my-caring-hub-backend` (API Symfony)
   - `my-caring-hub-frontend` (Interface React)

## 🚀 Commandes de Déploiement

### 1. Push du Backend
```bash
cd backend/
git push -u origin master
```

### 2. Push du Frontend
```bash
cd ../frontend/
git push -u origin master
```

### 3. Push du Repository Principal
```bash
cd ..
git add .gitmodules DEPLOYMENT_GUIDE.md
git commit -m "📦 Add GitLab SIFAST configuration"
git push -u origin master
```

## 🔄 Workflow Futur

### Développement Backend
```bash
cd backend/
# Modifications...
git add .
git commit -m "feat: nouvelle fonctionnalité"
git push origin master

# Mettre à jour le repository principal
cd ..
git add backend
git commit -m "🔄 Update backend submodule"
git push origin master
```

### Développement Frontend
```bash
cd frontend/
# Modifications...
git add .
git commit -m "feat: nouvelle interface"
git push origin master

# Mettre à jour le repository principal
cd ..
git add frontend
git commit -m "🔄 Update frontend submodule"
git push origin master
```

## 🌟 Clonage pour Nouveaux Développeurs
```bash
# Cloner avec tous les sous-modules
git clone --recursive https://git.sifast.com/sifast-project/my-caring-hubs.git

# Ou cloner puis initialiser les sous-modules
git clone https://git.sifast.com/sifast-project/my-caring-hubs.git
cd my-caring-hubs
git submodule update --init --recursive
```

## 📊 Structure GitLab SIFAST
```
GitLab SIFAST (git.sifast.com)
├── my-caring-hubs                    # 🏠 Repository principal
│   ├── README.md                     # Documentation globale
│   ├── .gitmodules                   # Configuration sous-modules
│   └── my-caring-hubs.code-workspace # Configuration Cursor
│
├── my-caring-hub-backend             # 🚀 API Symfony
│   ├── src/                          # Code Symfony
│   ├── config/                       # Configuration
│   └── my-caring-hub-infrastructure/ # Docker
│
└── my-caring-hub-frontend            # 🎨 Interface React
    ├── Dockerfile                    # Configuration Docker
    └── README.md                     # Documentation
```

## ✅ Avantages de cette Architecture
- **Gestion séparée** : Chaque équipe peut travailler indépendamment
- **Historique propre** : Commits backend/frontend séparés
- **Déploiement ciblé** : Déploiement indépendant de chaque partie
- **Workspace unifié** : Vue d'ensemble dans Cursor
- **Conformité SIFAST** : Respecte les standards GitLab

## 🔧 Commandes Git Utiles
```bash
# Voir les repositories distants
git remote -v

# Statut du projet
git status

# Voir l'historique
git log --oneline

# Mettre à jour les sous-modules
git submodule update --remote
```