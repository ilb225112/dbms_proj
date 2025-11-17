-- ===================================================================
-- SSA DATABASE - COMPREHENSIVE SAMPLE DATA INSERTION
-- This script populates all tables with realistic, interconnected data
-- ===================================================================

USE SSA_Database;

-- Disable foreign key checks temporarily for easier insertion
SET FOREIGN_KEY_CHECKS = 0;

-- ===================================================================
-- 1. SSA OFFICE DATA (Strong Entity - No Dependencies)
-- ===================================================================

INSERT INTO SSA (Office_ID, Office_Location, Region_Code) VALUES
(1, '150 Anna Salai, Chennai, Tamil Nadu', 'TN-01'),
(2, 'Bandra Kurla Complex, Mumbai, Maharashtra', 'MH-02'),
(3, 'Connaught Place, New Delhi', 'DL-03'),
(4, 'MG Road, Bangalore, Karnataka', 'KA-04'),
(5, 'Salt Lake, Kolkata, West Bengal', 'WB-05'),
(6, 'Banjara Hills, Hyderabad, Telangana', 'TG-06'),
(7, 'Ashram Road, Ahmedabad, Gujarat', 'GJ-07'),
(8, 'Civil Lines, Jaipur, Rajasthan', 'RJ-08');

-- ===================================================================
-- 2. EMPLOYER DATA (Strong Entity - No Dependencies)
-- ===================================================================

INSERT INTO EMPLOYER (Employer_ID, Company_Name, Industry_Type, Business_Address) VALUES
-- Information Technology
('123456789', 'TechCorp Solutions Pvt Ltd', 'Information Technology', 'Tidel Park, Chennai, TN'),
('234567890', 'InfoSys Technologies', 'Information Technology', 'Electronic City, Bangalore, KA'),
('345678901', 'Wipro Digital Services', 'Information Technology', 'Sarjapur Road, Bangalore, KA'),
('456789012', 'TCS Innovation Labs', 'Information Technology', 'Hitech City, Hyderabad, TG'),

-- Manufacturing
('567890123', 'ABC Manufacturing Ltd', 'Manufacturing', 'Ambattur Industrial Estate, Chennai, TN'),
('678901234', 'Precision Engineering Works', 'Manufacturing', 'MIDC Andheri, Mumbai, MH'),
('789012345', 'AutoParts India Pvt Ltd', 'Manufacturing', 'Manesar, Haryana'),

-- Financial Services
('890123456', 'SecureBank Financial Corp', 'Financial Services', 'BKC, Mumbai, MH'),
('901234567', 'IndiaFirst Insurance', 'Financial Services', 'Nariman Point, Mumbai, MH'),
('012345678', 'CapitalGrowth Investments', 'Financial Services', 'Connaught Place, Delhi, DL'),

-- Healthcare
('111222333', 'Apollo Health Systems', 'Healthcare', 'Greams Road, Chennai, TN'),
('222333444', 'Fortis Hospital Group', 'Healthcare', 'Sector 62, Noida, UP'),

-- Retail
('333444555', 'ShopEasy Retail Chain', 'Retail', 'Phoenix Mall, Chennai, TN'),
('444555666', 'MegaMart Supermarkets', 'Retail', 'Koramangala, Bangalore, KA'),

-- Education
('555666777', 'Global Education Academy', 'Education', 'Velachery, Chennai, TN');

-- ===================================================================
-- 3. PERSON DATA (Main Entity - References SSA)
-- ===================================================================

INSERT INTO PERSON (SSN, First_Name, Middle_Name, Last_Name, Date_of_Birth, Phone_Number, Current_Address, Gender, Status, Office_ID) VALUES
-- Chennai Office Persons
('111111111', 'Rajesh', 'Kumar', 'Sharma', '1985-05-15', '9876543210', 'T Nagar, Chennai, TN', 'M', 'Active', 1),
('222222222', 'Priya', 'Devi', 'Patel', '1990-03-20', '9876543211', 'Adyar, Chennai, TN', 'F', 'Active', 1),
('333333333', 'Arjun', 'Singh', 'Reddy', '1988-11-08', '9876543212', 'Velachery, Chennai, TN', 'M', 'Active', 1),
('444444444', 'Sneha', 'Rani', 'Iyer', '1995-07-22', '9876543213', 'Anna Nagar, Chennai, TN', 'F', 'Active', 1),
('555555555', 'Vikram', NULL, 'Malhotra', '1982-01-30', '9876543214', 'Nungambakkam, Chennai, TN', 'M', 'Active', 1),

-- Mumbai Office Persons
('666666666', 'Meera', 'Kumari', 'Desai', '1987-09-12', '9876543215', 'Bandra West, Mumbai, MH', 'F', 'Active', 2),
('777777777', 'Rahul', 'Dev', 'Kapoor', '1992-04-18', '9876543216', 'Andheri East, Mumbai, MH', 'M', 'Active', 2),
('888888888', 'Ananya', NULL, 'Joshi', '1989-12-25', '9876543217', 'Powai, Mumbai, MH', 'F', 'Active', 2),
('999999999', 'Karan', 'Singh', 'Thakur', '1984-06-05', '9876543218', 'Borivali, Mumbai, MH', 'M', 'Active', 2),

-- Delhi Office Persons
('121212121', 'Amit', 'Kumar', 'Verma', '1978-03-14', '9876543219', 'Dwarka, New Delhi, DL', 'M', 'Active', 3),
('131313131', 'Pooja', 'Devi', 'Gupta', '1991-08-28', '9876543220', 'Rohini, New Delhi, DL', 'F', 'Active', 3),
('141414141', 'Suresh', NULL, 'Nair', '1980-11-19', '9876543221', 'Vasant Vihar, New Delhi, DL', 'M', 'Active', 3),

-- Bangalore Office Persons
('151515151', 'Deepika', 'Kumari', 'Rao', '1993-02-08', '9876543222', 'Koramangala, Bangalore, KA', 'F', 'Active', 4),
('161616161', 'Aditya', 'Raj', 'Menon', '1986-10-03', '9876543223', 'Whitefield, Bangalore, KA', 'M', 'Active', 4),
('171717171', 'Kavya', NULL, 'Krishnan', '1994-05-17', '9876543224', 'Indiranagar, Bangalore, KA', 'F', 'Active', 4),

-- Kolkata Office Persons
('181818181', 'Sourav', 'Kumar', 'Banerjee', '1983-07-21', '9876543225', 'Salt Lake, Kolkata, WB', 'M', 'Active', 5),
('191919191', 'Ritu', 'Devi', 'Chatterjee', '1990-12-11', '9876543226', 'Park Street, Kolkata, WB', 'F', 'Active', 5),

-- Hyderabad Office Persons
('202020202', 'Sai', 'Krishna', 'Prasad', '1988-04-25', '9876543227', 'Hitech City, Hyderabad, TG', 'M', 'Active', 6),
('212121212', 'Lakshmi', NULL, 'Devi', '1992-09-30', '9876543228', 'Jubilee Hills, Hyderabad, TG', 'F', 'Active', 6),

-- Retired/Inactive Persons
('232323232', 'Ramesh', 'Chandra', 'Pillai', '1958-06-10', '9876543229', 'Trivandrum, Kerala', 'M', 'Inactive', 1),
('242424242', 'Savitri', 'Devi', 'Sharma', '1960-03-15', '9876543230', 'Pune, Maharashtra', 'F', 'Active', 2);

-- ===================================================================
-- 4. WORKS_FOR RELATIONSHIP (M:N - Person ↔ Employer)
-- ===================================================================

INSERT INTO WORKS_FOR (SSN, Employer_ID) VALUES
-- IT Employees
('111111111', '123456789'),  -- Rajesh at TechCorp
('222222222', '123456789'),  -- Priya at TechCorp
('333333333', '234567890'),  -- Arjun at InfoSys
('444444444', '345678901'),  -- Sneha at Wipro
('151515151', '234567890'),  -- Deepika at InfoSys
('161616161', '345678901'),  -- Aditya at Wipro
('171717171', '456789012'),  -- Kavya at TCS
('202020202', '456789012'),  -- Sai at TCS

-- Manufacturing Employees
('555555555', '567890123'),  -- Vikram at ABC Manufacturing
('666666666', '678901234'),  -- Meera at Precision Engineering
('141414141', '789012345'),  -- Suresh at AutoParts

-- Finance Employees
('777777777', '890123456'),  -- Rahul at SecureBank
('888888888', '901234567'),  -- Ananya at IndiaFirst Insurance
('999999999', '012345678'),  -- Karan at CapitalGrowth
('121212121', '012345678'),  -- Amit at CapitalGrowth

-- Healthcare Employees
('131313131', '111222333'),  -- Pooja at Apollo
('181818181', '222333444'),  -- Sourav at Fortis

-- Retail Employees
('191919191', '333444555'),  -- Ritu at ShopEasy
('212121212', '444555666'),  -- Lakshmi at MegaMart

-- Education
('232323232', '555666777');  -- Ramesh at Global Education (Retired)

-- Multi-employer (Some persons work multiple jobs)
INSERT INTO WORKS_FOR (SSN, Employer_ID) VALUES
('111111111', '555666777'),  -- Rajesh also teaches part-time
('444444444', '333444555');  -- Sneha also works retail part-time

-- ===================================================================
-- 5. EMPLOYMENT RECORD (Weak Entity - Employment History)
-- ===================================================================

INSERT INTO EMPLOYMENT_RECORD (Record_ID, SSN, Employer_ID, Employment_Start_Date, Employment_End_Date, Quarterly_Wages, Quarter, Year) VALUES
-- 2024 Q1 Records (Current)
(1, '111111111', '123456789', '2020-01-15', NULL, 45000.00, 1, 2024),
(2, '222222222', '123456789', '2021-03-01', NULL, 38000.00, 1, 2024),
(3, '333333333', '234567890', '2019-06-15', NULL, 42000.00, 1, 2024),
(4, '444444444', '345678901', '2022-09-01', NULL, 35000.00, 1, 2024),
(5, '555555555', '567890123', '2018-02-10', NULL, 32000.00, 1, 2024),
(6, '666666666', '678901234', '2020-07-20', NULL, 36000.00, 1, 2024),
(7, '777777777', '890123456', '2021-11-05', NULL, 48000.00, 1, 2024),
(8, '888888888', '901234567', '2020-04-12', NULL, 41000.00, 1, 2024),
(9, '999999999', '012345678', '2019-08-25', NULL, 52000.00, 1, 2024),
(10, '121212121', '012345678', '2017-05-10', NULL, 55000.00, 1, 2024),

-- 2023 Q4 Records
(11, '111111111', '123456789', '2020-01-15', NULL, 44000.00, 4, 2023),
(12, '222222222', '123456789', '2021-03-01', NULL, 37000.00, 4, 2023),
(13, '333333333', '234567890', '2019-06-15', NULL, 41000.00, 4, 2023),
(14, '777777777', '890123456', '2021-11-05', NULL, 47000.00, 4, 2023),

-- Historical Employment (Ended)
(15, '232323232', '555666777', '2015-06-01', '2023-05-31', 28000.00, 2, 2023),
(16, '232323232', '555666777', '2015-06-01', '2023-05-31', 27500.00, 1, 2023),

-- More employees
(17, '131313131', '111222333', '2021-01-10', NULL, 39000.00, 1, 2024),
(18, '141414141', '789012345', '2019-03-15', NULL, 34000.00, 1, 2024),
(19, '151515151', '234567890', '2022-07-01', NULL, 36000.00, 1, 2024),
(20, '161616161', '345678901', '2020-09-20', NULL, 43000.00, 1, 2024),
(21, '171717171', '456789012', '2021-02-15', NULL, 40000.00, 1, 2024),
(22, '181818181', '222333444', '2020-05-10', NULL, 37000.00, 1, 2024),
(23, '191919191', '333444555', '2023-01-05', NULL, 26000.00, 1, 2024),
(24, '202020202', '456789012', '2021-08-12', NULL, 44000.00, 1, 2024),
(25, '212121212', '444555666', '2022-11-20', NULL, 28000.00, 1, 2024);

-- ===================================================================
-- 6. PAYMENT CONTRIBUTION RECORD (Tax and Contribution Payments)
-- ===================================================================

INSERT INTO PAYMENT_CONTRIBUTION_RECORD (Payment_ID, SSN, Employer_ID, Payment_Date, Employer_Contribution, Medicare_Tax_Amount, Social_Security_Tax_Amount) VALUES
-- January 2024 Payments
(1, '111111111', '123456789', '2024-01-15', 675.00, 652.50, 2790.00),
(2, '222222222', '123456789', '2024-01-15', 570.00, 551.00, 2356.00),
(3, '333333333', '234567890', '2024-01-15', 630.00, 609.00, 2604.00),
(4, '444444444', '345678901', '2024-01-15', 525.00, 507.50, 2170.00),
(5, '555555555', '567890123', '2024-01-15', 480.00, 464.00, 1984.00),
(6, '666666666', '678901234', '2024-01-15', 540.00, 522.00, 2232.00),
(7, '777777777', '890123456', '2024-01-15', 720.00, 696.00, 2976.00),
(8, '888888888', '901234567', '2024-01-15', 615.00, 594.50, 2542.00),
(9, '999999999', '012345678', '2024-01-15', 780.00, 754.00, 3224.00),
(10, '121212121', '012345678', '2024-01-15', 825.00, 797.50, 3410.00),

-- February 2024 Payments
(11, '111111111', '123456789', '2024-02-15', 675.00, 652.50, 2790.00),
(12, '222222222', '123456789', '2024-02-15', 570.00, 551.00, 2356.00),
(13, '777777777', '890123456', '2024-02-15', 720.00, 696.00, 2976.00),
(14, '999999999', '012345678', '2024-02-15', 780.00, 754.00, 3224.00),

-- March 2024 Payments
(15, '111111111', '123456789', '2024-03-15', 675.00, 652.50, 2790.00),
(16, '333333333', '234567890', '2024-03-15', 630.00, 609.00, 2604.00),
(17, '888888888', '901234567', '2024-03-15', 615.00, 594.50, 2542.00),

-- More recent payments
(18, '131313131', '111222333', '2024-01-15', 585.00, 565.50, 2418.00),
(19, '141414141', '789012345', '2024-01-15', 510.00, 493.00, 2108.00),
(20, '151515151', '234567890', '2024-01-15', 540.00, 522.00, 2232.00),
(21, '161616161', '345678901', '2024-01-15', 645.00, 623.50, 2666.00),
(22, '171717171', '456789012', '2024-01-15', 600.00, 580.00, 2480.00),
(23, '181818181', '222333444', '2024-01-15', 555.00, 536.50, 2294.00),
(24, '191919191', '333444555', '2024-01-15', 390.00, 377.00, 1612.00),
(25, '202020202', '456789012', '2024-01-15', 660.00, 638.00, 2728.00),
(26, '212121212', '444555666', '2024-01-15', 420.00, 406.00, 1736.00);

-- ===================================================================
-- 7. HEALTHCARE MEDICARE LINK (Medicare Coverage)
-- ===================================================================

INSERT INTO HEALTHCARE_MEDICARE_LINK (Medicare_ID, SSN, Coverage_Type, Premium_Amount, Start_Date, End_Date) VALUES
-- Active Senior Coverage (Age 65+)
(1, '232323232', 'Part A - Hospital Insurance', 0.00, '2023-06-10', NULL),
(2, '232323232', 'Part B - Medical Insurance', 164.90, '2023-06-10', NULL),
(3, '242424242', 'Part A - Hospital Insurance', 0.00, '2023-03-15', NULL),

-- Disability Coverage (Under 65)
(4, '111111111', 'Part A - Hospital Insurance', 0.00, '2022-01-01', NULL),
(5, '111111111', 'Part D - Prescription Drug', 32.74, '2022-01-01', NULL),

-- Standard Coverage
(6, '121212121', 'Part A - Hospital Insurance', 0.00, '2020-01-01', NULL),
(7, '121212121', 'Part B - Medical Insurance', 164.90, '2020-01-01', NULL),
(8, '121212121', 'Part D - Prescription Drug', 32.74, '2020-01-01', NULL),

-- More Coverage
(9, '555555555', 'Part A - Hospital Insurance', 0.00, '2021-06-01', NULL),
(10, '555555555', 'Part B - Medical Insurance', 164.90, '2021-06-01', NULL),
(11, '141414141', 'Part A - Hospital Insurance', 0.00, '2023-01-01', NULL),
(12, '181818181', 'Part B - Medical Insurance', 164.90, '2022-09-01', NULL),

-- Ended Coverage (Historical)
(13, '333333333', 'Part B - Medical Insurance', 164.90, '2020-01-01', '2023-12-31'),
(14, '777777777', 'Part D - Prescription Drug', 32.74, '2021-06-01', '2023-06-30');

-- ===================================================================
-- 8. BENEFITS RECORD (Retirement, Disability, Survivor Benefits)
-- ===================================================================

INSERT INTO BENEFITS_RECORD (Benefit_ID, SSN, Start_Date, End_Date, Monthly_Amount, Status, Benefit_Type, Office_ID) VALUES
-- Retirement Benefits (Age 62+)
(1, '232323232', '2023-06-01', NULL, 2850.00, 'Active', 'Retirement', 1),
(2, '242424242', '2023-03-01', NULL, 2650.00, 'Active', 'Retirement', 2),
(3, '121212121', '2020-01-01', NULL, 3200.00, 'Active', 'Retirement', 3),

-- Disability Benefits
(4, '111111111', '2022-01-15', NULL, 1850.00, 'Active', 'Disability', 1),
(5, '555555555', '2021-06-01', NULL, 1650.00, 'Active', 'Disability', 1),
(6, '141414141', '2023-01-10', NULL, 1750.00, 'Active', 'Disability', 3),

-- Survivor Benefits
(7, '666666666', '2022-09-01', NULL, 1425.00, 'Active', 'Survivor', 2),
(8, '888888888', '2023-02-15', NULL, 1320.00, 'Active', 'Survivor', 2),

-- Suspended Benefits
(9, '333333333', '2020-01-01', NULL, 1500.00, 'Suspended', 'Disability', 1),

-- Closed Benefits (Historical)
(10, '777777777', '2019-06-01', '2023-05-31', 1400.00, 'Closed', 'Disability', 2);

-- ===================================================================
-- 9. DEPENDENT_BENEFICIARY (Family Members)
-- ===================================================================

INSERT INTO DEPENDENT_BENEFICIARY (SSN, Dependent_ID, Name, Date_of_Birth, Relationship_Type, Eligibility_Status) VALUES
-- Rajesh's Family
('111111111', 1, 'Anita Sharma', '1987-08-20', 'Spouse', TRUE),
('111111111', 2, 'Rohan Sharma', '2015-03-10', 'Child', TRUE),
('111111111', 3, 'Riya Sharma', '2018-07-22', 'Child', TRUE),

-- Priya's Family
('222222222', 1, 'Vikram Patel', '1988-12-05', 'Spouse', TRUE),
('222222222', 2, 'Aarav Patel', '2020-05-15', 'Child', TRUE),

-- Arjun's Family
('333333333', 1, 'Meera Reddy', '1990-06-15', 'Spouse', TRUE),
('333333333', 2, 'Krishna Reddy', '2016-09-20', 'Child', TRUE),

-- Vikram's Family
('555555555', 1, 'Divya Malhotra', '1984-03-12', 'Spouse', TRUE),
('555555555', 2, 'Aryan Malhotra', '2012-11-08', 'Child', TRUE),
('555555555', 3, 'Aditi Malhotra', '2014-02-18', 'Child', TRUE),
('555555555', 4, 'Ram Malhotra', '1952-07-10', 'Parent', TRUE),

-- Meera's Children (Survivor Benefits)
('666666666', 1, 'Anil Desai', '2010-04-05', 'Child', TRUE),
('666666666', 2, 'Sanjana Desai', '2013-08-12', 'Child', TRUE),

-- Rahul's Family
('777777777', 1, 'Neha Kapoor', '1993-11-20', 'Spouse', TRUE),
('777777777', 2, 'Dev Kapoor', '2021-01-30', 'Child', TRUE),

-- Ananya's Children (Survivor Benefits)
('888888888', 1, 'Varun Joshi', '2008-06-25', 'Child', TRUE),
('888888888', 2, 'Ishaan Joshi', '2011-12-10', 'Child', TRUE),

-- Amit's Family
('121212121', 1, 'Sunita Verma', '1980-05-18', 'Spouse', TRUE),
('121212121', 2, 'Gaurav Verma', '2005-09-22', 'Child', TRUE),
('121212121', 3, 'Shreya Verma', '2008-03-14', 'Child', TRUE),

-- Ramesh's Family (Retired)
('232323232', 1, 'Lakshmi Pillai', '1960-08-25', 'Spouse', TRUE),
('232323232', 2, 'Arun Pillai', '1985-04-12', 'Child', FALSE),
('232323232', 3, 'Gita Pillai', '1988-11-05', 'Child', FALSE),

-- More Families
('151515151', 1, 'Karthik Rao', '1992-07-15', 'Spouse', TRUE),
('161616161', 1, 'Priya Menon', '1988-02-28', 'Spouse', TRUE),
('161616161', 2, 'Ananya Menon', '2019-10-12', 'Child', TRUE),
('181818181', 1, 'Madhuri Banerjee', '1985-09-18', 'Spouse', TRUE),
('181818181', 2, 'Rohit Banerjee', '2017-05-22', 'Child', TRUE),
('202020202', 1, 'Radha Prasad', '1990-12-30', 'Spouse', TRUE);

-- ===================================================================
-- 10. DEATH RECORD (Deceased Persons)
-- ===================================================================

-- Note: We'll add one deceased person for demonstration
INSERT INTO PERSON (SSN, First_Name, Middle_Name, Last_Name, Date_of_Birth, Phone_Number, Current_Address, Gender, Status, Office_ID) VALUES
('252525252', 'Mohan', 'Lal', 'Gupta', '1955-04-20', NULL, 'Lucknow, UP', 'M', 'Active', 3);

INSERT INTO DEATH_RECORD (Death_Certificate_Number, SSN, Death_Date, Reporting_Source) VALUES
('DC2024001', '252525252', '2024-02-15', 'Civil Hospital, Lucknow'),
('DC2023045', '232323232', '2024-09-10', 'Apollo Hospital, Chennai');
-- Note: Trigger will automatically update status to 'Deceased'

-- ===================================================================
-- 11. AUDIT_LOG (System Activity Logs)
-- ===================================================================

INSERT INTO AUDIT_LOG (Log_ID, SSN, User_System_ID, Action_Type, Timestamp, Office_ID) VALUES
-- Person Creation Logs
(1, '111111111', 'admin_user', 'PERSON_CREATED', '2020-01-15 09:30:00', 1),
(2, '222222222', 'admin_user', 'PERSON_CREATED', '2021-03-01 10:15:00', 1),
(3, '333333333', 'admin_user', 'PERSON_CREATED', '2019-06-15 11:00:00', 1),
(4, '444444444', 'clerk_user', 'PERSON_CREATED', '2022-09-01 14:20:00', 1),

-- Benefit Processing Logs
(5, '232323232', 'benefits_processor', 'BENEFIT_APPROVED', '2023-06-01 09:00:00', 1),
(6, '242424242', 'benefits_processor', 'BENEFIT_APPROVED', '2023-03-01 10:30:00', 2),
(7, '111111111', 'benefits_processor', 'DISABILITY_BENEFIT_APPROVED', '2022-01-15 11:45:00', 1),
(8, '555555555', 'benefits_processor', 'DISABILITY_BENEFIT_APPROVED', '2021-06-01 13:00:00', 1),

-- Medicare Enrollment Logs
(9, '111111111', 'medical_admin', 'MEDICARE_ENROLLED', '2022-01-01 09:15:00', 1),
(10, '121212121', 'medical_admin', 'MEDICARE_ENROLLED', '2020-01-01 10:00:00', 3),
(11, '232323232', 'medical_admin', 'MEDICARE_ENROLLED', '2023-06-10 09:30:00', 1),

-- Payment Processing Logs
(12, '111111111', 'payment_system', 'PAYMENT_PROCESSED', '2024-01-15 15:00:00', 1),
(13, '222222222', 'payment_system', 'PAYMENT_PROCESSED', '2024-01-15 15:01:00', 1),
(14, '777777777', 'payment_system', 'PAYMENT_PROCESSED', '2024-01-15 15:02:00', 2),

-- Record Updates
(15, '111111111', 'clerk_user', 'ADDRESS_UPDATED', '2023-08-20 11:30:00', 1),
(16, '222222222', 'clerk_user', 'PHONE_UPDATED', '2023-09-15 14:00:00', 1),
(17, '333333333', 'admin_user', 'STATUS_CHANGED', '2023-07-10 16:45:00', 1),
(18, '666666666', 'benefits_processor', 'SURVIVOR_BENEFIT_APPROVED', '2022-09-01 10:00:00', 2),
(19, '888888888', 'benefits_processor', 'SURVIVOR_BENEFIT_APPROVED', '2023-02-15 11:30:00', 2),

-- Employment Record Logs
(20, '777777777', 'hr_system', 'EMPLOYMENT_STARTED', '2021-11-05 09:00:00', 2),
(21, '888888888', 'hr_system', 'EMPLOYMENT_STARTED', '2020-04-12 10:00:00', 2),
(22, '232323232', 'hr_system', 'EMPLOYMENT_ENDED', '2023-05-31 17:00:00', 1),

-- Death Record Logs
(23, '252525252', 'vital_records', 'DEATH_RECORDED', '2024-02-16 09:00:00', 3),
(24, '232323232', 'vital_records', 'DEATH_RECORDED', '2024-09-11 10:30:00', 1),

-- Benefit Status Changes
(25, '333333333', 'benefits_processor', 'BENEFIT_SUSPENDED', '2023-12-01 14:00:00', 1),
(26, '777777777', 'benefits_processor', 'BENEFIT_CLOSED', '2023-05-31 15:30:00', 2),

-- System Maintenance Logs
(27, NULL, 'system_admin', 'DATABASE_BACKUP', '2024-01-01 02:00:00', 1),
(28, NULL, 'system_admin', 'INDEX_REBUILD', '2024-01-15 03:00:00', 1),
(29, NULL, 'system_admin', 'SECURITY_AUDIT', '2024-02-01 01:00:00', 1),

-- Recent Activity
(30, '151515151', 'clerk_user', 'PERSON_CREATED', '2022-07-01 10:30:00', 4),
(31, '161616161', 'clerk_user', 'PERSON_CREATED', '2020-09-20 11:15:00', 4),
(32, '171717171', 'clerk_user', 'PERSON_CREATED', '2021-02-15 09:45:00', 4),
(33, '181818181', 'clerk_user', 'PERSON_CREATED', '2020-05-10 14:20:00', 5),
(34, '191919191', 'clerk_user', 'PERSON_CREATED', '2023-01-05 10:00:00', 5),
(35, '202020202', 'clerk_user', 'PERSON_CREATED', '2021-08-12 11:30:00', 6);

-- ===================================================================
-- DATA VERIFICATION QUERIES
-- ===================================================================

-- Re-enable foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

