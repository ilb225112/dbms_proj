-- ============================
-- Create Different Privilege Levels
-- ============================

-- 1. Admin user - Full privileges
CREATE USER 'ssa_admin'@'localhost' IDENTIFIED BY 'Admin@123';
GRANT ALL PRIVILEGES ON SSA_Database.* TO 'ssa_admin'@'localhost';

-- 2. Clerk user - Limited table and view privileges
CREATE USER 'ssa_clerk'@'localhost' IDENTIFIED BY 'Clerk@123';
GRANT SELECT, INSERT, UPDATE ON SSA_Database.PERSON TO 'ssa_clerk'@'localhost';
GRANT SELECT, INSERT, UPDATE ON SSA_Database.EMPLOYMENT_RECORD TO 'ssa_clerk'@'localhost';
GRANT SELECT ON SSA_Database.vw_active_persons TO 'ssa_clerk'@'localhost';
GRANT SELECT ON SSA_Database.vw_current_employment TO 'ssa_clerk'@'localhost';
GRANT SELECT ON SSA_Database.vw_payment_summary TO 'ssa_clerk'@'localhost';

-- 3. Viewer user - Read-only for entire database
CREATE USER 'ssa_viewer'@'localhost' IDENTIFIED BY 'Viewer@123';
GRANT SELECT ON SSA_Database.* TO 'ssa_viewer'@'localhost';

-- 4. Benefits Processor user - Limited access
CREATE USER 'benefits_processor'@'localhost' IDENTIFIED BY 'Benefits@123';
GRANT SELECT, INSERT, UPDATE ON SSA_Database.BENEFITS_RECORD TO 'benefits_processor'@'localhost';
GRANT SELECT ON SSA_Database.PERSON TO 'benefits_processor'@'localhost';

-- Apply all changes
FLUSH PRIVILEGES;
