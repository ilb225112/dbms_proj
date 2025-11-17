CREATE DATABASE SSA_Database;
USE SSA_Database;

-- ===================================================================
-- STRONG ENTITY TABLES (Create first - no dependencies)
-- ===================================================================

-- 1. SSA Office Table
CREATE TABLE SSA (
    Office_ID INT PRIMARY KEY,
    Office_Location VARCHAR(100) NOT NULL,
    Region_Code VARCHAR(10) NOT NULL
);

-- 2. Employer Table
CREATE TABLE EMPLOYER (
    Employer_ID CHAR(9) PRIMARY KEY,
    Company_Name VARCHAR(100) NOT NULL,
    Industry_Type VARCHAR(50),
    Business_Address VARCHAR(255)
);

-- ===================================================================
-- MAIN ENTITY TABLE WITH FOREIGN KEY
-- ===================================================================

-- 3. Person Table (references SSA) - Fixed CHECK constraints
CREATE TABLE PERSON (
    SSN CHAR(9) PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name VARCHAR(50),
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Phone_Number VARCHAR(15),
    Current_Address VARCHAR(255),
    Gender CHAR(1) CHECK (Gender IN ('M', 'F', 'O')),
    Status ENUM('Active', 'Inactive', 'Deceased') DEFAULT 'Active',
    Office_ID INT NOT NULL,
    
    CONSTRAINT FK_Person_SSA 
        FOREIGN KEY (Office_ID) REFERENCES SSA(Office_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
        
    CONSTRAINT CHK_SSN_Format 
        CHECK (SSN REGEXP '^[0-9]{9}$')
);

-- ===================================================================
-- DEPENDENT TABLES (Reference PERSON and EMPLOYER)
-- ===================================================================

-- 4. Payment Contribution Record (includes employer information)
CREATE TABLE PAYMENT_CONTRIBUTION_RECORD (
    Payment_ID INT PRIMARY KEY AUTO_INCREMENT,
    SSN CHAR(9) NOT NULL,
    Employer_ID CHAR(9) NOT NULL,
    Payment_Date DATE NOT NULL,
    Employer_Contribution DECIMAL(10,2) CHECK (Employer_Contribution >= 0),
    Medicare_Tax_Amount DECIMAL(10,2) CHECK (Medicare_Tax_Amount >= 0),
    Social_Security_Tax_Amount DECIMAL(10,2) CHECK (Social_Security_Tax_Amount >= 0),
    
    CONSTRAINT FK_Payment_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT FK_Payment_Employer 
        FOREIGN KEY (Employer_ID) REFERENCES EMPLOYER(Employer_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 5. Healthcare Medicare Link
CREATE TABLE HEALTHCARE_MEDICARE_LINK (
    Medicare_ID INT PRIMARY KEY AUTO_INCREMENT,
    SSN CHAR(9) NOT NULL,
    Coverage_Type VARCHAR(50) NOT NULL,
    Premium_Amount DECIMAL(10,2) CHECK (Premium_Amount >= 0),
    Start_Date DATE NOT NULL,
    End_Date DATE,
    
    CONSTRAINT FK_Medicare_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT CHK_Medicare_Dates 
        CHECK (End_Date IS NULL OR End_Date > Start_Date)
);

-- 6. Benefits Record
CREATE TABLE BENEFITS_RECORD (
    Benefit_ID INT PRIMARY KEY AUTO_INCREMENT,
    SSN CHAR(9) NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE,
    Monthly_Amount DECIMAL(10,2) CHECK (Monthly_Amount > 0),
    Status ENUM('Active', 'Suspended', 'Closed') DEFAULT 'Active',
    Benefit_Type ENUM('Retirement', 'Disability', 'Survivor') NOT NULL,
    Office_ID INT NOT NULL,
    
    CONSTRAINT FK_Benefits_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT FK_Benefits_SSA 
        FOREIGN KEY (Office_ID) REFERENCES SSA(Office_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
        
    CONSTRAINT CHK_Benefits_Dates 
        CHECK (End_Date IS NULL OR End_Date > Start_Date)
);

-- 7. Audit Log (SSN is now optional for system-wide actions)
CREATE TABLE AUDIT_LOG (
    Log_ID INT PRIMARY KEY AUTO_INCREMENT,
    SSN CHAR(9) NULL,
    User_System_ID VARCHAR(50) NOT NULL,
    Action_Type VARCHAR(50) NOT NULL,
    Timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Office_ID INT NOT NULL,
    
    CONSTRAINT FK_Audit_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE SET NULL ON UPDATE CASCADE,
        
    CONSTRAINT FK_Audit_SSA 
        FOREIGN KEY (Office_ID) REFERENCES SSA(Office_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- ===================================================================
-- WEAK ENTITY TABLES
-- ===================================================================

-- 8. Employment Record (Weak Entity) - Fixed CHECK constraints
CREATE TABLE EMPLOYMENT_RECORD (
    Record_ID INT AUTO_INCREMENT,
    SSN CHAR(9) NOT NULL,
    Employer_ID CHAR(9) NOT NULL,
    Employment_Start_Date DATE NOT NULL,
    Employment_End_Date DATE,
    Quarterly_Wages DECIMAL(10,2) CHECK (Quarterly_Wages >= 0),
    Quarter INT CHECK (Quarter BETWEEN 1 AND 4),
    Year INT CHECK (Year >= 1935 AND Year <= 2030),
    
    PRIMARY KEY (Record_ID, SSN),
    
    CONSTRAINT FK_Employment_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT FK_Employment_Employer 
        FOREIGN KEY (Employer_ID) REFERENCES EMPLOYER(Employer_ID)
        ON DELETE RESTRICT ON UPDATE CASCADE,
        
    CONSTRAINT CHK_Employment_Dates 
        CHECK (Employment_End_Date IS NULL OR Employment_End_Date > Employment_Start_Date)
);

-- 9. Death Record (Weak Entity) - Removed date CHECK constraint
CREATE TABLE DEATH_RECORD (
    Death_Certificate_Number VARCHAR(20),
    SSN CHAR(9) NOT NULL UNIQUE,
    Death_Date DATE NOT NULL,
    Reporting_Source VARCHAR(100),
    
    PRIMARY KEY (Death_Certificate_Number, SSN),
    
    CONSTRAINT FK_Death_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 10. Dependent/Beneficiary (Weak Entity) - Removed date CHECK constraint
CREATE TABLE DEPENDENT_BENEFICIARY (
    SSN CHAR(9) NOT NULL,
    Dependent_ID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Relationship_Type ENUM('Spouse', 'Child', 'Parent', 'Other') NOT NULL,
    Eligibility_Status BOOLEAN DEFAULT TRUE,
    
    PRIMARY KEY (SSN, Dependent_ID),
    
    CONSTRAINT FK_Dependent_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ===================================================================
-- M:N RELATIONSHIP TABLE (Only WORKS_FOR kept)
-- ===================================================================

-- 11. Works For Relationship (M:N - Person can work multiple jobs, Employer has multiple employees)
CREATE TABLE WORKS_FOR (
    SSN CHAR(9) NOT NULL,
    Employer_ID CHAR(9) NOT NULL,
    
    PRIMARY KEY (SSN, Employer_ID),
    
    CONSTRAINT FK_WorksFor_Person 
        FOREIGN KEY (SSN) REFERENCES PERSON(SSN)
        ON DELETE CASCADE ON UPDATE CASCADE,
        
    CONSTRAINT FK_WorksFor_Employer 
        FOREIGN KEY (Employer_ID) REFERENCES EMPLOYER(Employer_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ===================================================================
-- INDEXES for Performance Optimization
-- ===================================================================

-- Indexes on frequently queried columns
CREATE INDEX idx_person_name ON PERSON(Last_Name, First_Name);
CREATE INDEX idx_person_dob ON PERSON(Date_of_Birth);
CREATE INDEX idx_person_status ON PERSON(Status);
CREATE INDEX idx_employer_name ON EMPLOYER(Company_Name);
CREATE INDEX idx_payment_date ON PAYMENT_CONTRIBUTION_RECORD(Payment_Date);
CREATE INDEX idx_payment_employer ON PAYMENT_CONTRIBUTION_RECORD(Employer_ID);
CREATE INDEX idx_benefits_type ON BENEFITS_RECORD(Benefit_Type);
CREATE INDEX idx_benefits_status ON BENEFITS_RECORD(Status);
CREATE INDEX idx_audit_timestamp ON AUDIT_LOG(Timestamp);
CREATE INDEX idx_audit_ssn ON AUDIT_LOG(SSN);
CREATE INDEX idx_employment_dates ON EMPLOYMENT_RECORD(Employment_Start_Date, Employment_End_Date);

-- ===================================================================
-- VIEWS for Common Queries (SSN Context)
-- ===================================================================

-- View for Active Persons with their SSA Office
CREATE VIEW vw_Active_Persons AS
SELECT 
    p.SSN,
    CONCAT(p.First_Name, ' ', COALESCE(p.Middle_Name, ''), ' ', p.Last_Name) AS Full_Name,
    p.Date_of_Birth,
    p.Status,
    s.Office_Location,
    s.Region_Code
FROM PERSON p
JOIN SSA s ON p.Office_ID = s.Office_ID
WHERE p.Status = 'Active';

-- View for Current Employment Status
CREATE VIEW vw_Current_Employment AS
SELECT 
    p.SSN,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Person_Name,
    e.Company_Name,
    er.Employment_Start_Date,
    er.Employment_End_Date,
    CASE 
        WHEN er.Employment_End_Date IS NULL THEN 'Currently Employed'
        ELSE 'Employment Ended'
    END AS Employment_Status
FROM PERSON p
JOIN EMPLOYMENT_RECORD er ON p.SSN = er.SSN
JOIN EMPLOYER e ON er.Employer_ID = e.Employer_ID;

-- View for Payment Contributions by Employer
CREATE VIEW vw_Payment_Summary AS
SELECT 
    p.SSN,
    CONCAT(p.First_Name, ' ', p.Last_Name) AS Person_Name,
    e.Company_Name,
    pcr.Payment_Date,
    pcr.Social_Security_Tax_Amount,
    pcr.Medicare_Tax_Amount,
    pcr.Employer_Contribution,
    (pcr.Social_Security_Tax_Amount + pcr.Medicare_Tax_Amount + pcr.Employer_Contribution) AS Total_Contribution
FROM PERSON p
JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON p.SSN = pcr.SSN
JOIN EMPLOYER e ON pcr.Employer_ID = e.Employer_ID;

-- ===================================================================
-- TRIGGERS for Data Integrity
-- ===================================================================

-- Trigger to automatically update Person status to 'Deceased' when death record is added
DELIMITER //
CREATE TRIGGER tr_Update_Person_Status_On_Death
    AFTER INSERT ON DEATH_RECORD
    FOR EACH ROW
BEGIN
    UPDATE PERSON 
    SET Status = 'Deceased' 
    WHERE SSN = NEW.SSN;
END//
DELIMITER ;

-- Trigger to ensure payment records are only for employed persons
DELIMITER //
CREATE TRIGGER tr_Check_Employment_Before_Payment
    BEFORE INSERT ON PAYMENT_CONTRIBUTION_RECORD
    FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM WORKS_FOR 
        WHERE SSN = NEW.SSN AND Employer_ID = NEW.Employer_ID
    ) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Payment can only be made for persons who work for this employer';
    END IF;
END//
DELIMITER ;

-- ===================================================================
-- STORED PROCEDURES for Common SSN Operations
-- ===================================================================

-- Procedure to get person's complete SSN information
DELIMITER //
CREATE PROCEDURE sp_GetPersonSSNDetails(IN person_ssn CHAR(9))
BEGIN
    SELECT 
        p.*,
        s.Office_Location,
        s.Region_Code,
        COUNT(DISTINCT d.Dependent_ID) as Dependent_Count,
        COUNT(DISTINCT b.Benefit_ID) as Active_Benefits_Count,
        COUNT(DISTINCT wf.Employer_ID) as Current_Employers_Count
    FROM PERSON p
    JOIN SSA s ON p.Office_ID = s.Office_ID
    LEFT JOIN DEPENDENT_BENEFICIARY d ON p.SSN = d.SSN
    LEFT JOIN BENEFITS_RECORD b ON p.SSN = b.SSN AND b.Status = 'Active'
    LEFT JOIN WORKS_FOR wf ON p.SSN = wf.SSN
    WHERE p.SSN = person_ssn
    GROUP BY p.SSN;
END//
DELIMITER ;

-- Procedure to get total contributions for a person
DELIMITER //
CREATE PROCEDURE sp_GetPersonContributions(IN person_ssn CHAR(9))
BEGIN
    SELECT 
        p.SSN,
        CONCAT(p.First_Name, ' ', p.Last_Name) AS Person_Name,
        SUM(pcr.Social_Security_Tax_Amount) as Total_SS_Tax,
        SUM(pcr.Medicare_Tax_Amount) as Total_Medicare_Tax,
        SUM(pcr.Employer_Contribution) as Total_Employer_Contribution,
        COUNT(pcr.Payment_ID) as Total_Payment_Records
    FROM PERSON p
    LEFT JOIN PAYMENT_CONTRIBUTION_RECORD pcr ON p.SSN = pcr.SSN
    WHERE p.SSN = person_ssn
    GROUP BY p.SSN;
END//
DELIMITER ;

-- ===================================================================
-- END OF SCRIPT
-- ===================================================================

-- Display creation summary
SELECT 'SSA Database tables created successfully!' AS Status;




--- Changes to present structure
-- Add constraint to ensure Medicare coverage doesn't overlap
ALTER TABLE HEALTHCARE_MEDICARE_LINK
ADD CONSTRAINT CHK_No_Coverage_Overlap
CHECK (
    NOT EXISTS (
        SELECT 1 FROM HEALTHCARE_MEDICARE_LINK h2
        WHERE h2.SSN = SSN 
        AND h2.Medicare_ID != Medicare_ID
        AND h2.Start_Date <= COALESCE(End_Date, '9999-12-31')
        AND COALESCE(h2.End_Date, '9999-12-31') >= Start_Date
    )
);

-- Ensure person is old enough for retirement benefits
ALTER TABLE BENEFITS_RECORD
ADD CONSTRAINT CHK_Retirement_Age
CHECK (
    Benefit_Type != 'Retirement' OR
    TIMESTAMPDIFF(YEAR, 
        (SELECT Date_of_Birth FROM PERSON WHERE SSN = BENEFITS_RECORD.SSN),
        Start_Date
    ) >= 62
);


