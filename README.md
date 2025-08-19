# My Caring Hubs - Workspace Complet

## 🎯 Description
Workspace unifié contenant l'API Backend et le Frontend de My Caring Hub

## 📁 Structure du Projet
```
my-caring-hubs/
├── backend/          # 🚀 API Symfony 6.4 + Keycloak SSO
│   ├── src/          # Code source Symfony
│   ├── config/       # Configuration Symfony
│   ├── my-caring-hub-infrastructure/  # 🐳 Docker
│   └── .git/         # Repository Git Backend
├── frontend/         # 🎨 Interface utilisateur (React/Next.js)
│   ├── Dockerfile    # Configuration Docker
│   └── .git/         # Repository Git Frontend
└── README.md         # Ce fichier
```

## 🚀 Démarrage Rapide

### 1. Backend API
```bash
cd backend/my-caring-hub-infrastructure/my-caring-hub-dev/
docker-compose up -d
```

### 2. Frontend (à venir)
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

Ce workspace est optimisé pour **Cursor IDE** :
- Ouverture complète du projet en une fois
- Navigation facile entre backend et frontend
- Git repositories séparés mais workspace unifié

### Git Workflow
```bash
# Backend changes
cd backend/
git add . && git commit -m "feature: ..."

# Frontend changes  
cd frontend/
git add . && git commit -m "feature: ..."
```

## 🚀 Déploiement

Chaque partie peut être déployée indépendamment :
- **Backend**: Container Docker avec l'API
- **Frontend**: Container Docker avec l'interface
