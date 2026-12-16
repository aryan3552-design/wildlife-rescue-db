CREATE DATABASE IF NOT EXISTS wildlife_rescue;
USE wildlife_rescue;

CREATE TABLE SPECIES (
    Species_ID INT PRIMARY KEY,
    Scientific_Name VARCHAR(100) NOT NULL UNIQUE,
    Common_Name VARCHAR(100) NOT NULL,
    IUCN_Status VARCHAR(30) NOT NULL CHECK (
        IUCN_Status IN ('Critically Endangered', 'Endangered', 'Vulnerable', 'Near Threatened', 'Least Concern')
    ),
    Habitat_Type VARCHAR(100),
    Diet_Type VARCHAR(20) CHECK (
        Diet_Type IN ('Carnivore', 'Herbivore', 'Omnivore')
    ),
    Average_Lifespan_Years DECIMAL(5,2) CHECK (
        Average_Lifespan_Years IS NULL OR Average_Lifespan_Years > 0
    )
);

CREATE TABLE INCIDENT_REPORT (
    Report_ID INT PRIMARY KEY,
    Date_Reported DATE NOT NULL,
    Time_Reported TIME NOT NULL,
    Caller_Name VARCHAR(100),
    Caller_Contact_No VARCHAR(20) NOT NULL,
    Description_of_Incident TEXT,
    Reported_Area VARCHAR(100),
    Reported_City VARCHAR(100),
    Report_Status VARCHAR(15) NOT NULL DEFAULT 'Pending' CHECK (
        Report_Status IN ('Pending', 'Assigned', 'Closed')
    )
);

CREATE TABLE CARETAKER (
    Staff_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Designation VARCHAR(30) NOT NULL CHECK (
        Designation IN ('Senior Caretaker', 'Caretaker', 'Trainee')
    ),
    Shift VARCHAR(10) NOT NULL CHECK (
        Shift IN ('Morning', 'Evening', 'Night')
    ),
    Contact_No VARCHAR(20) NOT NULL,
    Date_of_Joining DATE
);

CREATE TABLE VOLUNTEER (
    Volunteer_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Contact_No VARCHAR(20) NOT NULL
);

CREATE TABLE VOLUNTEER_SKILL (
    Volunteer_ID INT NOT NULL,
    Skill_Set VARCHAR(60) NOT NULL,
    PRIMARY KEY (Volunteer_ID, Skill_Set),
    CONSTRAINT fk_volunteer_skill_volunteer FOREIGN KEY (Volunteer_ID)
        REFERENCES VOLUNTEER (Volunteer_ID)
);

CREATE TABLE VOLUNTEER_AVAILABILITY (
    Volunteer_ID INT NOT NULL,
    Availability_Day VARCHAR(15) NOT NULL CHECK (
        Availability_Day IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')
    ),
    PRIMARY KEY (Volunteer_ID, Availability_Day),
    CONSTRAINT fk_volunteer_avail_volunteer FOREIGN KEY (Volunteer_ID)
        REFERENCES VOLUNTEER (Volunteer_ID)
);

CREATE TABLE VETERINARIAN (
    Vet_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Specialization VARCHAR(30) NOT NULL CHECK (
        Specialization IN ('Large Mammal', 'Avian', 'Reptile', 'General')
    ),
    License_No VARCHAR(50) NOT NULL UNIQUE,
    Contact_No VARCHAR(20) NOT NULL,
    Years_of_Experience INT CHECK (
        Years_of_Experience IS NULL OR Years_of_Experience >= 0
    )
);

CREATE TABLE RESCUE_OPERATION (
    Rescue_ID INT PRIMARY KEY,
    Report_ID INT NOT NULL UNIQUE,
    Date_of_Rescue DATE NOT NULL,
    Time_of_Rescue TIME NOT NULL,
    Vehicle_Used VARCHAR(80),
    Condition_Found VARCHAR(20) NOT NULL CHECK (
        Condition_Found IN ('Injured', 'Orphaned', 'Trapped', 'Sick', 'Healthy')
    ),
    Outcome_Summary TEXT,
    CONSTRAINT fk_rescue_report FOREIGN KEY (Report_ID)
        REFERENCES INCIDENT_REPORT (Report_ID)
);

CREATE TABLE ANIMAL (
    Animal_ID INT PRIMARY KEY,
    Rescue_ID INT NOT NULL,
    Species_ID INT NOT NULL,
    Common_Name VARCHAR(100) NOT NULL,
    Date_Rescued DATE NOT NULL,
    Age_Estimate_Years DECIMAL(5,2) CHECK (
        Age_Estimate_Years IS NULL OR Age_Estimate_Years >= 0
    ),
    Gender VARCHAR(10) NOT NULL CHECK (
        Gender IN ('Male', 'Female', 'Unknown')
    ),
    Weight_Kg DECIMAL(8,2) CHECK (
        Weight_Kg IS NULL OR Weight_Kg > 0
    ),
    Microchip_No VARCHAR(50) UNIQUE,
    Current_Status VARCHAR(25) NOT NULL CHECK (
        Current_Status IN ('Rescued', 'Under Treatment', 'In Rehabilitation', 'Released', 'Deceased')
    ),
    Rescue_Area VARCHAR(100),
    Rescue_City VARCHAR(100),
    GPS_Coordinates VARCHAR(100),
    CONSTRAINT fk_animal_rescue FOREIGN KEY (Rescue_ID)
        REFERENCES RESCUE_OPERATION (Rescue_ID),
    CONSTRAINT fk_animal_species FOREIGN KEY (Species_ID)
        REFERENCES SPECIES (Species_ID)
);

CREATE TABLE RESCUE_CARETAKER (
    Staff_ID INT NOT NULL,
    Rescue_ID INT NOT NULL,
    Role_in_Operation VARCHAR(30) NOT NULL CHECK (
        Role_in_Operation IN ('Team Lead', 'Support')
    ),
    PRIMARY KEY (Staff_ID, Rescue_ID),
    CONSTRAINT fk_rc_caretaker FOREIGN KEY (Staff_ID)
        REFERENCES CARETAKER (Staff_ID),
    CONSTRAINT fk_rc_rescue FOREIGN KEY (Rescue_ID)
        REFERENCES RESCUE_OPERATION (Rescue_ID)
);

CREATE TABLE RESCUE_VOLUNTEER (
    Volunteer_ID INT NOT NULL,
    Rescue_ID INT NOT NULL,
    Hours_Contributed DECIMAL(6,2) NOT NULL CHECK (
        Hours_Contributed >= 0
    ),
    PRIMARY KEY (Volunteer_ID, Rescue_ID),
    CONSTRAINT fk_rv_volunteer FOREIGN KEY (Volunteer_ID)
        REFERENCES VOLUNTEER (Volunteer_ID),
    CONSTRAINT fk_rv_rescue FOREIGN KEY (Rescue_ID)
        REFERENCES RESCUE_OPERATION (Rescue_ID)
);

CREATE TABLE TREATMENT_RECORD (
    Animal_ID INT NOT NULL,
    Treatment_Seq_No INT NOT NULL,
    Vet_ID INT NOT NULL,
    Diagnosis VARCHAR(255) NOT NULL,
    Date_Started DATE NOT NULL,
    Date_Ended DATE,
    Treatment_Notes TEXT,
    PRIMARY KEY (Animal_ID, Treatment_Seq_No),
    CONSTRAINT fk_treatment_animal FOREIGN KEY (Animal_ID)
        REFERENCES ANIMAL (Animal_ID),
    CONSTRAINT fk_treatment_vet FOREIGN KEY (Vet_ID)
        REFERENCES VETERINARIAN (Vet_ID),
    CONSTRAINT ck_treatment_dates CHECK (
        Date_Ended IS NULL OR Date_Ended >= Date_Started
    )
);

CREATE TABLE TREATMENT_MEDICINE (
    Animal_ID INT NOT NULL,
    Treatment_Seq_No INT NOT NULL,
    Medicine VARCHAR(100) NOT NULL,
    PRIMARY KEY (Animal_ID, Treatment_Seq_No, Medicine),
    CONSTRAINT fk_tm_treatment FOREIGN KEY (Animal_ID, Treatment_Seq_No)
        REFERENCES TREATMENT_RECORD (Animal_ID, Treatment_Seq_No)
);

CREATE TABLE ENCLOSURE (
    Enclosure_ID INT PRIMARY KEY,
    Staff_ID INT NOT NULL,
    Enclosure_Name VARCHAR(100) NOT NULL,
    Type VARCHAR(25) NOT NULL CHECK (
        Type IN ('Quarantine', 'Rehabilitation', 'Permanent', 'Release-Prep')
    ),
    Capacity INT NOT NULL CHECK (
        Capacity > 0
    ),
    Location_within_Centre VARCHAR(150),
    CONSTRAINT fk_enclosure_caretaker FOREIGN KEY (Staff_ID)
        REFERENCES CARETAKER (Staff_ID)
);

CREATE TABLE ANIMAL_ENCLOSURE (
    Animal_ID INT NOT NULL,
    Enclosure_ID INT NOT NULL,
    Date_In DATE NOT NULL,
    Date_Out DATE,
    PRIMARY KEY (Animal_ID, Enclosure_ID, Date_In),
    CONSTRAINT fk_ae_animal FOREIGN KEY (Animal_ID)
        REFERENCES ANIMAL (Animal_ID),
    CONSTRAINT fk_ae_enclosure FOREIGN KEY (Enclosure_ID)
        REFERENCES ENCLOSURE (Enclosure_ID),
    CONSTRAINT ck_ae_dates CHECK (
        Date_Out IS NULL OR Date_Out >= Date_In
    )
);

CREATE TABLE DONOR (
    Donor_ID INT PRIMARY KEY,
    Donor_Name VARCHAR(150) NOT NULL,
    Donor_Type VARCHAR(15) NOT NULL CHECK (
        Donor_Type IN ('Individual', 'Corporate', 'Trust')
    ),
    Contact_No VARCHAR(20),
    Email VARCHAR(120)
);

CREATE TABLE DONATION (
    Donation_ID INT PRIMARY KEY,
    Donor_ID INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (
        Amount > 0
    ),
    Date_of_Donation DATE NOT NULL,
    Mode_of_Payment VARCHAR(20) NOT NULL CHECK (
        Mode_of_Payment IN ('Cash', 'Cheque', 'Online Transfer', 'UPI')
    ),
    Purpose VARCHAR(30) NOT NULL CHECK (
        Purpose IN ('General Fund', 'Animal Sponsorship', 'Enclosure Sponsorship')
    ),
    CONSTRAINT fk_donation_donor FOREIGN KEY (Donor_ID)
        REFERENCES DONOR (Donor_ID)
);

CREATE TABLE DONATION_ANIMAL (
    Donation_ID INT NOT NULL,
    Animal_ID INT NOT NULL,
    Amount_Allocated DECIMAL(12,2) NOT NULL CHECK (
        Amount_Allocated > 0
    ),
    PRIMARY KEY (Donation_ID, Animal_ID),
    CONSTRAINT fk_da_donation FOREIGN KEY (Donation_ID)
        REFERENCES DONATION (Donation_ID),
    CONSTRAINT fk_da_animal FOREIGN KEY (Animal_ID)
        REFERENCES ANIMAL (Animal_ID)
);

CREATE TABLE RELEASE_RECORD (
    Release_ID INT PRIMARY KEY,
    Animal_ID INT NOT NULL UNIQUE,
    Vet_ID INT NOT NULL,
    Date_of_Release DATE NOT NULL,
    Forest_Range VARCHAR(150) NOT NULL,
    GPS_Coordinates VARCHAR(100),
    Release_Method VARCHAR(20) NOT NULL CHECK (
        Release_Method IN ('Soft Release', 'Hard Release')
    ),
    Post_Release_Monitoring_Status VARCHAR(20) NOT NULL CHECK (
        Post_Release_Monitoring_Status IN ('Tagged and Tracked', 'Not Tracked')
    ),
    CONSTRAINT fk_release_animal FOREIGN KEY (Animal_ID)
        REFERENCES ANIMAL (Animal_ID),
    CONSTRAINT fk_release_vet FOREIGN KEY (Vet_ID)
        REFERENCES VETERINARIAN (Vet_ID)
);

INSERT INTO SPECIES (Species_ID, Scientific_Name, Common_Name, IUCN_Status, Habitat_Type, Diet_Type, Average_Lifespan_Years) VALUES
(1, 'Panthera tigris tigris', 'Bengal Tiger', 'Endangered', 'Tropical Forest', 'Carnivore', 15.00),
(2, 'Gyps bengalensis', 'White-rumped Vulture', 'Critically Endangered', 'Savanna and Forest', 'Carnivore', 20.00),
(3, 'Macaca mulatta', 'Rhesus Macaque', 'Least Concern', 'Forest and Urban Edge', 'Omnivore', 25.00);

INSERT INTO INCIDENT_REPORT (Report_ID, Date_Reported, Time_Reported, Caller_Name, Caller_Contact_No, Description_of_Incident, Reported_Area, Reported_City, Report_Status) VALUES
(301, '2026-11-18', '08:30:00', 'Vikram Rana', '9811100001', 'Injured tiger cub near forest border', 'Kalesar Fringe', 'Yamunanagar', 'Assigned'),
(302, '2026-11-25', '09:45:00', 'Anita Verma', '9811100002', 'Weak vulture found near sanctuary cliff', 'Sukhna Edge', 'Chandigarh', 'Assigned'),
(303, '2026-12-08', '10:15:00', 'Suresh Negi', '9811100003', 'Macaque trapped in highway mesh', 'Pinjore Belt', 'Panchkula', 'Pending'),
(304, '2026-12-09', '09:15:00', 'Pooja Gill', '9811100004', 'Injured animal reported near highway', 'Pinjore Belt', 'Panchkula', 'Pending');

INSERT INTO CARETAKER (Staff_ID, Name, Designation, Shift, Contact_No, Date_of_Joining) VALUES
(101, 'Raghav Sharma', 'Senior Caretaker', 'Morning', '9822200001', '2022-04-10'),
(102, 'Meera Nair', 'Caretaker', 'Evening', '9822200002', '2023-01-15');

INSERT INTO VOLUNTEER (Volunteer_ID, Name, Contact_No) VALUES
(11, 'Karan Thakur', '9833300001'),
(12, 'Neha Kapoor', '9833300002');

INSERT INTO VOLUNTEER_SKILL (Volunteer_ID, Skill_Set) VALUES
(11, 'First Aid'),
(12, 'Animal Handling');

INSERT INTO VOLUNTEER_AVAILABILITY (Volunteer_ID, Availability_Day) VALUES
(11, 'Saturday'),
(12, 'Sunday');

INSERT INTO VETERINARIAN (Vet_ID, Name, Specialization, License_No, Contact_No, Years_of_Experience) VALUES
(201, 'Dr. Arjun Mehta', 'Large Mammal', 'VET-LIC-201', '9844400001', 9),
(202, 'Dr. Kavita Rao', 'Avian', 'VET-LIC-202', '9844400002', 7);

INSERT INTO RESCUE_OPERATION (Rescue_ID, Report_ID, Date_of_Rescue, Time_of_Rescue, Vehicle_Used, Condition_Found, Outcome_Summary) VALUES
(401, 301, '2026-11-18', '09:15:00', 'Rescue Jeep RJ-01', 'Injured', 'Shifted to rehabilitation centre'),
(402, 302, '2026-11-25', '10:30:00', 'Rescue Van RJ-02', 'Sick', 'Admitted to quarantine ward');

INSERT INTO ANIMAL (Animal_ID, Rescue_ID, Species_ID, Common_Name, Date_Rescued, Age_Estimate_Years, Gender, Weight_Kg, Microchip_No, Current_Status, Rescue_Area, Rescue_City, GPS_Coordinates) VALUES
(501, 401, 1, 'Bengal Tiger Cub', '2026-11-18', 1.50, 'Male', 42.50, 'MC-TIG-901', 'In Rehabilitation', 'Kalesar Fringe', 'Yamunanagar', '30.3800 N, 77.5500 E'),
(502, 402, 2, 'White-rumped Vulture', '2026-11-25', 5.00, 'Female', 4.80, 'MC-VUL-902', 'Under Treatment', 'Sukhna Edge', 'Chandigarh', '30.7400 N, 76.8180 E');

INSERT INTO RESCUE_CARETAKER (Staff_ID, Rescue_ID, Role_in_Operation) VALUES
(101, 401, 'Team Lead'),
(102, 402, 'Team Lead');

INSERT INTO RESCUE_VOLUNTEER (Volunteer_ID, Rescue_ID, Hours_Contributed) VALUES
(11, 401, 6.00),
(12, 402, 4.50);

INSERT INTO TREATMENT_RECORD (Animal_ID, Treatment_Seq_No, Vet_ID, Diagnosis, Date_Started, Date_Ended, Treatment_Notes) VALUES
(501, 1, 201, 'Minor paw laceration', '2026-11-19', '2026-11-28', 'Recovered and cleared'),
(502, 1, 202, 'Dehydration and wing strain', '2026-11-26', NULL, 'Ongoing treatment');

INSERT INTO TREATMENT_MEDICINE (Animal_ID, Treatment_Seq_No, Medicine) VALUES
(501, 1, 'Amoxicillin'),
(502, 1, 'Electrolyte Therapy');

INSERT INTO ENCLOSURE (Enclosure_ID, Staff_ID, Enclosure_Name, Type, Capacity, Location_within_Centre) VALUES
(601, 101, 'Big Cat Rehab Zone A', 'Rehabilitation', 1, 'North Wing'),
(602, 102, 'Avian Quarantine Ward', 'Quarantine', 4, 'East Wing');

INSERT INTO ANIMAL_ENCLOSURE (Animal_ID, Enclosure_ID, Date_In, Date_Out) VALUES
(501, 601, '2026-11-19', '2026-12-05'),
(502, 602, '2026-11-26', NULL);

INSERT INTO DONOR (Donor_ID, Donor_Name, Donor_Type, Contact_No, Email) VALUES
(701, 'GreenEarth Foundation', 'Trust', '9855500001', 'contact@greenearth.org'),
(702, 'Aarav Malhotra', 'Individual', '9855500002', 'aarav.m@example.com');

INSERT INTO DONATION (Donation_ID, Donor_ID, Amount, Date_of_Donation, Mode_of_Payment, Purpose) VALUES
(801, 701, 150000.00, '2026-11-10', 'Online Transfer', 'General Fund'),
(802, 702, 25000.00, '2026-11-27', 'UPI', 'Animal Sponsorship');

INSERT INTO DONATION_ANIMAL (Donation_ID, Animal_ID, Amount_Allocated) VALUES
(802, 502, 15000.00);

DROP PROCEDURE IF EXISTS Register_Rescue_And_Intake;
DELIMITER $$
CREATE PROCEDURE Register_Rescue_And_Intake(
    IN  p_Report_ID INT,
    IN  p_Rescue_ID INT,
    IN  p_Date_of_Rescue DATE,
    IN  p_Time_of_Rescue TIME,
    IN  p_Vehicle_Used VARCHAR(80),
    IN  p_Condition_Found VARCHAR(20),
    IN  p_Outcome_Summary TEXT,
    IN  p_Animal_ID INT,
    IN  p_Species_ID INT,
    IN  p_Common_Name VARCHAR(100),
    IN  p_Age_Estimate_Years DECIMAL(5,2),
    IN  p_Gender VARCHAR(10),
    IN  p_Weight_Kg DECIMAL(8,2),
    IN  p_Microchip_No VARCHAR(50),
    IN  p_Rescue_Area VARCHAR(100),
    IN  p_Rescue_City VARCHAR(100),
    IN  p_GPS_Coordinates VARCHAR(100),
    IN  p_Lead_Staff_ID INT,
    OUT p_Status_Message VARCHAR(255)
)
BEGIN
    DECLARE v_report_status VARCHAR(15);

    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_Status_Message = 'Error: Duplicate Rescue_ID, Animal_ID, Microchip_No, or already-assigned Report_ID';
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_Status_Message = 'Error: Referenced Report_ID, Species_ID, or Staff_ID does not exist';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        IF p_Status_Message IS NULL OR p_Status_Message = '' THEN
            SET p_Status_Message = 'Error: Rescue intake rolled back due to invalid input or constraint failure';
        END IF;
    END;

    SET p_Status_Message = '';
    START TRANSACTION;

    SELECT Report_Status INTO v_report_status
    FROM INCIDENT_REPORT
    WHERE Report_ID = p_Report_ID
    FOR UPDATE;

    IF v_report_status IS NULL THEN
        SET p_Status_Message = 'Error: Incident Report_ID does not exist';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Incident Report_ID not found';
    ELSEIF v_report_status <> 'Pending' THEN
        SET p_Status_Message = CONCAT('Error: Incident Report is already ', v_report_status);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Incident Report is not Pending';
    END IF;

    INSERT INTO RESCUE_OPERATION (
        Rescue_ID, Report_ID, Date_of_Rescue, Time_of_Rescue,
        Vehicle_Used, Condition_Found, Outcome_Summary
    ) VALUES (
        p_Rescue_ID, p_Report_ID, p_Date_of_Rescue, p_Time_of_Rescue,
        p_Vehicle_Used, p_Condition_Found, p_Outcome_Summary
    );

    INSERT INTO ANIMAL (
        Animal_ID, Rescue_ID, Species_ID, Common_Name, Date_Rescued,
        Age_Estimate_Years, Gender, Weight_Kg, Microchip_No, Current_Status,
        Rescue_Area, Rescue_City, GPS_Coordinates
    ) VALUES (
        p_Animal_ID, p_Rescue_ID, p_Species_ID, p_Common_Name, p_Date_of_Rescue,
        p_Age_Estimate_Years, p_Gender, p_Weight_Kg, p_Microchip_No, 'Rescued',
        p_Rescue_Area, p_Rescue_City, p_GPS_Coordinates
    );

    INSERT INTO RESCUE_CARETAKER (Staff_ID, Rescue_ID, Role_in_Operation)
    VALUES (p_Lead_Staff_ID, p_Rescue_ID, 'Team Lead');

    UPDATE INCIDENT_REPORT
    SET Report_Status = 'Assigned'
    WHERE Report_ID = p_Report_ID;

    COMMIT;
    SET p_Status_Message = CONCAT('Rescue #', p_Rescue_ID, ' and Animal #', p_Animal_ID, ' registered successfully');
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS Process_Animal_Release;
DELIMITER $$
CREATE PROCEDURE Process_Animal_Release(
    IN    p_Release_ID INT,
    IN    p_Animal_ID INT,
    IN    p_Vet_ID INT,
    IN    p_Date_of_Release DATE,
    IN    p_Forest_Range VARCHAR(150),
    IN    p_GPS_Coordinates VARCHAR(100),
    IN    p_Release_Method VARCHAR(20),
    IN    p_Monitoring_Status VARCHAR(20),
    OUT   p_Total_Rehab_Days INT,
    INOUT p_Remarks VARCHAR(255)
)
BEGIN
    DECLARE v_current_status VARCHAR(25);
    DECLARE v_date_rescued DATE;
    DECLARE v_open_treatments INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_Total_Rehab_Days = -1;
        IF p_Remarks NOT LIKE 'Error:%' THEN
            SET p_Remarks = CONCAT('Error: Release aborted due to constraint or invalid ID. ', p_Remarks);
        END IF;
    END;

    START TRANSACTION;

    SELECT Current_Status, Date_Rescued
    INTO v_current_status, v_date_rescued
    FROM ANIMAL
    WHERE Animal_ID = p_Animal_ID
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SET p_Remarks = 'Error: Animal_ID does not exist';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Animal_ID does not exist';
    ELSEIF v_current_status IN ('Released', 'Deceased') THEN
        SET p_Remarks = CONCAT('Error: Animal is already marked as ', v_current_status);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Animal not eligible for release';
    END IF;

    SELECT COUNT(*)
    INTO v_open_treatments
    FROM TREATMENT_RECORD
    WHERE Animal_ID = p_Animal_ID
      AND Date_Ended IS NULL;

    IF v_open_treatments > 0 THEN
        SET p_Remarks = 'Error: Animal still has active medical treatment (Date_Ended IS NULL)';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot release animal under active treatment';
    END IF;

    IF p_Date_of_Release < v_date_rescued THEN
        SET p_Remarks = 'Error: Date_of_Release cannot precede Date_Rescued';
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid release date';
    END IF;

    UPDATE ANIMAL_ENCLOSURE
    SET Date_Out = p_Date_of_Release
    WHERE Animal_ID = p_Animal_ID
      AND Date_Out IS NULL;

    INSERT INTO RELEASE_RECORD (
        Release_ID, Animal_ID, Vet_ID, Date_of_Release,
        Forest_Range, GPS_Coordinates, Release_Method, Post_Release_Monitoring_Status
    ) VALUES (
        p_Release_ID, p_Animal_ID, p_Vet_ID, p_Date_of_Release,
        p_Forest_Range, p_GPS_Coordinates, p_Release_Method, p_Monitoring_Status
    );

    UPDATE ANIMAL
    SET Current_Status = 'Released'
    WHERE Animal_ID = p_Animal_ID;

    SET p_Total_Rehab_Days = DATEDIFF(p_Date_of_Release, v_date_rescued);
    SET p_Remarks = CONCAT('Animal #', p_Animal_ID, ' released successfully (', p_Remarks, ')');

    COMMIT;
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS Generate_Enclosure_Occupancy_Audit;
DELIMITER $$
CREATE PROCEDURE Generate_Enclosure_Occupancy_Audit()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_cursor_open TINYINT DEFAULT 0;
    DECLARE v_enc_id INT;
    DECLARE v_enc_name VARCHAR(100);
    DECLARE v_enc_type VARCHAR(25);
    DECLARE v_capacity INT;
    DECLARE v_caretaker VARCHAR(100);
    DECLARE v_active_count INT DEFAULT 0;
    DECLARE v_utilization DECIMAL(5,2) DEFAULT 0.00;
    DECLARE v_status_label VARCHAR(25);

    DECLARE enclosure_cursor CURSOR FOR
        SELECT e.Enclosure_ID, e.Enclosure_Name, e.Type, e.Capacity, c.Name
        FROM ENCLOSURE e
        INNER JOIN CARETAKER c ON e.Staff_ID = c.Staff_ID
        ORDER BY e.Enclosure_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE enclosure_cursor;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS Enclosure_Audit_Result;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error occurred while generating Enclosure Occupancy Audit';
    END;

    DROP TEMPORARY TABLE IF EXISTS Enclosure_Audit_Result;
    CREATE TEMPORARY TABLE Enclosure_Audit_Result (
        Enclosure_ID INT,
        Enclosure_Name VARCHAR(100),
        Type VARCHAR(25),
        Caretaker VARCHAR(100),
        Capacity INT,
        Occupancy INT,
        Slots INT,
        Util_Pct DECIMAL(5,2),
        Status VARCHAR(25)
    );

    OPEN enclosure_cursor;
    SET v_cursor_open = 1;

    audit_loop: LOOP
        FETCH enclosure_cursor INTO v_enc_id, v_enc_name, v_enc_type, v_capacity, v_caretaker;
        IF done = 1 THEN
            LEAVE audit_loop;
        END IF;

        SELECT COUNT(*) INTO v_active_count
        FROM ANIMAL_ENCLOSURE
        WHERE Enclosure_ID = v_enc_id
          AND Date_Out IS NULL;

        SET v_utilization = ROUND((v_active_count / v_capacity) * 100, 2);

        IF v_active_count >= v_capacity THEN
            SET v_status_label = 'FULL';
        ELSE
            SET v_status_label = 'AVAILABLE';
        END IF;

        INSERT INTO Enclosure_Audit_Result VALUES (
            v_enc_id, v_enc_name, v_enc_type, v_caretaker,
            v_capacity, v_active_count, (v_capacity - v_active_count),
            v_utilization, v_status_label
        );
    END LOOP;

    CLOSE enclosure_cursor;
    SET v_cursor_open = 0;

    SELECT * FROM Enclosure_Audit_Result;
    DROP TEMPORARY TABLE Enclosure_Audit_Result;
END $$
DELIMITER ;

DROP PROCEDURE IF EXISTS Endangered_Animal_Care_Report;
DELIMITER $$
CREATE PROCEDURE Endangered_Animal_Care_Report()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_cursor_open TINYINT DEFAULT 0;
    DECLARE v_animal_id INT;
    DECLARE v_common_name VARCHAR(100);
    DECLARE v_sci_name VARCHAR(100);
    DECLARE v_iucn VARCHAR(30);
    DECLARE v_status VARCHAR(25);
    DECLARE v_date_rescued DATE;
    DECLARE v_treatment_count INT DEFAULT 0;
    DECLARE v_sponsored_amt DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_days_in_care INT DEFAULT 0;

    DECLARE endangered_cursor CURSOR FOR
        SELECT a.Animal_ID, a.Common_Name, s.Scientific_Name, s.IUCN_Status,
               a.Current_Status, a.Date_Rescued
        FROM ANIMAL a
        INNER JOIN SPECIES s ON a.Species_ID = s.Species_ID
        WHERE s.IUCN_Status IN ('Critically Endangered', 'Endangered', 'Vulnerable')
          AND a.Current_Status NOT IN ('Released', 'Deceased')
        ORDER BY FIELD(s.IUCN_Status, 'Critically Endangered', 'Endangered', 'Vulnerable'),
                 a.Date_Rescued ASC;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE endangered_cursor;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS Endangered_Care_Result;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Failed to compile Endangered Animal Care Report';
    END;

    DROP TEMPORARY TABLE IF EXISTS Endangered_Care_Result;
    CREATE TEMPORARY TABLE Endangered_Care_Result (
        Animal_ID INT,
        Common_Name VARCHAR(100),
        Scientific_Name VARCHAR(100),
        IUCN_Status VARCHAR(30),
        Current_Status VARCHAR(25),
        Days INT,
        Treatments INT,
        Funds_INR DECIMAL(12,2)
    );

    OPEN endangered_cursor;
    SET v_cursor_open = 1;

    care_loop: LOOP
        FETCH endangered_cursor INTO v_animal_id, v_common_name, v_sci_name,
                                     v_iucn, v_status, v_date_rescued;
        IF done = 1 THEN
            LEAVE care_loop;
        END IF;

        SET v_days_in_care = DATEDIFF(CURDATE(), v_date_rescued);

        SELECT COUNT(*) INTO v_treatment_count
        FROM TREATMENT_RECORD
        WHERE Animal_ID = v_animal_id;

        SELECT COALESCE(SUM(Amount_Allocated), 0.00) INTO v_sponsored_amt
        FROM DONATION_ANIMAL
        WHERE Animal_ID = v_animal_id;

        INSERT INTO Endangered_Care_Result VALUES (
            v_animal_id, v_common_name, v_sci_name, v_iucn,
            v_status, v_days_in_care, v_treatment_count, v_sponsored_amt
        );
    END LOOP;

    CLOSE endangered_cursor;
    SET v_cursor_open = 0;

    SELECT * FROM Endangered_Care_Result;
    DROP TEMPORARY TABLE Endangered_Care_Result;
END $$
DELIMITER ;

DROP FUNCTION IF EXISTS Get_Donor_Total_Contribution;
DELIMITER $$
CREATE FUNCTION Get_Donor_Total_Contribution(p_Donor_ID INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_donor_exists INT DEFAULT 0;
    DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;

    IF p_Donor_ID IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Donor_ID cannot be NULL';
    END IF;

    SELECT COUNT(*) INTO v_donor_exists
    FROM DONOR
    WHERE Donor_ID = p_Donor_ID;

    IF v_donor_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Invalid Donor_ID - donor does not exist';
    END IF;

    SELECT COALESCE(SUM(Amount), 0.00) INTO v_total
    FROM DONATION
    WHERE Donor_ID = p_Donor_ID;

    RETURN v_total;
END $$
DELIMITER ;

DROP FUNCTION IF EXISTS Calculate_Animal_Stay_Days;
DELIMITER $$
CREATE FUNCTION Calculate_Animal_Stay_Days(p_Animal_ID INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_status VARCHAR(25);
    DECLARE v_date_rescued DATE;
    DECLARE v_end_date DATE;

    IF p_Animal_ID IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Animal_ID cannot be NULL';
    END IF;

    SELECT Current_Status, Date_Rescued
    INTO v_status, v_date_rescued
    FROM ANIMAL
    WHERE Animal_ID = p_Animal_ID;

    IF v_date_rescued IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Invalid Animal_ID - animal record not found';
    END IF;

    IF v_status = 'Released' THEN
        SELECT COALESCE(Date_of_Release, CURDATE())
        INTO v_end_date
        FROM RELEASE_RECORD
        WHERE Animal_ID = p_Animal_ID;
    ELSEIF v_status = 'Deceased' THEN
        SELECT COALESCE(
            (SELECT MAX(Date_Out) FROM ANIMAL_ENCLOSURE WHERE Animal_ID = p_Animal_ID),
            (SELECT MAX(Date_Ended) FROM TREATMENT_RECORD WHERE Animal_ID = p_Animal_ID),
            CURDATE()
        ) INTO v_end_date;
    ELSE
        SET v_end_date = CURDATE();
    END IF;

    RETURN GREATEST(0, DATEDIFF(v_end_date, v_date_rescued));
END $$
DELIMITER ;

DROP TRIGGER IF EXISTS Check_Enclosure_Capacity_Before_Insert;
DELIMITER $$
CREATE TRIGGER Check_Enclosure_Capacity_Before_Insert
BEFORE INSERT ON ANIMAL_ENCLOSURE
FOR EACH ROW
BEGIN
    DECLARE v_max_capacity INT;
    DECLARE v_current_occupancy INT DEFAULT 0;
    DECLARE v_animal_status VARCHAR(25);
    DECLARE v_active_stays INT DEFAULT 0;

    SELECT Current_Status INTO v_animal_status
    FROM ANIMAL
    WHERE Animal_ID = NEW.Animal_ID;

    IF v_animal_status IN ('Released', 'Deceased') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enclosure admission blocked: Animal is already Released or Deceased';
    END IF;

    IF NEW.Date_Out IS NULL THEN
        SELECT COUNT(*) INTO v_active_stays
        FROM ANIMAL_ENCLOSURE
        WHERE Animal_ID = NEW.Animal_ID
          AND Date_Out IS NULL;

        IF v_active_stays > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Enclosure admission blocked: Animal already has an active enclosure stay';
        END IF;

        SELECT Capacity INTO v_max_capacity
        FROM ENCLOSURE
        WHERE Enclosure_ID = NEW.Enclosure_ID;

        SELECT COUNT(*) INTO v_current_occupancy
        FROM ANIMAL_ENCLOSURE
        WHERE Enclosure_ID = NEW.Enclosure_ID
          AND Date_Out IS NULL;

        IF v_current_occupancy >= v_max_capacity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Enclosure admission blocked: Target enclosure has reached maximum capacity';
        END IF;
    END IF;
END $$
DELIMITER ;

DROP TRIGGER IF EXISTS Validate_Donation_Allocation_Before_Update;
DELIMITER $$
CREATE TRIGGER Validate_Donation_Allocation_Before_Update
BEFORE UPDATE ON DONATION_ANIMAL
FOR EACH ROW
BEGIN
    DECLARE v_total_donation DECIMAL(12,2);
    DECLARE v_other_allocated DECIMAL(12,2) DEFAULT 0.00;

    IF NEW.Amount_Allocated <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Allocation update rejected: Amount_Allocated must be greater than zero';
    END IF;

    SELECT Amount INTO v_total_donation
    FROM DONATION
    WHERE Donation_ID = NEW.Donation_ID;

    SELECT COALESCE(SUM(Amount_Allocated), 0.00) INTO v_other_allocated
    FROM DONATION_ANIMAL
    WHERE Donation_ID = NEW.Donation_ID
      AND NOT (Donation_ID = OLD.Donation_ID AND Animal_ID = OLD.Animal_ID);

    IF (v_other_allocated + NEW.Amount_Allocated) > v_total_donation THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Allocation update rejected: Total allocated funds exceed parent Donation Amount';
    END IF;
END $$
DELIMITER ;

CALL Register_Rescue_And_Intake(
    303, 403, '2026-12-08', '11:10:00', 'Rescue Jeep RJ-04', 'Trapped',
    'Freed from highway perimeter mesh without fractures',
    503, 3, 'Rhesus Macaque', 4.00, 'Male', 8.40, 'MC-MAC-903',
    'Pinjore Belt', 'Panchkula', '30.7940 N, 76.9148 E', 102, @intake_msg
);
SELECT @intake_msg AS Message;

CALL Register_Rescue_And_Intake(
    999, 404, '2026-12-09', '10:00:00', 'Rescue Jeep RJ-04', 'Injured',
    'Test invalid report', 504, 3, 'Rhesus Macaque', 2.00, 'Female', 6.10, 'MC-MAC-904',
    'Pinjore Belt', 'Panchkula', '30.7940 N, 76.9148 E', 102, @intake_msg
);
SELECT @intake_msg AS Message;

CALL Register_Rescue_And_Intake(
    304, 404, '2026-12-09', '10:00:00', 'Rescue Jeep RJ-04', 'Injured',
    'Test invalid species', 504, 999, 'Unknown Bird', 1.00, 'Unknown', 1.20, 'MC-UNK-904',
    'Pinjore Belt', 'Panchkula', '30.7940 N, 76.9148 E', 102, @intake_msg
);
SELECT @intake_msg AS Message;

SET @rel_notes = 'Cleared by Wildlife Board';
CALL Process_Animal_Release(
    901, 501, 201, '2026-12-09', 'Kalesar National Park Core',
    '30.4015 N, 77.5710 E', 'Soft Release', 'Tagged and Tracked',
    @rehab_days, @rel_notes
);
SELECT @rehab_days AS Total_Rehab_Days, @rel_notes AS Message;

SET @rel_notes = 'Premature release attempt';
CALL Process_Animal_Release(
    902, 502, 202, '2026-12-09', 'Sukhna Wildlife Sanctuary',
    '30.7450 N, 76.8200 E', 'Hard Release', 'Not Tracked',
    @rehab_days, @rel_notes
);
SELECT @rehab_days AS Total_Rehab_Days, @rel_notes AS Message;

CALL Generate_Enclosure_Occupancy_Audit();
CALL Endangered_Animal_Care_Report();

SELECT Get_Donor_Total_Contribution(701) AS Total_Donated_INR;
SELECT Donor_ID, Donor_Name, Donor_Type, Get_Donor_Total_Contribution(Donor_ID) AS Total_Donated_Till_Date
FROM DONOR
ORDER BY Total_Donated_Till_Date DESC;

SELECT Calculate_Animal_Stay_Days(501) AS Stay_Days;
SELECT Animal_ID, Common_Name, Current_Status, Date_Rescued, Calculate_Animal_Stay_Days(Animal_ID) AS Length_of_Stay_Days
FROM ANIMAL
ORDER BY Animal_ID;

INSERT INTO ANIMAL_ENCLOSURE (Animal_ID, Enclosure_ID, Date_In, Date_Out)
VALUES (503, 601, '2026-12-09', NULL);

INSERT INTO ANIMAL_ENCLOSURE (Animal_ID, Enclosure_ID, Date_In, Date_Out)
VALUES (502, 601, '2026-12-10', NULL);

UPDATE DONATION_ANIMAL
SET Amount_Allocated = 20000.00
WHERE Donation_ID = 802 AND Animal_ID = 502;

UPDATE DONATION_ANIMAL
SET Amount_Allocated = 30000.00
WHERE Donation_ID = 802 AND Animal_ID = 502;

SHOW PROCEDURE STATUS WHERE Db = 'wildlife_rescue';
SHOW FUNCTION STATUS WHERE Db = 'wildlife_rescue';
SHOW TRIGGERS FROM wildlife_rescue;
