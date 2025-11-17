USE SSA_Database;

-- Grant additional permissions to ssa_clerk for JOIN queries
GRANT SELECT ON SSA_Database.SSA TO 'ssa_clerk'@'localhost';
GRANT SELECT ON SSA_Database.EMPLOYER TO 'ssa_clerk'@'localhost';

-- Grant additional permissions to benefits_processor for JOIN queries  
GRANT SELECT ON SSA_Database.SSA TO 'benefits_processor'@'localhost';
GRANT SELECT, INSERT, UPDATE ON SSA_Database.EMPLOYMENT_RECORD TO 'benefits_processor'@'localhost';
GRANT SELECT ON SSA_Database.EMPLOYER TO 'benefits_processor'@'localhost';
GRANT SELECT ON SSA_Database.DEPENDENT_BENEFICIARY TO 'benefits_processor'@'localhost';
GRANT SELECT ON SSA_Database.HEALTHCARE_MEDICARE_LINK TO 'benefits_processor'@'localhost';

-- Apply all changes
FLUSH PRIVILEGES;

SELECT 'Additional permissions granted successfully!' AS Status;

-- Check clerk privileges
SHOW GRANTS FOR 'ssa_clerk'@'localhost';

-- Check benefits processor privileges
SHOW GRANTS FOR 'benefits_processor'@'localhost';

