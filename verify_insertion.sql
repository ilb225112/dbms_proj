-- Display summary of inserted data
SELECT 'Data Insertion Complete!' AS Status;

SELECT '--- TABLE COUNTS ---' AS Info;
SELECT 'SSA Offices' AS Table_Name, COUNT(*) AS Row_Count FROM SSA
UNION ALL SELECT 'Employers', COUNT(*) FROM EMPLOYER
UNION ALL SELECT 'Persons', COUNT(*) FROM PERSON
UNION ALL SELECT 'Works_For Relationships', COUNT(*) FROM WORKS_FOR
UNION ALL SELECT 'Employment Records', COUNT(*) FROM EMPLOYMENT_RECORD
UNION ALL SELECT 'Payment Records', COUNT(*) FROM PAYMENT_CONTRIBUTION_RECORD
UNION ALL SELECT 'Medicare Coverage', COUNT(*) FROM HEALTHCARE_MEDICARE_LINK
UNION ALL SELECT 'Benefits Records', COUNT(*) FROM BENEFITS_RECORD
UNION ALL SELECT 'Dependents', COUNT(*) FROM DEPENDENT_BENEFICIARY
UNION ALL SELECT 'Death Records', COUNT(*) FROM DEATH_RECORD
UNION ALL SELECT 'Audit Logs', COUNT(*) FROM AUDIT_LOG;

-- ===================================================================
-- SAMPLE VERIFICATION QUERIES (For Review Demonstration)
-- ===================================================================

-- Query 1: Person Summary by Region
SELECT '--- PERSONS BY REGION ---' AS Info;
SELECT 
    s.Region_Code,
    COUNT(*) AS Total_Persons,
    SUM(CASE WHEN p.Status = 'Active' THEN 1 ELSE 0 END) AS Active,
    SUM(CASE WHEN p.Status = 'Inactive' THEN 1 ELSE 0 END) AS Inactive,
    SUM(CASE WHEN p.Status = 'Deceased' THEN 1 ELSE 0 END) AS Deceased
FROM PERSON p
JOIN SSA s ON p.Office_ID = s.Office_ID
GROUP BY s.Region_Code
ORDER BY Total_Persons DESC;

-- Query 2: Employment by Industry
SELECT '--- EMPLOYMENT BY INDUSTRY ---' AS Info;
SELECT 
    e.Industry_Type,
    COUNT(DISTINCT wf.SSN) AS Employee_Count,
    COUNT(DISTINCT e.Employer_ID) AS Employer_Count
FROM EMPLOYER e
LEFT JOIN WORKS_FOR wf ON e.Employer_ID = wf.Employer_ID
GROUP BY e.Industry_Type
ORDER BY Employee_Count DESC;

-- Query 3: Active Benefits Summary
SELECT '--- ACTIVE BENEFITS SUMMARY ---' AS Info;
SELECT 
    Benefit_Type,
    COUNT(*) AS Total_Recipients,
    SUM(Monthly_Amount) AS Total_Monthly_Payout,
    AVG(Monthly_Amount) AS Average_Benefit,
    MIN(Monthly_Amount) AS Min_Benefit,
    MAX(Monthly_Amount) AS Max_Benefit
FROM BENEFITS_RECORD
WHERE Status = 'Active'
GROUP BY Benefit_Type;

-- Query 4: Payment Contributions by Month
SELECT '--- PAYMENT CONTRIBUTIONS (2024) ---' AS Info;
SELECT 
    MONTH(Payment_Date) AS Month,
    COUNT(*) AS Total_Payments,
    SUM(Employer_Contribution) AS Total_Employer_Contribution,
    SUM(Social_Security_Tax_Amount) AS Total_SS_Tax,
    SUM(Medicare_Tax_Amount) AS Total_Medicare_Tax,
    SUM(Employer_Contribution + Social_Security_Tax_Amount + Medicare_Tax_Amount) AS Grand_Total
FROM PAYMENT_CONTRIBUTION_RECORD
WHERE YEAR(Payment_Date) = 2024
GROUP BY MONTH(Payment_Date)
ORDER BY Month;

-- Query 5: Top Contributing Employers
SELECT '--- TOP 5 CONTRIBUTING EMPLOYERS ---' AS Info;
SELECT 
    e.Company_Name,
    e.Industry_Type,
    COUNT(pcr.Payment_ID) AS Payment_Count,
    SUM(pcr.Employer_Contribution) AS Total_Contribution,
    AVG(pcr.Employer_Contribution) AS Average_Contribution
FROM EMPLOYER e
JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON e.Employer_ID = pcr.Employer_ID
GROUP BY e.Employer_ID
ORDER BY Total_Contribution DESC
LIMIT 5;

-- Query 6: Persons with Multiple Jobs
SELECT '--- PERSONS WITH MULTIPLE EMPLOYERS ---' AS Info;
SELECT 
    p.SSN,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Name,
    COUNT(wf.Employer_ID) AS Number_of_Jobs,
    GROUP_CONCAT(e.Company_Name SEPARATOR ' | ') AS Employers
FROM PERSON p
JOIN WORKS_FOR wf ON p.SSN = wf.SSN
JOIN EMPLOYER e ON wf.Employer_ID = e.Employer_ID
GROUP BY p.SSN
HAVING COUNT(wf.Employer_ID) > 1;

-- Query 7: Medicare Coverage Statistics
SELECT '--- MEDICARE COVERAGE STATISTICS ---' AS Info;
SELECT 
    Coverage_Type,
    COUNT(*) AS Total_Enrollees,
    COUNT(CASE WHEN End_Date IS NULL THEN 1 END) AS Active_Coverage,
    AVG(Premium_Amount) AS Average_Premium
FROM HEALTHCARE_MEDICARE_LINK
GROUP BY Coverage_Type
ORDER BY Total_Enrollees DESC;

-- Query 8: Dependent Statistics
SELECT '--- DEPENDENT STATISTICS ---' AS Info;
SELECT 
    Relationship_Type,
    COUNT(*) AS Total_Dependents,
    SUM(CASE WHEN Eligibility_Status = TRUE THEN 1 ELSE 0 END) AS Eligible,
    ROUND(AVG(TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE())), 1) AS Average_Age
FROM DEPENDENT_BENEFICIARY
GROUP BY Relationship_Type
ORDER BY Total_Dependents DESC;

-- Query 9: Recent Audit Activity
SELECT '--- RECENT AUDIT ACTIVITY (Last 10 Entries) ---' AS Info;
SELECT 
    a.Log_ID,
    a.SSN,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Person_Name,
    a.Action_Type,
    a.User_System_ID,
    a.Timestamp,
    s.Region_Code
FROM AUDIT_LOG a
LEFT JOIN PERSON p ON a.SSN = p.SSN
JOIN SSA s ON a.Office_ID = s.Office_ID
ORDER BY a.Timestamp DESC
LIMIT 10;

-- Query 10: Comprehensive Person View (Using View)
SELECT '--- SAMPLE ACTIVE PERSONS (Using View) ---' AS Info;
SELECT * FROM vw_Active_Persons LIMIT 5;

-- ===================================================================
-- ADDITIONAL USEFUL STATISTICS FOR REVIEW
-- ===================================================================

-- Age Distribution
SELECT '--- AGE DISTRIBUTION ---' AS Info;
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) < 30 THEN 'Under 30'
        WHEN TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) BETWEEN 30 AND 40 THEN '30-40'
        WHEN TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) BETWEEN 41 AND 50 THEN '41-50'
        WHEN TIMESTAMPDIFF(YEAR, Date_of_Birth, CURDATE()) BETWEEN 51 AND 60 THEN '51-60'
        ELSE '61+'
    END AS Age_Group,
    COUNT(*) AS Person_Count
FROM PERSON
WHERE Status = 'Active'
GROUP BY Age_Group
ORDER BY 
    CASE Age_Group
        WHEN 'Under 30' THEN 1
        WHEN '30-40' THEN 2
        WHEN '41-50' THEN 3
        WHEN '51-60' THEN 4
        ELSE 5
    END;

-- Gender Distribution
SELECT '--- GENDER DISTRIBUTION ---' AS Info;
SELECT 
    Gender,
    COUNT(*) AS Count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM PERSON), 2) AS Percentage
FROM PERSON
GROUP BY Gender;

-- Employment Status
SELECT '--- EMPLOYMENT STATUS ---' AS Info;
SELECT 
    CASE 
        WHEN er.Employment_End_Date IS NULL THEN 'Currently Employed'
        ELSE 'Employment Ended'
    END AS Status,
    COUNT(DISTINCT er.SSN) AS Person_Count
FROM EMPLOYMENT_RECORD er
GROUP BY Status;

-- Total System Value
SELECT '--- TOTAL SYSTEM VALUE ---' AS Info;
SELECT 
    SUM(pcr.Employer_Contribution + pcr.Social_Security_Tax_Amount + pcr.Medicare_Tax_Amount) AS Total_Contributions,
    SUM(b.Monthly_Amount) * 12 AS Annual_Benefits_Payout,
    COUNT(DISTINCT p.SSN) AS Total_Active_Persons
FROM PAYMENT_CONTRIBUTION_RECORD pcr
CROSS JOIN BENEFITS_RECORD b
CROSS JOIN (SELECT SSN FROM PERSON WHERE Status = 'Active') p;

-- ===================================================================
-- COMPLEX QUERIES FOR DEMONSTRATION
-- ===================================================================

-- Complex Query 1: Top Earners with Their Benefits
SELECT '--- TOP 5 EARNERS WITH BENEFIT INFORMATION ---' AS Info;
SELECT 
    p.SSN,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Name,
    e.Company_Name,
    SUM(er.Quarterly_Wages) AS Total_Quarterly_Wages,
    COALESCE(SUM(b.Monthly_Amount), 0) AS Total_Monthly_Benefits,
    COUNT(DISTINCT d.Dependent_ID) AS Dependent_Count
FROM PERSON p
JOIN EMPLOYMENT_RECORD er ON p.SSN = er.SSN
JOIN EMPLOYER e ON er.Employer_ID = e.Employer_ID
LEFT JOIN BENEFITS_RECORD b ON p.SSN = b.SSN AND b.Status = 'Active'
LEFT JOIN DEPENDENT_BENEFICIARY d ON p.SSN = d.SSN
WHERE er.Employment_End_Date IS NULL
GROUP BY p.SSN, e.Employer_ID
ORDER BY Total_Quarterly_Wages DESC
LIMIT 5;

-- Complex Query 2: Employer Contribution Analysis
SELECT '--- EMPLOYER CONTRIBUTION ANALYSIS ---' AS Info;
SELECT 
    e.Company_Name,
    e.Industry_Type,
    COUNT(DISTINCT wf.SSN) AS Employee_Count,
    SUM(pcr.Employer_Contribution) AS Total_Employer_Contribution,
    SUM(pcr.Social_Security_Tax_Amount + pcr.Medicare_Tax_Amount) AS Total_Employee_Taxes,
    ROUND(AVG(pcr.Employer_Contribution), 2) AS Avg_Contribution_Per_Payment
FROM EMPLOYER e
JOIN WORKS_FOR wf ON e.Employer_ID = wf.Employer_ID
JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON e.Employer_ID = pcr.Employer_ID
GROUP BY e.Employer_ID
ORDER BY Total_Employer_Contribution DESC;

-- Complex Query 3: Benefits by Age Group
SELECT '--- BENEFITS DISTRIBUTION BY AGE GROUP ---' AS Info;
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, p.Date_of_Birth, CURDATE()) < 50 THEN 'Under 50'
        WHEN TIMESTAMPDIFF(YEAR, p.Date_of_Birth, CURDATE()) BETWEEN 50 AND 60 THEN '50-60'
        WHEN TIMESTAMPDIFF(YEAR, p.Date_of_Birth, CURDATE()) BETWEEN 61 AND 70 THEN '61-70'
        ELSE '71+'
    END AS Age_Group,
    b.Benefit_Type,
    COUNT(*) AS Recipient_Count,
    AVG(b.Monthly_Amount) AS Average_Benefit,
    SUM(b.Monthly_Amount) AS Total_Monthly_Payout
FROM PERSON p
JOIN BENEFITS_RECORD b ON p.SSN = b.SSN
WHERE b.Status = 'Active'
GROUP BY Age_Group, b.Benefit_Type
ORDER BY Age_Group, b.Benefit_Type;

-- ===================================================================
-- TEST STORED PROCEDURES
-- ===================================================================

SELECT '--- TESTING STORED PROCEDURES ---' AS Info;

-- Test sp_GetPersonSSNDetails
SELECT '--- sp_GetPersonSSNDetails for SSN: 111111111 ---' AS Info;
CALL sp_GetPersonSSNDetails('111111111');

-- Test sp_GetPersonContributions
SELECT '--- sp_GetPersonContributions for SSN: 111111111 ---' AS Info;
CALL sp_GetPersonContributions('111111111');

-- ===================================================================
-- FINAL MESSAGE
-- ===================================================================

SELECT '=====================================' AS '';
SELECT 'SSA DATABASE SAMPLE DATA INSERTION COMPLETE!' AS '';
SELECT '=====================================' AS '';
SELECT CONCAT('Total Tables Populated: ', 11) AS '';
SELECT CONCAT('Total Rows Inserted: ', 
    (SELECT SUM(Row_Count) FROM (
        SELECT COUNT(*) AS Row_Count FROM SSA
        UNION ALL SELECT COUNT(*) FROM EMPLOYER
        UNION ALL SELECT COUNT(*) FROM PERSON
        UNION ALL SELECT COUNT(*) FROM WORKS_FOR
        UNION ALL SELECT COUNT(*) FROM EMPLOYMENT_RECORD
        UNION ALL SELECT COUNT(*) FROM PAYMENT_CONTRIBUTION_RECORD
        UNION ALL SELECT COUNT(*) FROM HEALTHCARE_MEDICARE_LINK
        UNION ALL SELECT COUNT(*) FROM BENEFITS_RECORD
        UNION ALL SELECT COUNT(*) FROM DEPENDENT_BENEFICIARY
        UNION ALL SELECT COUNT(*) FROM DEATH_RECORD
        UNION ALL SELECT COUNT(*) FROM AUDIT_LOG
    ) AS counts)
) AS '';
SELECT '=====================================' AS '';
SELECT 'Ready for Review Demonstration!' AS '';
SELECT '=====================================' AS '';