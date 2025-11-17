-- ===================================================================
-- MYSQL FUNCTION: Calculate Total Lifetime Benefits for a Person
-- ===================================================================

USE SSA_Database;

-- Drop function if it exists
DROP FUNCTION IF EXISTS fn_GetTotalLifetimeBenefits;

-- Create function to calculate total lifetime benefits for a person
DELIMITER //
CREATE FUNCTION fn_GetTotalLifetimeBenefits(person_ssn CHAR(9))
RETURNS DECIMAL(12,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE total_benefits DECIMAL(12,2) DEFAULT 0.00;
    DECLARE months_count INT DEFAULT 0;
    
    -- Calculate total benefits by summing monthly amounts multiplied by duration in months
    SELECT 
        COALESCE(SUM(
            br.Monthly_Amount * 
            CASE 
                WHEN br.End_Date IS NULL THEN 
                    TIMESTAMPDIFF(MONTH, br.Start_Date, CURDATE())
                ELSE 
                    TIMESTAMPDIFF(MONTH, br.Start_Date, br.End_Date)
            END
        ), 0.00)
    INTO total_benefits
    FROM BENEFITS_RECORD br
    WHERE br.SSN = person_ssn
    AND br.Status IN ('Active', 'Closed'); -- Include both active and closed benefits
    
    RETURN total_benefits;
END//
DELIMITER ;

-- ===================================================================
-- ADDITIONAL UTILITY FUNCTIONS
-- ===================================================================

-- Function to calculate person's age
DROP FUNCTION IF EXISTS fn_GetPersonAge;

DELIMITER //
CREATE FUNCTION fn_GetPersonAge(person_ssn CHAR(9))
RETURNS INT
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE person_age INT DEFAULT 0;
    
    SELECT 
        TIMESTAMPDIFF(YEAR, p.Date_of_Birth, CURDATE())
    INTO person_age
    FROM PERSON p
    WHERE p.SSN = person_ssn;
    
    RETURN COALESCE(person_age, 0);
END//
DELIMITER ;

-- Function to check if person is eligible for retirement benefits
DROP FUNCTION IF EXISTS fn_IsEligibleForRetirement;

DELIMITER //
CREATE FUNCTION fn_IsEligibleForRetirement(person_ssn CHAR(9))
RETURNS BOOLEAN
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE is_eligible BOOLEAN DEFAULT FALSE;
    DECLARE person_age INT DEFAULT 0;
    
    -- Get person's current age
    SELECT fn_GetPersonAge(person_ssn) INTO person_age;
    
    -- Check if person is 62 or older (minimum retirement age)
    IF person_age >= 62 THEN
        SET is_eligible = TRUE;
    END IF;
    
    RETURN is_eligible;
END//
DELIMITER ;

-- ===================================================================
-- TEST THE FUNCTIONS
-- ===================================================================

-- Test queries to demonstrate the functions
SELECT 'Functions created successfully!' AS Status;

-- Example usage (uncomment to test with actual data):
-- SELECT 
--     p.SSN,
--     CONCAT(p.First_Name, ' ', p.Last_Name) AS Name,
--     fn_GetPersonAge(p.SSN) AS Age,
--     fn_IsEligibleForRetirement(p.SSN) AS Eligible_For_Retirement,
--     fn_GetTotalLifetimeBenefits(p.SSN) AS Total_Lifetime_Benefits
-- FROM PERSON p
-- LIMIT 5;