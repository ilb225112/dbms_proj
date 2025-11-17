-- ===================================================================
-- Fix Database User Permissions
-- Run this script to grant necessary permissions for JOIN queries
-- ===================================================================

USE SSA_Database;

-- Grant SSA table access to clerk
GRANT SELECT ON SSA_Database.SSA TO 'ssa_clerk'@'localhost';

-- Grant EMPLOYER table access to clerk 
GRANT SELECT ON SSA_Database.EMPLOYER TO 'ssa_clerk'@'localhost';

-- Grant SSA table access to benefits processor 
GRANT SELECT ON SSA_Database.SSA TO 'benefits_processor'@'localhost';

-- Apply all changes
FLUSH PRIVILEGES;

-- Display success message
SELECT 'Database permissions fixed successfully!' AS Status;
