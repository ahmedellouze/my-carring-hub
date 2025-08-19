# My Caring Hubs - Workspace Complet

## 🎯 Description
Workspace unifié contenant l'API Backend et le Frontend de My Caring Hub

## 📁 Structure du Projet
```
my-caring-hubs/
├── backend/          # 🚀 API Symfony 6.4 + Keycloak SSO (submodule)
│   ├── src/          # Code source Symfony
│   ├── config/       # Configuration Symfony
│   └── my-caring-hub-infrastructure/  # 🐳 Docker
├── frontend/         # 🎨 Interface utilisateur (React/Next.js) (submodule)
│   └── Dockerfile    # Configuration Docker
└── README.md         # Ce fichier
```

## 🚀 Démarrage Rapide

### 1. Clonage avec submodules
```bash
git clone --recursive git@git.sifast.com:sifast-project/my-caring-hubs.git
cd my-caring-hubs
```

### 2. Backend API
```bash
cd backend/my-caring-hub-infrastructure/my-caring-hub-dev/
docker-compose up -d
```

### 3. Frontend (à venir)
```bash
cd frontend/
# npm install && npm run dev
```

## 🔧 Technologies

### Backend
- **Symfony 6.4** - Framework API
- **API Platform** - Documentation automatique
- **Keycloak** - Authentification SSO
- **MariaDB** - Base de données
- **Docker** - Conteneurisation

### Frontend
- **React/Next.js** (à venir)
- **Keycloak Integration** - Authentification
- **Docker** - Conteneurisation

## 📚 Documentation

- **Backend API**: `backend/README.md`
- **Frontend**: `frontend/README.md`
- **API Docs**: http://10.80.25.10/api/docs

## 🔗 Endpoints Principaux

- **Login**: `POST /api/login`
- **Patients**: `GET /api/patients`
- **Swagger**: `GET /api/docs`

## 🏗️ Architecture SSO

```mermaid
graph LR
    Frontend --> Keycloak
    Frontend --> API
    API --> Keycloak
    API --> Database
```

## 👥 Développement

Ce workspace est optimisé pour **Cursor IDE** avec **Git Submodules** :
- Workspace principal unifié
- Backend et frontend comme submodules indépendants
- Déploiements séparés possibles

### Git Workflow avec Submodules
```bash
# Cloner avec tous les submodules
git clone --recursive git@git.sifast.com:sifast-project/my-caring-hubs.git

# Mettre à jour les submodules
git submodule update --remote

# Travailler sur le backend
cd backend/
git checkout master
git pull
# ... modifications ...
git add . && git commit -m "feature: ..."
git push

# Travailler sur le frontend
cd frontend/
git checkout master  
git pull
# ... modifications ...
git add . && git commit -m "feature: ..."
git push

# Mettre à jour le projet principal avec les nouveaux commits des submodules
cd ..
git add backend frontend
git commit -m "📌 Update submodules to latest versions"
git push
```

## 🚀 Déploiement

Chaque composant peut être déployé indépendamment :
- **Backend**: Container Docker avec l'API
- **Frontend**: Container Docker avec l'interface
