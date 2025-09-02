<?php

// Test de création d'une nouvelle note de liaison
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

// 2. Créer une nouvelle note
$noteData = [
    'title' => 'Test note sans keycloakId',
    'content' => 'Cette note est créée sans createdByKeycloakId',
    'type' => 'observation',
    'priority' => 'normale',
    'patient' => 'd5b16e17-139c-49b9-b264-4dba2e32c6c5',
    'eventDatetime' => date('c'),
    'careCircle' => '/api/care_circles/2'
];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, 'http://10.80.25.10/api/liaison_notes');
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($noteData));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Authorization: Bearer ' . $token,
    'Content-Type: application/json',
    'Accept: application/json'
]);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

echo "\n📝 Création d'une nouvelle note:\n";
echo "Code HTTP: " . $httpCode . "\n";
echo "Réponse: " . $response . "\n\n";

if ($httpCode === 201 || $httpCode === 200) {
    echo "✅ Note créée avec succès !\n";
} else {
    echo "❌ Erreur lors de la création de la note\n";
}

