#!/bin/bash

# Script pour corriger le keycloakUserId dans Docker
# Usage: ./fix_keycloak_docker.sh

echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║  Script de correction du keycloakUserId - My Caring Hubs        ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo ""

# Vérifier que Docker est accessible
if ! docker ps > /dev/null 2>&1; then
    echo "❌ Erreur: Docker n'est pas accessible"
    exit 1
fi

# Vérifier que le container DB existe
if ! docker ps | grep -q "db-my-caring-hub"; then
    echo "❌ Erreur: Le container db-my-caring-hub n'est pas en cours d'exécution"
    echo "   Lancez: docker ps pour voir les containers actifs"
    exit 1
fi

echo "✅ Container db-my-caring-hub trouvé"
echo ""

# Demander le mot de passe root
echo "📝 Entrez le mot de passe root de MariaDB:"
read -s DB_PASSWORD
echo ""

# Fonction pour exécuter une requête SQL
execute_sql() {
    docker exec -i db-my-caring-hub mysql -u root -p"$DB_PASSWORD" my_caring_hubs -e "$1" 2>/dev/null
}

# Tester la connexion
echo "🔍 Test de connexion à la base de données..."
if ! execute_sql "SELECT 1;" > /dev/null 2>&1; then
    echo "❌ Erreur: Impossible de se connecter à la base de données"
    echo "   Vérifiez le mot de passe"
    exit 1
fi
echo "✅ Connexion réussie"
echo ""

# Afficher les patients
echo "👥 PATIENTS dans la base de données:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
execute_sql "SELECT id, CONCAT(first_name, ' ', last_name) as nom, email, 
CASE 
    WHEN keycloak_user_id IS NULL OR keycloak_user_id = '' THEN '❌ MANQUANT'
    ELSE CONCAT('✅ ', LEFT(keycloak_user_id, 20), '...')
END as keycloak_status
FROM patient 
ORDER BY id;"
echo ""

# Afficher les membres de famille
echo "👨‍👩‍👧‍👦 MEMBRES DE FAMILLE dans la base de données:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
execute_sql "SELECT id, CONCAT(first_name, ' ', last_name) as nom, email, 
CASE 
    WHEN keycloak_user_id IS NULL OR keycloak_user_id = '' THEN '❌ MANQUANT'
    ELSE CONCAT('✅ ', LEFT(keycloak_user_id, 20), '...')
END as keycloak_status
FROM family_member 
ORDER BY id;"
echo ""

# Demander si l'utilisateur veut corriger
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Voulez-vous corriger un keycloakUserId ? (o/n)"
read -r RESPONSE

if [[ "$RESPONSE" != "o" && "$RESPONSE" != "O" ]]; then
    echo "Opération annulée"
    exit 0
fi

# Demander le type d'utilisateur
echo ""
echo "Type d'utilisateur:"
echo "  1) Patient"
echo "  2) Membre de famille"
read -r USER_TYPE

if [[ "$USER_TYPE" == "1" ]]; then
    TABLE="patient"
    TYPE_NAME="Patient"
elif [[ "$USER_TYPE" == "2" ]]; then
    TABLE="family_member"
    TYPE_NAME="Membre de famille"
else
    echo "❌ Type invalide"
    exit 1
fi

# Demander l'email
echo ""
echo "📧 Email de l'utilisateur:"
read -r EMAIL

# Vérifier que l'utilisateur existe
USER_EXISTS=$(execute_sql "SELECT COUNT(*) as count FROM $TABLE WHERE email = '$EMAIL';" | tail -n 1)
if [[ "$USER_EXISTS" == "0" ]]; then
    echo "❌ Aucun $TYPE_NAME trouvé avec l'email: $EMAIL"
    exit 1
fi

echo "✅ $TYPE_NAME trouvé"

# Demander le keycloakUserId
echo ""
echo "🔑 Nouveau keycloakUserId (copiez depuis la console navigateur):"
read -r KEYCLOAK_ID

if [[ -z "$KEYCLOAK_ID" ]]; then
    echo "❌ keycloakUserId vide"
    exit 1
fi

# Confirmation
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Résumé de la modification:"
echo "  Type: $TYPE_NAME"
echo "  Email: $EMAIL"
echo "  Nouveau keycloakUserId: $KEYCLOAK_ID"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━���━━"
echo "Confirmer ? (o/n)"
read -r CONFIRM

if [[ "$CONFIRM" != "o" && "$CONFIRM" != "O" ]]; then
    echo "Opération annulée"
    exit 0
fi

# Exécuter la mise à jour
echo ""
echo "🔄 Mise à jour en cours..."
execute_sql "UPDATE $TABLE SET keycloak_user_id = '$KEYCLOAK_ID' WHERE email = '$EMAIL';"

if [[ $? -eq 0 ]]; then
    echo "✅ Mise à jour réussie !"
    echo ""
    echo "Vérification:"
    execute_sql "SELECT id, CONCAT(first_name, ' ', last_name) as nom, email, keycloak_user_id 
    FROM $TABLE WHERE email = '$EMAIL';"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "🎉 Vous pouvez maintenant tester les likes et commentaires !"
    echo "   URL: http://localhost:3000/dashboard/mur-familial"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
else
    echo "❌ Erreur lors de la mise à jour"
    exit 1
fi
