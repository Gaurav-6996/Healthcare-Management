create database Healthcare_Analytics;

use Healthcare_Analytics;

CREATE TABLE Patient (
    PatientID              INT PRIMARY KEY,
    FirstName              VARCHAR(50),
    LastName               VARCHAR(50),
    Gender                 VARCHAR(10),
    DateOfBirth            DATE,
    Age                    INT,
    BloodType              VARCHAR(5),
    PhoneNumber            VARCHAR(30),
    AlternatePhoneNumber   VARCHAR(30),
    Address                VARCHAR(255),
    State                  VARCHAR(50),
    City                   VARCHAR(50),
    Country                VARCHAR(50),
    InsuranceProvider      VARCHAR(100),
    PolicyNumber           VARCHAR(30),
    MaritalStatus          VARCHAR(20),
    Race                   VARCHAR(30),
    Ethnicity              VARCHAR(30),
    ChronicConditions      VARCHAR(100),
    Allergies              VARCHAR(100),
    MedicalHistory         VARCHAR(255),
    PatientStatus          VARCHAR(20),
    RegistrationDate       DATE,
    EmergencyContactName   VARCHAR(50),
    EmergencyContactPhone  VARCHAR(30)
);

select count(*) from Patient;

select * from Patient LIMIT 10000;

select * from Patient where PatientID ='768330';

CREATE TABLE Doctor (
    DoctorID              INT PRIMARY KEY,
    DoctorName             VARCHAR(100),
    Gender                 VARCHAR(10),
    Specialty              VARCHAR(50),
    DepartmentID           INT,
    YearsOfExperience      INT,
    HospitalAffiliation    VARCHAR(150),
    ClinicName             VARCHAR(100),
    PhoneNumber            VARCHAR(30),
    Email                  VARCHAR(100),
    LicenseNumber          VARCHAR(30),
    IsActive               VARCHAR(5)
);

select count(*) from Doctor;

select * from Doctor LIMIT 1000;

select * from Doctor where DoctorID ='89949';

CREATE TABLE Visit (
    VisitID                INT PRIMARY KEY,
    PatientID               INT,
    DoctorID                INT,
    VisitDate               DATE,
    VisitYear               INT,
    VisitMonth              INT,
    VisitMonthName           VARCHAR(15),
    VisitQuarter            INT,
    VisitType                VARCHAR(30),
    VisitStatus              VARCHAR(30),
    Diagnosis                VARCHAR(100),
    DiagnosisCode            VARCHAR(20),
    ReasonForVisit           VARCHAR(50),
    FollowUpRequired         VARCHAR(5),
    PrescribedMedications    VARCHAR(100),
    VisitDurationMins        INT
);

select count(*) from Visit;

select * from Visit LIMIT 10000;

select * from Visit where VisitID ='1';

CREATE TABLE Treatment (
    TreatmentID              INT PRIMARY KEY,
    VisitID                  INT,
    TreatmentType             VARCHAR(50),
    TreatmentName             VARCHAR(100),
    MedicationPrescribed      VARCHAR(100),
    Dosage                    VARCHAR(30),
    Instructions              VARCHAR(255),
    TreatmentStartDate        DATE,
    TreatmentEndDate          DATE,
    DurationDays              INT,
    Status                    VARCHAR(30),
    Outcome                   VARCHAR(30),
    DirectTreatmentCost       DECIMAL(10,2),
    TotalEpisodeCost          DECIMAL(10,2),
    TreatmentDescription      VARCHAR(255)
);

select count(*) from Treatment;

select * from Treatment LIMIT 10000;

select * from Treatment where TreatmentID ='1';

CREATE TABLE LabTest (
    LabResultID           INT PRIMARY KEY,
    VisitID               INT,
    OrderedByDoctorID     INT,
    TestName              VARCHAR(100),
    TestDate              DATE,
    TestYear              INT,
    TestMonth             INT,
    TestMonthName         VARCHAR(15),
    TestResult            VARCHAR(30),
    NumericResultValue    DECIMAL(10,2),
    Units                 VARCHAR(20),
    ReferenceRange        VARCHAR(50),
    Comments               VARCHAR(255)
);

ALTER TABLE LabTest MODIFY NumericResultValue VARCHAR(20);
UPDATE LabTest SET NumericResultValue = NULL WHERE NumericResultValue = '';
ALTER TABLE LabTest MODIFY NumericResultValue DECIMAL(10,2);

select count(*) from LabTest;

select * from LabTest LIMIT 10000;

select * from LabTest where LabResultID ='9998';

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Lab Test.csv'
INTO TABLE LabTest
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SET GLOBAL local_infile = 1; 

SHOW VARIABLES LIKE 'local_infile'; 

-- Doctor → Department
ALTER TABLE Doctor 
ADD CONSTRAINT fk_doctor_department 
FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID);

-- Visit → Patient
ALTER TABLE Visit 
ADD CONSTRAINT fk_visit_patient 
FOREIGN KEY (PatientID) REFERENCES Patient(PatientID);

-- Visit → Doctor
ALTER TABLE Visit 
ADD CONSTRAINT fk_visit_doctor 
FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID);

-- Treatment → Visit
ALTER TABLE Treatment 
ADD CONSTRAINT fk_treatment_visit 
FOREIGN KEY (VisitID) REFERENCES Visit(VisitID);

-- LabTest → Visit
ALTER TABLE LabTest 
ADD CONSTRAINT fk_labtest_visit 
FOREIGN KEY (VisitID) REFERENCES Visit(VisitID);

-- LabTest → Doctor
ALTER TABLE LabTest 
ADD CONSTRAINT fk_labtest_doctor 
FOREIGN KEY (OrderedByDoctorID) REFERENCES Doctor(DoctorID);

CREATE TABLE Department (
    DepartmentID           INT PRIMARY KEY,
    DepartmentName          VARCHAR(100),
    SpecialtyCovered        VARCHAR(100),
    Location                VARCHAR(100),
    DepartmentType          VARCHAR(30)
);

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Department.csv'
INTO TABLE Department
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select count(*) from Department;

select * from Department LIMIT 100;

select * from Department where DepartmentID ='1';

CREATE TABLE Billing (
    BillID                INT PRIMARY KEY,
    VisitID               INT,
    PatientID              INT,
    AmountBilled           DECIMAL(10,2),
    InsuranceCovered       DECIMAL(10,2),
    PatientPaid            DECIMAL(10,2),
    Outstanding            DECIMAL(10,2),
    PaymentStatus          VARCHAR(30),
    BillDate               DATE,
    PaymentDate            DATE
);

ALTER TABLE Billing 
ADD CONSTRAINT fk_billing_visit 
FOREIGN KEY (VisitID) REFERENCES Visit(VisitID);

ALTER TABLE Billing 
ADD CONSTRAINT fk_billing_patient 
FOREIGN KEY (PatientID) REFERENCES Patient(PatientID);

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Billing.csv'
INTO TABLE Billing
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

UPDATE Billing 
SET PaymentDate = NULL 
WHERE CAST(PaymentDate AS CHAR) = '0000-00-00';

SET SQL_SAFE_UPDATES = 0;

select count(*) from Billing;

select * from Billing LIMIT 10000;

select * from Billing where BillID ='366';

SHOW WARNINGS;

CREATE TABLE InsuranceProvider (
    ProviderID              VARCHAR(10) PRIMARY KEY,
    ProviderName            VARCHAR(100),
    TickerSymbol            VARCHAR(10),
    PrimaryPlanType         VARCHAR(30),
    NetworkScope            VARCHAR(30),
    MemberSatisfaction      DECIMAL(2,1),
    CustomerServicePhone    VARCHAR(30),
    FinancialRating         VARCHAR(5)
);

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Insurance Provider.csv'
INTO TABLE InsuranceProvider
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select count(*) from InsuranceProvider;

select * from InsuranceProvider LIMIT 100;

select * from InsuranceProvider where ProviderID ='INS001';

CREATE TABLE InsurancePolicy (
    RowID                     INT AUTO_INCREMENT PRIMARY KEY,
    PolicyNumber              VARCHAR(15),
    PatientID                 INT,
    ProviderID                VARCHAR(10),
    ProviderName              VARCHAR(100),
    PlanType                  VARCHAR(30),
    CoverageTier              VARCHAR(30),
    MonthlyPremium            DECIMAL(10,2),
    AnnualDeductible          DECIMAL(10,2),
    Copay                     DECIMAL(10,2),
    OutOfPocketMax            DECIMAL(10,2),
    CoinsurancePercent        DECIMAL(5,2),
    CoverageStartDate         DATE,
    CoverageEndDate           DATE,
    PolicyStatus              VARCHAR(20),
    RxCoverage                VARCHAR(10),
    MentalHealthCoverage      VARCHAR(10),
    DentalRider               VARCHAR(10),
    VisionRider               VARCHAR(10)
);

ALTER TABLE InsurancePolicy 
ADD CONSTRAINT fk_policy_patient 
FOREIGN KEY (PatientID) REFERENCES Patient(PatientID);

ALTER TABLE InsurancePolicy 
ADD CONSTRAINT fk_policy_provider 
FOREIGN KEY (ProviderID) REFERENCES InsuranceProvider(ProviderID);

ALTER TABLE InsurancePolicy MODIFY AnnualDeductible INT;

ALTER TABLE InsurancePolicy MODIFY Copay INT;

ALTER TABLE InsurancePolicy MODIFY OutOfPocketMax INT;

ALTER TABLE InsurancePolicy MODIFY CoinsurancePercent INT;

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Insurance Policy.csv'
INTO TABLE InsurancePolicy
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(PolicyNumber, PatientID, ProviderID, ProviderName, PlanType, CoverageTier, MonthlyPremium, AnnualDeductible, Copay, OutOfPocketMax, 
	CoinsurancePercent, CoverageStartDate, CoverageEndDate, PolicyStatus, RxCoverage, MentalHealthCoverage, DentalRider, VisionRider);

select count(*) from InsurancePolicy;

select * from InsurancePolicy LIMIT 10000;

select * from InsurancePolicy where PolicyNumber ='POL143348';

CREATE TABLE InsuranceClaims (
    ClaimID                  VARCHAR(15) PRIMARY KEY,
    BillID                    INT,
    VisitID                   INT,
    PatientID                 INT,
    PolicyNumber              VARCHAR(15),
    ProviderID                 VARCHAR(10),
    ProviderName               VARCHAR(100),
    PlanType                   VARCHAR(30),
    ClaimType                  VARCHAR(30),
    ClaimDate                  DATE,
    AmountBilled                DECIMAL(10,2),
    AmountClaimed                DECIMAL(10,2),
    ApprovedAmount                DECIMAL(10,2),
    PatientResponsibility          DECIMAL(10,2),
    Outstanding                     DECIMAL(10,2),
    ClaimStatus                      VARCHAR(30),
    DenialReason                      VARCHAR(100),
    ProcessingDays                     INT,
    AppealStatus                        VARCHAR(30),
    SubmittedElectronically              VARCHAR(5),
    NetworkStatus                         VARCHAR(20)
);

ALTER TABLE InsuranceClaims 
ADD CONSTRAINT fk_claims_bill 
FOREIGN KEY (BillID) REFERENCES Billing(BillID);

ALTER TABLE InsuranceClaims 
ADD CONSTRAINT fk_claims_visit 
FOREIGN KEY (VisitID) REFERENCES Visit(VisitID);

ALTER TABLE InsuranceClaims 
ADD CONSTRAINT fk_claims_patient 
FOREIGN KEY (PatientID) REFERENCES Patient(PatientID);

ALTER TABLE InsuranceClaims 
ADD CONSTRAINT fk_claims_provider 
FOREIGN KEY (ProviderID) REFERENCES InsuranceProvider(ProviderID);

LOAD DATA LOCAL INFILE 'D:/ExcelR/Projects/Healthcare Analytics/Patient Healthcare/Data/csv/Insurance Claims.csv'
INTO TABLE InsuranceClaims
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select count(*) from InsuranceClaims;

select * from InsuranceClaims LIMIT 10000;

select * from InsuranceClaims where ClaimID ='CLM000001';