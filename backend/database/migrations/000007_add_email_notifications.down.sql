-- Migration: Remove Email Notifications
-- Down migration for 000007_add_email_notifications

DROP TABLE IF EXISTS email_preferences;
DROP TABLE IF EXISTS email_templates;
DROP TABLE IF EXISTS email_queue;
