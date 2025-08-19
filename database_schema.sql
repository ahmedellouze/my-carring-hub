-- ========================================
-- MY CARING HUB - DATABASE SCHEMA
-- ========================================
-- Base de données complète basée sur l'analyse du dashboard frontend
-- Utilisateurs et rôles gérés par Keycloak (externe)
-- ========================================

-- Configuration initiale
SET FOREIGN_KEY_CHECKS = 0;
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ========================================
-- 1. CORE ENTITIES - PATIENTS & CARE CIRCLES
-- ========================================

-- Table principale des patients
CREATE TABLE patient (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL COMMENT 'Prénom du patient',
    last_name VARCHAR(100) NOT NULL COMMENT 'Nom du patient',
    birth_date DATE COMMENT 'Date de naissance',
    email VARCHAR(255) COMMENT 'Email optionnel',
    phone VARCHAR(20) COMMENT 'Téléphone',
    address TEXT COMMENT 'Adresse complète',
    autonomy_level ENUM('autonome', 'partielle', 'dependant') DEFAULT 'autonome' COMMENT 'Niveau d\'autonomie',
    living_situation ENUM('domicile', 'ehpad', 'hopital', 'autre') DEFAULT 'domicile' COMMENT 'Situation de vie',
    medical_context TEXT COMMENT 'Contexte médical général',
    emergency_contact TEXT COMMENT 'Contact d\'urgence',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL COMMENT 'Créé par (référence Keycloak)',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE COMMENT 'Patient actif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Patients du système';

-- Cercles de soins
CREATE TABLE care_circle (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL COMMENT 'Nom du cercle de soin',
    description TEXT COMMENT 'Description du cercle',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL COMMENT 'Créé par (référence Keycloak)',
    is_active BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Cercles de soins par patient';

-- Membres des cercles de soins
CREATE TABLE care_circle_member (
    id INT PRIMARY KEY AUTO_INCREMENT,
    care_circle_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL COMMENT 'Référence utilisateur Keycloak',
    role_type ENUM('famille', 'professionnel', 'benevole') NOT NULL COMMENT 'Type de rôle',
    speciality ENUM('medecin', 'infirmier', 'aide_soignant', 'kinesitherapeute', 'fils', 'fille', 'conjoint', 'parent', 'autre') COMMENT 'Spécialité/Relation',
    permissions ENUM('read', 'write', 'admin') DEFAULT 'read' COMMENT 'Niveau de permissions',
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    notes TEXT COMMENT 'Notes sur le membre',
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id) ON DELETE CASCADE,
    UNIQUE KEY unique_member_circle (care_circle_id, keycloak_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Membres des cercles de soins';

-- ========================================
-- 2. AGENDA & APPOINTMENTS MODULE
-- ========================================

-- Rendez-vous et événements
CREATE TABLE appointment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    title VARCHAR(255) NOT NULL COMMENT 'Titre du RDV',
    description TEXT COMMENT 'Description détaillée',
    start_datetime DATETIME NOT NULL COMMENT 'Date/heure de début',
    end_datetime DATETIME NOT NULL COMMENT 'Date/heure de fin',
    type ENUM('rendez_vous', 'soin', 'visite', 'appel', 'urgence', 'medicament') NOT NULL COMMENT 'Type d\'événement',
    status ENUM('planifie', 'confirme', 'annule', 'reporte', 'realise') DEFAULT 'planifie' COMMENT 'Statut du RDV',
    participant_keycloak_id VARCHAR(255) COMMENT 'Participant principal (référence Keycloak)',
    location TEXT COMMENT 'Lieu du RDV',
    notes TEXT COMMENT 'Notes additionnelles',
    reminder_minutes INT DEFAULT 60 COMMENT 'Rappel en minutes avant',
    is_recurring BOOLEAN DEFAULT FALSE COMMENT 'RDV récurrent',
    recurring_pattern JSON COMMENT 'Configuration de récurrence',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE,
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Rendez-vous et événements';

-- Participants aux rendez-vous
CREATE TABLE appointment_participant (
    id INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL COMMENT 'Référence utilisateur Keycloak',
    participation_type ENUM('organisateur', 'participant', 'invite') DEFAULT 'participant',
    status ENUM('accepte', 'refuse', 'en_attente') DEFAULT 'en_attente',
    responded_at TIMESTAMP NULL,
    notes TEXT COMMENT 'Notes du participant',
    FOREIGN KEY (appointment_id) REFERENCES appointment(id) ON DELETE CASCADE,
    UNIQUE KEY unique_participant (appointment_id, keycloak_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Participants aux RDV';

-- ========================================
-- 3. LIAISON NOTES MODULE (CARNET DE LIAISON)
-- ========================================

-- Notes de liaison
CREATE TABLE liaison_note (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    title VARCHAR(255) NOT NULL COMMENT 'Titre de la note',
    content TEXT NOT NULL COMMENT 'Contenu de la note',
    type ENUM('soin', 'visite', 'medical', 'medicament', 'observation', 'urgence', 'administratif') NOT NULL COMMENT 'Type de note',
    priority ENUM('basse', 'normale', 'haute', 'urgente') DEFAULT 'normale' COMMENT 'Priorité',
    event_datetime DATETIME NOT NULL COMMENT 'Date/heure de l\'événement',
    tags TEXT COMMENT 'Tags séparés par virgule',
    mood_score TINYINT COMMENT 'Humeur du patient (1-5)',
    pain_score TINYINT COMMENT 'Niveau de douleur (1-10)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_pinned BOOLEAN DEFAULT FALSE COMMENT 'Note épinglée',
    is_archived BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE,
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Notes de liaison';

-- Pièces jointes des notes
CREATE TABLE liaison_note_attachment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    liaison_note_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('image', 'document', 'audio', 'video') NOT NULL,
    file_size INT NOT NULL COMMENT 'Taille en octets',
    mime_type VARCHAR(255),
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    uploaded_by_keycloak_id VARCHAR(255) NOT NULL,
    FOREIGN KEY (liaison_note_id) REFERENCES liaison_note(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pièces jointes des notes';

-- ========================================
-- 4. MEDICATION MODULE
-- ========================================

-- Médicaments
CREATE TABLE medication (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL COMMENT 'Nom du médicament',
    dosage VARCHAR(100) NOT NULL COMMENT 'Posologie',
    frequency VARCHAR(100) NOT NULL COMMENT 'Fréquence de prise',
    instructions TEXT COMMENT 'Instructions spéciales',
    start_date DATE NOT NULL COMMENT 'Date de début',
    end_date DATE NULL COMMENT 'Date de fin (optionnelle)',
    status ENUM('actif', 'arrete', 'suspendu') DEFAULT 'actif',
    prescribed_by VARCHAR(255) COMMENT 'Prescrit par',
    pharmacy_info TEXT COMMENT 'Informations pharmacie',
    side_effects TEXT COMMENT 'Effets secondaires observés',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Médicaments du patient';

-- Prises de médicaments
CREATE TABLE medication_intake (
    id INT PRIMARY KEY AUTO_INCREMENT,
    medication_id INT NOT NULL,
    scheduled_datetime DATETIME NOT NULL COMMENT 'Heure prévue',
    actual_datetime DATETIME NULL COMMENT 'Heure réelle de prise',
    status ENUM('pris', 'oublie', 'refuse', 'reporte', 'partiel') DEFAULT 'pris',
    quantity_taken DECIMAL(5,2) COMMENT 'Quantité prise',
    notes TEXT COMMENT 'Notes sur la prise',
    side_effects TEXT COMMENT 'Effets secondaires observés',
    recorded_by_keycloak_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medication_id) REFERENCES medication(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Prises de médicaments';

-- ========================================
-- 5. FAMILY WALL MODULE (MUR FAMILIAL)
-- ========================================

-- Publications familiales
CREATE TABLE family_post (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    care_circle_id INT NOT NULL,
    content TEXT NOT NULL COMMENT 'Contenu du post',
    type ENUM('message', 'photo', 'video', 'document', 'annonce', 'memoire') DEFAULT 'message',
    visibility ENUM('famille', 'professionnels', 'tous') DEFAULT 'tous',
    mood ENUM('tres_heureux', 'heureux', 'neutre', 'triste', 'inquiet') COMMENT 'Humeur associée',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_pinned BOOLEAN DEFAULT FALSE,
    likes_count INT DEFAULT 0,
    comments_count INT DEFAULT 0,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE,
    FOREIGN KEY (care_circle_id) REFERENCES care_circle(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Publications du mur familial';

-- Pièces jointes des posts
CREATE TABLE family_post_attachment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    filename VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type ENUM('image', 'video', 'document', 'audio') NOT NULL,
    file_size INT NOT NULL,
    mime_type VARCHAR(255),
    caption TEXT COMMENT 'Légende',
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (family_post_id) REFERENCES family_post(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Pièces jointes des posts';

-- Commentaires des posts
CREATE TABLE family_post_comment (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    parent_comment_id INT NULL COMMENT 'Pour les réponses',
    is_edited BOOLEAN DEFAULT FALSE,
    edited_at TIMESTAMP NULL,
    FOREIGN KEY (family_post_id) REFERENCES family_post(id) ON DELETE CASCADE,
    FOREIGN KEY (parent_comment_id) REFERENCES family_post_comment(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Commentaires des posts';

-- Likes des posts
CREATE TABLE family_post_like (
    id INT PRIMARY KEY AUTO_INCREMENT,
    family_post_id INT NOT NULL,
    keycloak_user_id VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (family_post_id) REFERENCES family_post(id) ON DELETE CASCADE,
    UNIQUE KEY unique_like (family_post_id, keycloak_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Likes des posts';

-- ========================================
-- 6. NOTIFICATIONS MODULE
-- ========================================

-- Notifications
CREATE TABLE notification (
    id INT PRIMARY KEY AUTO_INCREMENT,
    recipient_keycloak_id VARCHAR(255) NOT NULL COMMENT 'Destinataire (référence Keycloak)',
    type ENUM('appointment', 'medication', 'note', 'emergency', 'system', 'family_post', 'reminder') NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    priority ENUM('info', 'warning', 'urgent') DEFAULT 'info',
    data JSON COMMENT 'Données additionnelles',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_at TIMESTAMP NULL,
    expires_at TIMESTAMP NULL COMMENT 'Date d\'expiration',
    related_entity_type ENUM('appointment', 'liaison_note', 'family_post', 'medication', 'patient') NULL,
    related_entity_id INT NULL,
    action_url VARCHAR(500) COMMENT 'URL d\'action'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Notifications système';

-- Règles d'alerte automatiques
CREATE TABLE alert_rule (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL COMMENT 'Nom de la règle',
    trigger_type ENUM('medication_missed', 'no_activity', 'emergency_contact', 'vital_signs', 'appointment_missed') NOT NULL,
    conditions JSON NOT NULL COMMENT 'Conditions JSON',
    actions JSON NOT NULL COMMENT 'Actions JSON',
    is_active BOOLEAN DEFAULT TRUE,
    last_triggered TIMESTAMP NULL,
    trigger_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by_keycloak_id VARCHAR(255) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Règles d\'alerte automatiques';

-- ========================================
-- 7. DOCUMENT MANAGEMENT MODULE
-- ========================================

-- Documents
CREATE TABLE document (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    name VARCHAR(255) NOT NULL COMMENT 'Nom du document',
    type ENUM('medical', 'administrative', 'photo', 'rapport', 'ordonnance', 'resultat_examen') NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_size INT NOT NULL,
    mime_type VARCHAR(255),
    description TEXT,
    document_date DATE COMMENT 'Date du document',
    uploaded_by_keycloak_id VARCHAR(255) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    access_level ENUM('famille', 'professionnels', 'admin', 'tous') DEFAULT 'tous',
    is_archived BOOLEAN DEFAULT FALSE,
    version_number INT DEFAULT 1,
    original_document_id INT NULL COMMENT 'Document original pour versioning',
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE,
    FOREIGN KEY (original_document_id) REFERENCES document(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Documents patients';

-- ========================================
-- 8. VITAL SIGNS & HEALTH METRICS
-- ========================================

-- Signes vitaux et métriques de santé
CREATE TABLE health_metric (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    type ENUM('tension', 'poids', 'temperature', 'glycemie', 'saturation', 'frequence_cardiaque', 'douleur') NOT NULL,
    value DECIMAL(10,2) NOT NULL,
    unit VARCHAR(20) NOT NULL COMMENT 'Unité de mesure',
    measured_at DATETIME NOT NULL,
    notes TEXT COMMENT 'Notes sur la mesure',
    measured_by_keycloak_id VARCHAR(255) NOT NULL,
    device_info VARCHAR(255) COMMENT 'Appareil de mesure',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Signes vitaux et métriques santé';

-- ========================================
-- 9. AUDIT & ACTIVITY LOG
-- ========================================

-- Logs d'activité
CREATE TABLE activity_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NULL,
    actor_keycloak_id VARCHAR(255) NOT NULL COMMENT 'Utilisateur qui fait l\'action',
    action ENUM('create', 'update', 'delete', 'view', 'download', 'login', 'logout') NOT NULL,
    entity_type ENUM('patient', 'appointment', 'liaison_note', 'document', 'medication', 'family_post', 'care_circle') NOT NULL,
    entity_id INT NOT NULL,
    old_values JSON COMMENT 'Anciennes valeurs',
    new_values JSON COMMENT 'Nouvelles valeurs',
    description TEXT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    session_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patient(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Logs d\'activité et audit';

-- ========================================
-- 10. USER PREFERENCES & SYSTEM SETTINGS
-- ========================================

-- Préférences utilisateur
CREATE TABLE user_preferences (
    id INT PRIMARY KEY AUTO_INCREMENT,
    keycloak_user_id VARCHAR(255) NOT NULL UNIQUE COMMENT 'Référence utilisateur Keycloak',
    notification_settings JSON COMMENT 'Préférences notifications',
    display_settings JSON COMMENT 'Préférences affichage',
    language ENUM('fr', 'en', 'es', 'ar') DEFAULT 'fr',
    timezone VARCHAR(50) DEFAULT 'Europe/Paris',
    theme ENUM('light', 'dark', 'auto') DEFAULT 'light',
    avatar_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Préférences utilisateur';

-- Configuration système
CREATE TABLE system_setting (
    id INT PRIMARY KEY AUTO_INCREMENT,
    `key` VARCHAR(255) NOT NULL UNIQUE COMMENT 'Clé de configuration',
    value TEXT NOT NULL COMMENT 'Valeur',
    type ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE COMMENT 'Visible côté frontend',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by_keycloak_id VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Configuration système';

-- ========================================
-- INDEX CREATION FOR PERFORMANCE
-- ========================================

-- Patient indexes
CREATE INDEX idx_patient_created_by ON patient(created_by_keycloak_id);
CREATE INDEX idx_patient_active ON patient(is_active);
CREATE INDEX idx_patient_name ON patient(last_name, first_name);

-- Care Circle indexes
CREATE INDEX idx_care_circle_patient ON care_circle(patient_id);
CREATE INDEX idx_care_circle_member_user ON care_circle_member(keycloak_user_id);
CREATE INDEX idx_care_circle_member_circle ON care_circle_member(care_circle_id);
CREATE INDEX idx_care_circle_member_active ON care_circle_member(is_active);

-- Appointment indexes
CREATE INDEX idx_appointment_patient ON appointment(patient_id);
CREATE INDEX idx_appointment_datetime ON appointment(start_datetime);
CREATE INDEX idx_appointment_status ON appointment(status);
CREATE INDEX idx_appointment_participant ON appointment(participant_keycloak_id);
CREATE INDEX idx_appointment_circle ON appointment(care_circle_id);

-- Liaison Note indexes
CREATE INDEX idx_liaison_note_patient ON liaison_note(patient_id);
CREATE INDEX idx_liaison_note_event_date ON liaison_note(event_datetime);
CREATE INDEX idx_liaison_note_type ON liaison_note(type);
CREATE INDEX idx_liaison_note_created_by ON liaison_note(created_by_keycloak_id);
CREATE INDEX idx_liaison_note_pinned ON liaison_note(is_pinned);

-- Medication indexes
CREATE INDEX idx_medication_patient ON medication(patient_id);
CREATE INDEX idx_medication_status ON medication(status);
CREATE INDEX idx_medication_dates ON medication(start_date, end_date);
CREATE INDEX idx_medication_intake_med ON medication_intake(medication_id);
CREATE INDEX idx_medication_intake_schedule ON medication_intake(scheduled_datetime);

-- Family Post indexes
CREATE INDEX idx_family_post_patient ON family_post(patient_id);
CREATE INDEX idx_family_post_circle ON family_post(care_circle_id);
CREATE INDEX idx_family_post_created ON family_post(created_at);
CREATE INDEX idx_family_post_visibility ON family_post(visibility);
CREATE INDEX idx_family_post_comment_post ON family_post_comment(family_post_id);

-- Notification indexes
CREATE INDEX idx_notification_recipient ON notification(recipient_keycloak_id);
CREATE INDEX idx_notification_read ON notification(is_read);
CREATE INDEX idx_notification_created ON notification(created_at);
CREATE INDEX idx_notification_type ON notification(type);
CREATE INDEX idx_notification_priority ON notification(priority);

-- Activity Log indexes
CREATE INDEX idx_activity_log_patient ON activity_log(patient_id);
CREATE INDEX idx_activity_log_actor ON activity_log(actor_keycloak_id);
CREATE INDEX idx_activity_log_created ON activity_log(created_at);
CREATE INDEX idx_activity_log_entity ON activity_log(entity_type, entity_id);

-- Document indexes
CREATE INDEX idx_document_patient ON document(patient_id);
CREATE INDEX idx_document_type ON document(type);
CREATE INDEX idx_document_date ON document(document_date);
CREATE INDEX idx_document_uploaded_by ON document(uploaded_by_keycloak_id);

-- Health Metric indexes
CREATE INDEX idx_health_metric_patient ON health_metric(patient_id);
CREATE INDEX idx_health_metric_type ON health_metric(type);
CREATE INDEX idx_health_metric_measured ON health_metric(measured_at);

-- ========================================
-- INITIAL DATA INSERTION
-- ========================================

-- Configuration système par défaut
INSERT INTO system_setting (`key`, value, type, description, is_public) VALUES
('app_name', 'My Caring Hub', 'string', 'Nom de l\'application', TRUE),
('app_version', '1.0.0', 'string', 'Version de l\'application', TRUE),
('maintenance_mode', 'false', 'boolean', 'Mode maintenance', FALSE),
('max_file_size', '10485760', 'number', 'Taille max fichier (10MB)', FALSE),
('allowed_file_types', '["jpg","jpeg","png","pdf","doc","docx","mp4","mp3"]', 'json', 'Types de fichiers autorisés', FALSE),
('notification_retention_days', '90', 'number', 'Rétention des notifications (jours)', FALSE),
('activity_log_retention_days', '365', 'number', 'Rétention des logs (jours)', FALSE),
('timezone_default', 'Europe/Paris', 'string', 'Fuseau horaire par défaut', TRUE),
('language_default', 'fr', 'string', 'Langue par défaut', TRUE);

-- Réactivation des contraintes
SET FOREIGN_KEY_CHECKS = 1;

-- ========================================
-- VIEWS FOR COMMON QUERIES
-- ========================================

-- Vue des patients avec statistiques
CREATE VIEW patient_with_stats AS
SELECT 
    p.*,
    COUNT(DISTINCT cc.id) as care_circles_count,
    COUNT(DISTINCT a.id) as appointments_count,
    COUNT(DISTINCT ln.id) as notes_count,
    COUNT(DISTINCT m.id) as medications_count,
    MAX(ln.created_at) as last_note_date,
    MAX(a.start_datetime) as next_appointment_date
FROM patient p
LEFT JOIN care_circle cc ON p.id = cc.patient_id AND cc.is_active = TRUE
LEFT JOIN appointment a ON p.id = a.patient_id AND a.start_datetime > NOW()
LEFT JOIN liaison_note ln ON p.id = ln.patient_id
LEFT JOIN medication m ON p.id = m.patient_id AND m.status = 'actif'
WHERE p.is_active = TRUE
GROUP BY p.id;

-- Vue des notifications non lues par utilisateur
CREATE VIEW unread_notifications_summary AS
SELECT 
    recipient_keycloak_id,
    COUNT(*) as total_unread,
    COUNT(CASE WHEN priority = 'urgent' THEN 1 END) as urgent_count,
    COUNT(CASE WHEN priority = 'warning' THEN 1 END) as warning_count,
    COUNT(CASE WHEN priority = 'info' THEN 1 END) as info_count,
    MIN(created_at) as oldest_notification,
    MAX(created_at) as newest_notification
FROM notification
WHERE is_read = FALSE AND (expires_at IS NULL OR expires_at > NOW())
GROUP BY recipient_keycloak_id;

COMMIT;