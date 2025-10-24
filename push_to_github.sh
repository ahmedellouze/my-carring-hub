#!/bin/bash

# Script pour pousser le projet My Caring Hubs vers GitHub
# Usage: ./push_to_github.sh

set -e

echo "🚀 Push vers GitHub - My Caring Hubs"
echo "===================================="
echo ""

# Vérifier qu'on est dans le bon répertoire
if [ ! -d ".git" ]; then
    echo "❌ Erreur: Ce script doit être exécuté depuis la racine du projet"
    exit 1
fi

# Afficher les remotes configurés
echo "📡 Remotes configurés:"
git remote -v
echo ""

# Vérifier l'état du dépôt
echo "📊 État du dépôt:"
git status --short
echo ""

# Demander confirmation
read -p "Voulez-vous pousser la branche 'updateConception' vers GitHub (branche main)? (y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "⏳ Push en cours vers github:main..."
    
    # Pousser vers GitHub
    git push github updateConception:main
    
    echo ""
    echo "✅ Push réussi vers GitHub!"
    echo "🔗 Votre dépôt: https://github.com/ahmedellouze/my-carring-hub"
else
    echo "❌ Push annulé"
    exit 0
fi

echo ""
echo "💡 Pour pousser vers Sifast (origin), utilisez:"
echo "   git push origin updateConception"