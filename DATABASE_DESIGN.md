# 🗄️ Modélisation Base de Données - My Caring Hub

Conception complète de la base de données basée sur l'analyse du dashboard frontend et des besoins métier identifiés.

## 🎯 Vue d'ensemble

### Architecture Hybride
- **Keycloak** : Gestion des utilisateurs, authentification, rôles
- **Base de données applicative** : Données métier et relations business

### Domaines Fonctionnels

1. **👥 Gestion des Patients** - Informations principales des personnes accompagnées
2. **🔄 Cercles de Soins** - Organisation des équipes de soins
3. **📅 Agenda Partagé** - Planification et suivi des rendez-vous
4. **📝 Carnet de Liaison** - Communication et suivi des soins
5. **💊 Gestion des Médicaments** - Suivi de la prise de médicaments
6. **👨‍👩‍👧‍👦 Mur Familial** - Communication familiale et partage
7. **🔔 Notifications** - Alertes et communication système
8. **📄 Documents** - Gestion documentaire
9. **📊 Audit & Logs** - Traçabilité et sécurité

## 📋 Entités Principales

### 🏥 **PATIENT** - Cœur du système
```sql
CREATE TABLE patient (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE,
    email VARCHAR(255),
    phone VARCHAR(20),
    address TEXT,
    autonomy_level ENUM('autonome', 'partielle', 'dependant'),
    living_situation ENUM('domicile', 'ehpad', 'hopital'),
    medical_context TEXT,
    emergency_contact TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL, -- Référence Keycloak
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);
```

### 👥 **CARE_CIRCLE** - Cercles de soins
```sql
CREATE TABLE care_circle (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (patient_id) REFERENCES patient(id)
);
```

### 👤 **CARE_CIRCLE_MEMBER** - Membres des cercles
```sql
CREATE TABLE care_circle_member (
    id INT PRIMARY KEY AUTO_INCREMENT,
    care_circle_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL, -- Référence Keycloak
    role_type ENUM('famille', 'professionnel', 'benevole') NOT NULL,
    speciality ENUM('medecin', 'infirmier', 'aide_soignant', 'fils', 'fille', 'conjoint', 'autre'),
    permissions ENUM('read', 'write', 'admin') DEFAULT 'read',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    notes TEXT,
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id),
    UNIQUE KEY unique_member_circle (care_circle_id, keycloak_user_id)
);
```

## 📅 Module Agenda

### 📅 **APPOINTMENT** - Rendez-vous
```sql
CREATE TABLE appointment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_datetime DATETIME NOT NULL,
    end_datetime DATETIME NOT NULL,
    type ENUM('rendez_vous', 'soin', 'visite', 'appel', 'urgence') NOT NULL,
    status ENUM('planifie', 'confirme', 'annule', 'reporte', 'realise') DEFAULT 'planifie',
    participant_keycloak_id VARCHAR(255), -- Participant principal
    location TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id),
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id)
);
```

### 👥 **APPOINTMENT_PARTICIPANT** - Participants aux RDV
```sql
CREATE TABLE appointment_participant (
    id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL,
    participation_type ENUM('organisateur', 'participant', 'invite') DEFAULT 'participant',
    status ENUM('accepte', 'refuse', 'en_attente') DEFAULT 'en_attente',
    responded_at TIMESTAMP NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointment(id),
    UNIQUE KEY unique_participant (appointment_id, keycloak_user_id)
);
```

## 📝 Module Carnet de Liaison

### 📝 **LIAISON_NOTE** - Notes de liaison
```sql
CREATE TABLE liaison_note (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    type ENUM('soin', 'visite', 'medical', 'medicament', 'observation', 'urgence') NOT NULL,
    priority ENUM('basse', 'normale', 'haute', 'urgente') DEFAULT 'normale',
    event_datetime DATETIME NOT NULL,
    tags TEXT, -- Tags séparés par virgule
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_archived BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (patient_id) REFERENCES patient(id),
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id)
);
```

### 📎 **LIAISON_NOTE_ATTACHMENT** - Pièces jointes
```sql
CREATE TABLE liaison_note_attachment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    liaison_note_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('image', 'document', 'audio', 'video') NOT NULL,
    file_size INT NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    uploaded_by_keycloak_id VARCHAR(255) NOT NULL,
    FOREIGN KEY (liaison_note_id) REFERENCES liaison_note(id)
);
```

## 💊 Module Médicaments

### 💊 **MEDICATION** - Médicaments
```sql
CREATE TABLE medication (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    dosage VARCHAR(100) NOT NULL,
    frequency VARCHAR(100) NOT NULL,
    instructions TEXT,
    start_date DATE NOT NULL,
    end_date DATE NULL,
    status ENUM('actif', 'arrete', 'suspendu') DEFAULT 'actif',
    prescribed_by VARCHAR(255),
    side_effects TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id)
);
```

### 💉 **MEDICATION_INTAKE** - Prises de médicaments
```sql
CREATE TABLE medication_intake (
    id INT PRIMARY KEY AUTO_INCREMENT,
    medication_id INT NOT NULL,
    scheduled_datetime DATETIME NOT NULL,
    actual_datetime DATETIME NULL,
    status ENUM('pris', 'oublie', 'refuse', 'reporte') DEFAULT 'pris',
    notes TEXT,
    recorded_by_keycloak_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medication_id) REFERENCES medication(id)
);
```

## 👨‍👩‍👧‍👦 Module Mur Familial

### 📱 **FAMILY_POST** - Publications familiales
```sql
CREATE TABLE family_post (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    content TEXT NOT NULL,
    type ENUM('message', 'photo', 'video', 'document', 'annonce') DEFAULT 'message',
    visibility ENUM('famille', 'professionnels', 'tous') DEFAULT 'tous',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_pinned BOOLEAN DEFAULT FALSE,
    likes_count INT DEFAULT 0,
    comments_count INT DEFAULT 0,
    FOREIGN KEY (patient_id) REFERENCES patient(id),
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id)
);
```

### 📎 **FAMILY_POST_ATTACHMENT** - Pièces jointes des posts
```sql
CREATE TABLE family_post_attachment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('image', 'video', 'document', 'audio') NOT NULL,
    file_size INT NOT NULL,
    caption TEXT,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (family_post_id) REFERENCES family_post(id)
);
```

### 💬 **FAMILY_POST_COMMENT** - Commentaires
```sql
CREATE TABLE family_post_comment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    parent_comment_id INT NULL, -- Pour les réponses
    FOREIGN KEY (family_post_id) REFERENCES family_post(id),
    FOREIGN KEY (parent_comment_id) REFERENCES family_post_comment(id)
);
```

### ❤️ **FAMILY_POST_LIKE** - Likes
```sql
CREATE TABLE family_post_like (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (family_post_id) REFERENCES family_post(id),
    UNIQUE KEY unique_like (family_post_id, keycloak_user_id)
);
```

## 🔔 Module Notifications

### 🔔 **NOTIFICATION** - Notifications
```sql
CREATE TABLE notification (
    id INT PRIMARY KEY AUTO_INCREMENT,
    recipient_keycloak_id VARCHAR(255) NOT NULL,
    type ENUM('appointment', 'medication', 'note', 'emergency', 'system') NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    priority ENUM('info', 'warning', 'urgent') DEFAULT 'info',
    data JSON, -- Données additionnelles
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP NULL,
    related_entity_type ENUM('appointment', 'liaison_note', 'family_post', 'medication') NULL,
    related_entity_id INT NULL
);
```

### ⚠️ **ALERT_RULE** - Règles d'alerte
```sql
CREATE TABLE alert_rule (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    trigger_type ENUM('medication_missed', 'no_activity', 'emergency_contact') NOT NULL,
    conditions JSON NOT NULL,
    actions JSON NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patient(id)
);
```

## 📄 Module Documents

### 📄 **DOCUMENT** - Documents
```sql
CREATE TABLE document (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL,
    type ENUM('medical', 'administrative', 'photo', 'rapport') NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_size INT NOT NULL,
    description TEXT,
    document_date DATE,
    uploaded_by_keycloak_id VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    access_level ENUM('famille', 'professionnels', 'admin') DEFAULT 'tous',
    is_archived BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (patient_id) REFERENCES patient(id)
);
```

## 📊 Module Audit & Configuration

### 📊 **ACTIVITY_LOG** - Logs d'activité
```sql
CREATE TABLE activity_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NULL,
    actor_keycloak_id VARCHAR(255) NOT NULL,
    action ENUM('create', 'update', 'delete', 'view', 'download') NOT NULL,
    entity_type ENUM('patient', 'appointment', 'note', 'document', 'medication') NOT NULL,
    entity_id INT NOT NULL,
    old_values JSON,
    new_values JSON,
    description TEXT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id)
);
```

### ⚙️ **USER_PREFERENCES** - Préférences utilisateur
```sql
CREATE TABLE user_preferences (
    id INT PRIMARY KEY AUTO_INCREMENT,
    keycloak_user_id VARCHAR(255) NOT NULL UNIQUE,
    notification_settings JSON,
    display_settings JSON,
    language ENUM('fr', 'en', 'es') DEFAULT 'fr',
    timezone VARCHAR(50) DEFAULT 'Europe/Paris',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

### 🔧 **SYSTEM_SETTING** - Configuration système
```sql
CREATE TABLE system_setting (
    id INT PRIMARY KEY AUTO_INCREMENT,
    `key` VARCHAR(255) NOT NULL UNIQUE,
    value TEXT NOT NULL,
    type ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by_keycloak_id VARCHAR(255) NOT NULL
);
```

## 🔗 Intégration Keycloak

### Mapping des Rôles Keycloak
```json
{
  "ROLE_ADMIN": "Administrateur système",
  "ROLE_MEDECIN": "Médecin", 
  "ROLE_INFIRMIER": "Infirmier(e)",
  "ROLE_AIDE_SOIGNANT": "Aide-soignant(e)",
  "ROLE_FAMILLE": "Membre de la famille",
  "ROLE_BENEVOLE": "Bénévole"
}
```

### Champs Keycloak Utilisés
- **user_id** : Identifiant unique UUID
- **username** : Nom d'utilisateur
- **email** : Email de connexion
- **first_name, last_name** : Nom/Prénom
- **realm_access.roles** : Rôles assignés

## 📈 Index et Performance

### Index Recommandés
```sql
-- Patient
CREATE INDEX idx_patient_created_by ON patient(created_by_keycloak_id);
CREATE INDEX idx_patient_active ON patient(is_active);

-- Care Circle
CREATE INDEX idx_care_circle_patient ON care_circle(patient_id);
CREATE INDEX idx_care_circle_member_user ON care_circle_member(keycloak_user_id);
CREATE INDEX idx_care_circle_member_circle ON care_circle_member(care_circle_id);

-- Appointments
CREATE INDEX idx_appointment_patient ON appointment(patient_id);
CREATE INDEX idx_appointment_datetime ON appointment(start_datetime);
CREATE INDEX idx_appointment_status ON appointment(status);

-- Liaison Notes
CREATE INDEX idx_liaison_note_patient ON liaison_note(patient_id);
CREATE INDEX idx_liaison_note_event_date ON liaison_note(event_datetime);
CREATE INDEX idx_liaison_note_type ON liaison_note(type);

-- Notifications
CREATE INDEX idx_notification_recipient ON notification(recipient_keycloak_id);
CREATE INDEX idx_notification_read ON notification(is_read);
CREATE INDEX idx_notification_created ON notification(created_at);

-- Activity Log
CREATE INDEX idx_activity_log_patient ON activity_log(patient_id);
CREATE INDEX idx_activity_log_actor ON activity_log(actor_keycloak_id);
CREATE INDEX idx_activity_log_created ON activity_log(created_at);
```

## 🛡️ Sécurité et Contrôle d'Accès

### Règles de Sécurité
1. **Isolation par Patient** : Chaque utilisateur ne voit que les patients de ses cercles
2. **Permissions Granulaires** : read/write/admin par cercle de soins
3. **Audit Complet** : Traçabilité de toutes les actions
4. **Chiffrement** : Données sensibles chiffrées au niveau applicatif
5. **Anonymisation** : Possibilité d'anonymiser les données

### Contrôles API Platform
```php
// Exemple pour les notes de liaison
#[ApiResource(
    operations: [
        new GetCollection(security: "user.getCareCircles() intersect object.getCareCircles()"),
        new Post(security: "is_granted('WRITE', object.getCareCircle())"),
        new Put(security: "is_granted('WRITE', object) or object.getCreatedBy() == user.getId()"),
    ]
)]
```

## 🚀 Évolutions Futures

### Phase 2
- **Télémédecine** : Intégration vidéo
- **IA Prédictive** : Alertes intelligentes
- **IoT Médical** : Capteurs connectés
- **Géolocalisation** : Suivi des déplacements

### Phase 3
- **Blockchain** : Traçabilité médicale
- **Analytics** : Tableaux de bord avancés
- **API Tiers** : Intégration hôpitaux/pharmacies
- **Mobile App** : Application native

---

**🎯 Cette modélisation couvre l'ensemble des besoins identifiés dans le dashboard frontend tout en respectant l'architecture Keycloak pour la gestion des utilisateurs et rôles.**