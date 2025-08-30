<?php

// Test de l'API des notes de liaison
$token = '';

// 1. Se connecter pour obtenir un token
$loginData = [
    'username' => 'admin@caring-hub.com',
    'password' => '123456'
];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, 'http://10.80.25.10/login');
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($loginData));
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

$response = curl_exec($ch);
$loginResult = json_decode($response, true);
curl_close($ch);

if (isset($loginResult['access_token'])) {
    $token = $loginResult['access_token'];
    echo "✅ Token obtenu avec succès\n";
} else {
    echo "❌ Erreur de connexion: " . $response . "\n";
    exit(1);
}

// 2. Récupérer les notes de liaison
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, 'http://10.80.25.10/api/liaison_notes');
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Authorization: Bearer ' . $token,
    'Accept: application/json'
]);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

$response = curl_exec($ch);
$notes = json_decode($response, true);
curl_close($ch);

echo "\n📋 Notes de liaison récupérées:\n";
echo "Réponse complète: " . $response . "\n\n";

if (isset($notes['hydra:member'])) {
    $notes = $notes['hydra:member'];
}

foreach ($notes as $index => $note) {
    echo "Note #" . ($index + 1) . ":\n";
    echo "  - ID: " . ($note['id'] ?? 'N/A') . "\n";
    echo "  - Titre: " . ($note['title'] ?? 'N/A') . "\n";
    echo "  - Contenu: " . ($note['content'] ?? 'N/A') . "\n";
    echo "  - Type: " . ($note['type'] ?? 'N/A') . "\n";
    echo "  - Priorité: " . ($note['priority'] ?? 'N/A') . "\n";
    echo "  - Créé par: " . ($note['createdBy'] ?? 'N/A') . "\n";
    echo "  - Patient: " . ($note['patient'] ?? 'N/A') . "\n";
    echo "  - Date création: " . ($note['createdAt'] ?? 'N/A') . "\n";
    echo "  - Épinglé: " . ($note['isPinned'] ?? 'N/A') . "\n";
    echo "\n";
}
