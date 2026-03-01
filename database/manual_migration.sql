-- ============================================================
-- Manual Migration SQL for Sharmindar CRM
-- Generated: 2026-03-01
-- 
-- INSTRUCTIONS:
-- 1. Open phpMyAdmin on your server
-- 2. Select your database: yjdbnzte_crm
-- 3. Click the "SQL" tab
-- 4. Paste the relevant sections below and click "Go"
--
-- NOTE: The core Krayin CRM tables (users, persons, etc.) are 
-- created by the krayin-install command. If you already ran that 
-- on the server, you only need SECTION B (Custom Tables).
-- If the database is completely empty, run SECTION A first,
-- then SECTION B.
-- ============================================================


-- ============================================================
-- SECTION A: Laravel Framework Tables
-- (Skip if these already exist from krayin-install)
-- ============================================================

-- 1. failed_jobs
CREATE TABLE IF NOT EXISTS `failed_jobs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` VARCHAR(255) NOT NULL,
    `connection` TEXT NOT NULL,
    `queue` TEXT NOT NULL,
    `payload` LONGTEXT NOT NULL,
    `exception` LONGTEXT NOT NULL,
    `failed_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. personal_access_tokens
CREATE TABLE IF NOT EXISTS `personal_access_tokens` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `tokenable_type` VARCHAR(255) NOT NULL,
    `tokenable_id` BIGINT UNSIGNED NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `token` VARCHAR(64) NOT NULL,
    `abilities` TEXT NULL DEFAULT NULL,
    `last_used_at` TIMESTAMP NULL DEFAULT NULL,
    `expires_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
    KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`, `tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. job_batches
CREATE TABLE IF NOT EXISTS `job_batches` (
    `id` VARCHAR(255) NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `total_jobs` INT NOT NULL,
    `pending_jobs` INT NOT NULL,
    `failed_jobs` INT NOT NULL,
    `failed_job_ids` TEXT NOT NULL,
    `options` MEDIUMTEXT NULL DEFAULT NULL,
    `cancelled_at` INT NULL DEFAULT NULL,
    `created_at` INT NOT NULL,
    `finished_at` INT NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. jobs
CREATE TABLE IF NOT EXISTS `jobs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `queue` VARCHAR(255) NOT NULL,
    `payload` LONGTEXT NOT NULL,
    `attempts` TINYINT UNSIGNED NOT NULL,
    `reserved_at` INT UNSIGNED NULL DEFAULT NULL,
    `available_at` INT UNSIGNED NOT NULL,
    `created_at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. notifications
CREATE TABLE IF NOT EXISTS `notifications` (
    `id` CHAR(36) NOT NULL,
    `type` VARCHAR(255) NOT NULL,
    `notifiable_type` VARCHAR(255) NOT NULL,
    `notifiable_id` BIGINT UNSIGNED NOT NULL,
    `data` TEXT NOT NULL,
    `read_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`, `notifiable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- SECTION B: Custom Sharmindar CRM Tables
-- (Run these in ORDER - they have foreign key dependencies)
-- ============================================================

-- 1. projects table
CREATE TABLE IF NOT EXISTS `projects` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(255) NOT NULL,
    `description` TEXT NULL DEFAULT NULL,
    `status` ENUM('not_started', 'in_progress', 'on_hold', 'completed') NOT NULL DEFAULT 'not_started',
    `start_date` DATE NULL DEFAULT NULL,
    `end_date` DATE NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Add extra fields to projects table
ALTER TABLE `projects`
    ADD COLUMN `client_id` INT UNSIGNED NULL DEFAULT NULL AFTER `description`,
    ADD COLUMN `project_type` VARCHAR(255) NULL DEFAULT NULL AFTER `client_id`,
    ADD COLUMN `expected_end_date` DATE NULL DEFAULT NULL AFTER `end_date`,
    ADD COLUMN `actual_end_date` DATE NULL DEFAULT NULL AFTER `expected_end_date`,
    ADD COLUMN `manager_id` INT UNSIGNED NULL DEFAULT NULL AFTER `actual_end_date`,
    ADD COLUMN `owner_id` INT UNSIGNED NULL DEFAULT NULL AFTER `manager_id`,
    ADD COLUMN `priority` VARCHAR(255) NULL DEFAULT NULL AFTER `owner_id`,
    ADD COLUMN `team_type` VARCHAR(255) NULL DEFAULT NULL AFTER `priority`;

ALTER TABLE `projects`
    ADD CONSTRAINT `projects_client_id_foreign` FOREIGN KEY (`client_id`) REFERENCES `persons` (`id`) ON DELETE SET NULL,
    ADD CONSTRAINT `projects_manager_id_foreign` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
    ADD CONSTRAINT `projects_owner_id_foreign` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

-- 3. tasks table
CREATE TABLE IF NOT EXISTS `tasks` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `title` VARCHAR(255) NOT NULL,
    `description` TEXT NULL DEFAULT NULL,
    `project_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `status` ENUM('pending', 'in_progress', 'completed') NOT NULL DEFAULT 'pending',
    `priority` ENUM('low', 'medium', 'high') NOT NULL DEFAULT 'medium',
    `due_date` DATE NULL DEFAULT NULL,
    `assigned_to` INT UNSIGNED NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `tasks_project_id_foreign` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL,
    CONSTRAINT `tasks_assigned_to_foreign` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. timesheets table
CREATE TABLE IF NOT EXISTS `timesheets` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `project_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `task_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `date` DATE NOT NULL,
    `hours` DECIMAL(5, 2) NOT NULL,
    `description` TEXT NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `timesheets_project_id_foreign` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE SET NULL,
    CONSTRAINT `timesheets_task_id_foreign` FOREIGN KEY (`task_id`) REFERENCES `tasks` (`id`) ON DELETE SET NULL,
    CONSTRAINT `timesheets_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. payments table
DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `invoice_id` VARCHAR(255) NOT NULL,
    `project_id` BIGINT UNSIGNED NOT NULL,
    `invoice_date` DATE NOT NULL,
    `invoice_amount` DECIMAL(12, 4) NOT NULL DEFAULT 0.0000,
    `due_date` DATE NULL DEFAULT NULL,
    `payment_status` VARCHAR(255) NOT NULL DEFAULT 'pending',
    `payment_received_date` DATE NULL DEFAULT NULL,
    `followup_owner_id` INT UNSIGNED NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `payments_project_id_foreign` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE,
    CONSTRAINT `payments_followup_owner_id_foreign` FOREIGN KEY (`followup_owner_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. audit_logs table
CREATE TABLE IF NOT EXISTS `audit_logs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` INT UNSIGNED NULL DEFAULT NULL,
    `user_name` VARCHAR(255) NULL DEFAULT NULL,
    `action` VARCHAR(255) NOT NULL,
    `method` VARCHAR(255) NOT NULL,
    `url` TEXT NOT NULL,
    `ip_address` VARCHAR(255) NOT NULL,
    `user_agent` TEXT NULL DEFAULT NULL,
    `payload` JSON NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    CONSTRAINT `audit_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. proposals table
CREATE TABLE IF NOT EXISTS `proposals` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `proposal_id` VARCHAR(255) NOT NULL,
    `project_id` BIGINT UNSIGNED NOT NULL,
    `person_id` INT UNSIGNED NOT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `proposal_date` DATE NOT NULL,
    `value` DECIMAL(12, 4) NOT NULL DEFAULT 0.0000,
    `status` VARCHAR(255) NOT NULL DEFAULT 'draft',
    `ceo_approved_at` DATE NULL DEFAULT NULL,
    `manager_approved_at` DATE NULL DEFAULT NULL,
    `shared_with_client_at` DATE NULL DEFAULT NULL,
    `client_signed_at` DATE NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `proposals_proposal_id_unique` (`proposal_id`),
    CONSTRAINT `proposals_project_id_foreign` FOREIGN KEY (`project_id`) REFERENCES `projects` (`id`) ON DELETE CASCADE,
    CONSTRAINT `proposals_person_id_foreign` FOREIGN KEY (`person_id`) REFERENCES `persons` (`id`) ON DELETE CASCADE,
    CONSTRAINT `proposals_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- SECTION C: Laravel Migrations Tracking Table
-- (Records which migrations have been run)
-- ============================================================

-- Insert migration records so Laravel knows these have been run
-- Only run this if the 'migrations' table already exists
INSERT INTO `migrations` (`migration`, `batch`) VALUES
('2019_08_19_000000_create_failed_jobs_table', 1),
('2019_12_14_000001_create_personal_access_tokens_table', 1),
('2024_09_09_094040_create_job_batches_table', 1),
('2024_09_09_094042_create_jobs_table', 1),
('2026_02_19_100001_create_projects_table', 1),
('2026_02_19_100002_create_tasks_table', 1),
('2026_02_19_100003_create_timesheets_table', 1),
('2026_02_24_173000_create_payments_table', 1),
('2026_02_24_220811_create_notifications_table', 1),
('2026_02_24_222221_create_audit_logs_table', 1),
('2026_02_25_100000_add_extra_fields_to_projects_table', 1),
('2026_02_25_110000_create_proposals_table', 1);
