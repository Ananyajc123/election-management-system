DROP DATABASE IF EXISTS ElectionDB;
CREATE DATABASE ElectionDB;
USE ElectionDB;
SET SQL_SAFE_UPDATES = 0;

-- ------------------------------------------------------------
-- TABLES
-- ------------------------------------------------------------

CREATE TABLE Parties (
    party_id INT PRIMARY KEY AUTO_INCREMENT,
    party_name VARCHAR(100) NOT NULL UNIQUE,
    symbol VARCHAR(50) UNIQUE,
    founded_year YEAR,
    headquarters_address VARCHAR(200),
    leader_name VARCHAR(100),
    office_mail VARCHAR(100)
);

CREATE TABLE PartyContact (
    party_id INT,
    contact_number VARCHAR(15),
    PRIMARY KEY (party_id, contact_number),
    FOREIGN KEY (party_id) REFERENCES Parties(party_id)
);

CREATE TABLE Voters (
    voter_id INT PRIMARY KEY AUTO_INCREMENT,
    voter_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male','Female','Other'),
    street VARCHAR(100),
    city VARCHAR(100),
    zip VARCHAR(20),
    constituency VARCHAR(100) NOT NULL,
    registration_date DATE DEFAULT (CURRENT_DATE()),
    email VARCHAR(100),
    phone VARCHAR(20),
    UNIQUE (voter_name, date_of_birth)
);

CREATE TABLE PollingStations (
    station_id INT PRIMARY KEY AUTO_INCREMENT,
    station_name VARCHAR(100) NOT NULL,
    capacity INT DEFAULT 500,
    street VARCHAR(100),
    city VARCHAR(100),
    zip VARCHAR(20),
    address VARCHAR(200),
    open_time TIME DEFAULT '08:00:00',
    close_time TIME DEFAULT '17:00:00',
    incharge_name VARCHAR(100),
    incharge_contact VARCHAR(20)
);

CREATE TABLE Candidates (
    candidate_id INT PRIMARY KEY AUTO_INCREMENT,
    candidate_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    qualification VARCHAR(50),
    party_id INT,
    constituency VARCHAR(100) NOT NULL,
    station_id INT,  -- ✅ NEW COLUMN ADDED
    street VARCHAR(100),
    city VARCHAR(100),
    zip VARCHAR(20),
    gender ENUM('Male','Female','Other'),
    email VARCHAR(100),
    FOREIGN KEY (party_id) REFERENCES Parties(party_id),
    FOREIGN KEY (station_id) REFERENCES PollingStations(station_id)  -- ✅ NEW FOREIGN KEY
);

CREATE TABLE Elections (
    election_id INT PRIMARY KEY AUTO_INCREMENT,
    election_name VARCHAR(100) NOT NULL,
    type VARCHAR(50),
    description VARCHAR(255),
    year YEAR,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    organizer VARCHAR(100),
    location VARCHAR(100),
    status ENUM('Upcoming','Ongoing','Completed') DEFAULT 'Upcoming',
    CHECK (end_date >= start_date)
);

CREATE TABLE ElectionStaff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_name VARCHAR(100) NOT NULL,
    role VARCHAR(50),
    employment_date DATE,
    salary DECIMAL(10,2),
    street VARCHAR(100),
    city VARCHAR(100),
    zip VARCHAR(20),
    address VARCHAR(200),
    contact VARCHAR(20),
    station_id INT,
    supervisor_id INT,
    FOREIGN KEY (station_id) REFERENCES PollingStations(station_id),
    FOREIGN KEY (supervisor_id) REFERENCES ElectionStaff(staff_id)
);

CREATE TABLE Votes (
    vote_id INT PRIMARY KEY AUTO_INCREMENT,
    voter_id INT NOT NULL,
    candidate_id INT NOT NULL,
    election_id INT NOT NULL,
    station_id INT,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    method_of_voting ENUM('EVM', 'Postal') DEFAULT 'EVM',
    vote_status ENUM('Valid', 'Invalid') DEFAULT 'Valid',
    FOREIGN KEY (voter_id) REFERENCES Voters(voter_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id),
    FOREIGN KEY (election_id) REFERENCES Elections(election_id),
    FOREIGN KEY (station_id) REFERENCES PollingStations(station_id),
    UNIQUE (voter_id, election_id)
);
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('voter', 'staff', 'candidate') NOT NULL,
    reference_id INT,  -- Links to voter_id, staff_id, or candidate_id
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);
CREATE TABLE CandidateFor (
    candidate_id INT,
    election_id INT,
    PRIMARY KEY (candidate_id, election_id),
    FOREIGN KEY (candidate_id) REFERENCES Candidates(candidate_id),
    FOREIGN KEY (election_id) REFERENCES Elections(election_id)
);

CREATE TABLE Held_At (
    election_id INT,
    station_id INT,
    PRIMARY KEY (election_id, station_id),
    FOREIGN KEY (election_id) REFERENCES Elections(election_id),
    FOREIGN KEY (station_id) REFERENCES PollingStations(station_id)
);

CREATE TABLE ElectionLogs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    log_message VARCHAR(255) NOT NULL,
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------
-- SAMPLE DATA
-- ------------------------------------------------------------

INSERT INTO Parties (party_name, symbol, founded_year, headquarters_address, leader_name, office_mail) VALUES 
('National Progressive Front', 'Elephant', 1980, 'Delhi Main HQ', 'Mukesh Sinha', 'npf@hq.org'),
('Common Man Party', 'Broom', 2012, 'Bangalore Office', 'Meera Nair', 'cmp@office.org'),
('Regional Democratic Alliance', 'Star', 1995, 'Mumbai Tower', 'Harish Bajaj', 'rda@mumbai.org'),
('Green Sustainability Party', 'Tree', 2005, 'Chennai Central', 'Leela Pillai', 'gsp@chennai.org'),
('Workers Unity League', 'Hammer', 1950, 'Kolkata Sector', 'Vijay Das', 'wul@kolkata.org');

INSERT INTO PartyContact (party_id, contact_number) VALUES
(1, '9810012345'), (2, '9820023456'), (3, '9830034567'), (4, '9840045678'), (5, '9850056789');

INSERT INTO Elections (election_name, type, description, year, start_date, end_date, organizer, location) VALUES 
('General Election 2024', 'General', 'National level general elections', 2024, '2024-04-15', '2024-05-30', 'Election Commission', 'Delhi'),
('State Assembly 2025', 'State', 'State legislative assembly polls', 2025, '2025-10-01', '2025-10-01', 'State EC', 'Bangalore'),
('Municipal By-Election', 'Local', 'Urban municipal by-election', 2026, '2026-03-01', '2026-03-01', 'Municipal Council', 'Bangalore');

INSERT INTO PollingStations (station_name, street, city, zip, address, open_time, close_time, incharge_name, incharge_contact) VALUES
('PESU Polling Center', 'Outer Ring Road', 'Bangalore', '560085', 'PES University Campus', '08:00:00', '17:00:00', 'Mr. Suresh R', '9988776655'),
('Govt School RT Nagar', 'Main Street', 'Bangalore', '560032', 'Near Bus Stop', '08:00:00', '17:00:00', 'Ms. Leena S', '9911223344'),
('Koramangala Community Hall', '1st Block Junction', 'Bangalore', '560034', 'Community Center', '08:00:00', '17:00:00', 'Mr. David M', '9933445566'),
('HSR Layout Sector 4', 'Sector 4', 'Bangalore', '560102', 'Near Water Tank', '08:00:00', '17:00:00', 'Ms. Anjali P', '9955667788'),
('Whitefield Govt School', 'Main Road', 'Bangalore', '560066', 'Near Mall', '08:00:00', '17:00:00', 'Mr. Harish K', '9900112233'),
('Electronic City Center', 'Phase 1 Circle', 'Bangalore', '560100', 'Circle Area', '08:00:00', '17:00:00', 'Ms. Nitya V', '9922445566');

-- Candidates (✅ NOW WITH station_id)
INSERT INTO Candidates (candidate_name, date_of_birth, party_id, constituency, station_id, qualification, street, city, zip, gender, email) VALUES
('Ravi Kumar', '1975-03-01', 1, 'Bangalore South', 1, 'M.Tech', 'RK Street', 'Bangalore', '560068', 'Male', 'ravikumar@npf.org'),
('Lata Rao', '1982-05-20', 3, 'Bangalore South', 1, 'L.L.B.', 'LR Lane', 'Bangalore', '560069', 'Female', 'latarao@rda.org'),
('Meera Singh', '1985-07-10', 2, 'Bangalore North', 2, 'M.A.', 'MS Road', 'Bangalore', '560070', 'Female', 'meera@cmp.org'),
('Suresh Hegde', '1968-12-12', 1, 'Bangalore North', 3, 'B.Sc.', 'SH Marg', 'Bangalore', '560071', 'Male', 'suresh@npf.org'),
('Ashok Bhat', '1970-11-11', 2, 'Bangalore Central', 4, 'B.E.', 'AB Avenue', 'Bangalore', '560072', 'Male', 'ashok@cmp.org'),
('Kavya N', '1990-01-01', 4, 'Bangalore Central', 4, 'Ph.D.', 'KN Cross', 'Bangalore', '560073', 'Female', 'kavya@gsp.org'),
('Pramod V', '1965-06-15', 3, 'Bangalore Central', 4, 'M.B.A.', 'PV Nagar', 'Bangalore', '560074', 'Male', 'pramod@rda.org'),
('Sunita J', '1992-04-20', 1, 'Bangalore South', 1, 'B.A.', 'SJ Road', 'Bangalore', '560075', 'Female', 'sunita@npf.org');

-- Voters (30 samples)
INSERT INTO Voters (voter_name, date_of_birth, gender, street, city, zip, constituency, registration_date, email, phone) VALUES 
('Ananya JC', '2004-05-15', 'Female', 'PESU South Campus Area', 'Bangalore', '560085', 'Bangalore South', DEFAULT, 'ananya@email.com', '900000001'),
('Anusha', '2003-09-20', 'Female', 'BTM Layout', 'Bangalore', '560029', 'Bangalore North', DEFAULT, 'anusha@email.com', '900000002'),
('Ramesh V', '1995-11-01', 'Male', 'Jayanagar 9th Block', 'Bangalore', '560041', 'Bangalore South', DEFAULT, 'ramesh@email.com', '900000003'),
('Priya K', '2000-01-25', 'Female', 'RT Nagar', 'Bangalore', '560032', 'Bangalore North', DEFAULT, 'priya@email.com', '900000004'),
('Girish T', '1988-03-10', 'Male', 'Koramangala 1st Block', 'Bangalore', '560034', 'Bangalore Central', DEFAULT, 'girish@email.com', '900000005'),
('Sunitha R', '1970-12-05', 'Female', 'Indiranagar Main', 'Bangalore', '560038', 'Bangalore Central', DEFAULT, 'sunitha@email.com', '900000006'),
('Vishal M', '2002-08-22', 'Male', 'Electronic City Phase 1', 'Bangalore', '560100', 'Bangalore South', DEFAULT, 'vishal@email.com', '900000007'),
('Nandini S', '1990-06-18', 'Female', 'Yelahanka Satellite Town', 'Bangalore', '560063', 'Bangalore North', DEFAULT, 'nandini@email.com', '900000008'),
('Ajay L', '1985-04-03', 'Male', 'Basavanagudi Circle', 'Bangalore', '560004', 'Bangalore South', DEFAULT, 'ajay@email.com', '900000009'),
('Bhavana A', '1979-02-28', 'Female', 'Malleshwaram', 'Bangalore', '560003', 'Bangalore North', DEFAULT, 'bhavana@email.com', '900000010'),
('Chirag P', '2001-07-07', 'Male', 'HSR Layout', 'Bangalore', '560102', 'Bangalore Central', DEFAULT, 'chirag@email.com', '900000011'),
('Deepa J', '1965-09-09', 'Female', 'Whitefield', 'Bangalore', '560066', 'Bangalore Central', DEFAULT, 'deepa@email.com', '900000012'),
('Eesha M', '1998-01-01', 'Female', 'JP Nagar', 'Bangalore', '560078', 'Bangalore South', DEFAULT, 'eesha@email.com', '900000013'),
('Faiz S', '1976-05-25', 'Male', 'Shivaji Nagar', 'Bangalore', '560051', 'Bangalore North', DEFAULT, 'faiz@email.com', '900000014'),
('Geetha K', '1983-11-17', 'Female', 'Banaswadi', 'Bangalore', '560043', 'Bangalore Central', DEFAULT, 'geetha@email.com', '900000015'),
('Harsh R', '1992-09-30', 'Male', 'KR Puram', 'Bangalore', '560036', 'Bangalore South', DEFAULT, 'harsh@email.com', '900000016'),
('Isha Z', '2000-08-12', 'Female', 'Sarjapur Road', 'Bangalore', '562125', 'Bangalore Central', DEFAULT, 'isha@email.com', '900000017'),
('Javed P', '1971-03-03', 'Male', 'Varthur', 'Bangalore', '560087', 'Bangalore Central', DEFAULT, 'javed@email.com', '900000018'),
('Kiran T', '1980-04-14', 'Male', 'Hebbal', 'Bangalore', '560024', 'Bangalore North', DEFAULT, 'kiran@email.com', '900000019'),
('Leela B', '1999-12-31', 'Female', 'MG Road', 'Bangalore', '560001', 'Bangalore Central', DEFAULT, 'leela@email.com', '900000020'),
('Manish D', '1987-10-10', 'Male', 'Devanahalli', 'Bangalore', '562110', 'Bangalore South', DEFAULT, 'manish@email.com', '900000021'),
('Nisha V', '2002-02-02', 'Female', 'Hennur Road', 'Bangalore', '560043', 'Bangalore North', DEFAULT, 'nisha@email.com', '900000022'),
('Omkar A', '1995-03-23', 'Male', 'Kengeri', 'Bangalore', '560060', 'Bangalore South', DEFAULT, 'omkar@email.com', '900000023'),
('Parul C', '1978-07-07', 'Female', 'Benson Town', 'Bangalore', '560046', 'Bangalore North', DEFAULT, 'parul@email.com', '900000024'),
('Quadir G', '1989-08-08', 'Male', 'Vijayanagar', 'Bangalore', '560040', 'Bangalore South', DEFAULT, 'quadir@email.com', '900000025'),
('Riya H', '2000-10-10', 'Female', 'Rajajinagar', 'Bangalore', '560010', 'Bangalore North', DEFAULT, 'riya@email.com', '900000026'),
('Sanju I', '1993-05-05', 'Male', 'Yeshwanthpur', 'Bangalore', '560022', 'Bangalore Central', DEFAULT, 'sanju@email.com', '900000027'),
('Tarun Z', '1977-06-06', 'Male', 'Jalahalli East', 'Bangalore', '560013', 'Bangalore Central', DEFAULT, 'tarun@email.com', '900000028'),
('Uma Q', '1991-07-07', 'Female', 'Nagarbhavi', 'Bangalore', '560072', 'Bangalore South', DEFAULT, 'uma@email.com', '900000029'),
('Varun S', '1984-08-08', 'Male', 'Cox Town', 'Bangalore', '560005', 'Bangalore North', DEFAULT, 'varun@email.com', '900000030');

-- CandidateFor (election_id=1)
INSERT INTO CandidateFor (candidate_id, election_id) VALUES
(1, 1), (2, 1), (3, 1), (4, 1), (5, 1), (6, 1), (7, 1), (8, 1);

-- ElectionStaff
INSERT INTO ElectionStaff (staff_name, role, station_id, street, city, zip, address, contact) VALUES
('Vivek M', 'Presiding Officer', 1, 'Ring Road', 'Bangalore', '560085', 'PES University Campus', '9999911111'),
('Kiran T', 'Polling Officer', 2, 'Main Street', 'Bangalore', '560032', 'Near Bus Stop', '9999922222'),
('Samarth J', 'Support Staff', 3, 'Block Junction', 'Bangalore', '560034', 'Community Center', '9999933333'),
('Riya P', 'Presiding Officer', 4, 'Sector 4', 'Bangalore', '560102', 'Near Water Tank', '9999944444'),
('Harsha S', 'Polling Officer', 5, 'Main Road', 'Bangalore', '560066', 'Near Mall', '9999955555'),
('Ganesh M', 'Support Staff', 6, 'Circle Area', 'Bangalore', '560100', 'Phase 1 Circle', '9999966666');

-- Votes (General Election 2024, election_id=1)
INSERT INTO Votes (voter_id, candidate_id, election_id, station_id) VALUES 
(1, 1, 1, 1), (3, 1, 1, 1), (7, 1, 1, 1), 
(9, 2, 1, 1), (13, 2, 1, 1), (16, 2, 1, 1), 
(21, 8, 1, 4), (23, 8, 1, 4), (25, 8, 1, 4), (29, 8, 1, 4);

-- State Assembly 2025 (election_id=2)
INSERT INTO CandidateFor (candidate_id, election_id) VALUES 
(4, 2), (5, 2), (6, 2), (7, 2), (8, 2);
INSERT INTO Votes (voter_id, candidate_id, election_id, station_id) VALUES
(1, 4, 2, 1), (2, 5, 2, 2), (3, 6, 2, 3), (4, 7, 2, 4), (5, 8, 2, 5);

SELECT username, role, reference_id FROM Users ORDER BY role, reference_id;

-- Check how many voters, staff, and candidates exist in the main tables
SELECT 'Voters' as TableName, COUNT(*) as Count FROM Voters
UNION ALL
SELECT 'ElectionStaff', COUNT(*) FROM ElectionStaff
UNION ALL
SELECT 'Candidates', COUNT(*) FROM Candidates;

INSERT IGNORE INTO Users (username, password, role, reference_id) VALUES
('voter1', 'password123', 'voter', 1),
('voter2', 'password123', 'voter', 2),
('voter3', 'password123', 'voter', 3),
('voter4', 'password123', 'voter', 4),
('voter5', 'password123', 'voter', 5),
('voter6', 'password123', 'voter', 6),
('voter7', 'password123', 'voter', 7),
('voter8', 'password123', 'voter', 8),
('voter9', 'password123', 'voter', 9),
('voter10', 'password123', 'voter', 10),
('voter11', 'password123', 'voter', 11),
('voter12', 'password123', 'voter', 12),
('voter13', 'password123', 'voter', 13),
('voter14', 'password123', 'voter', 14),
('voter15', 'password123', 'voter', 15),
('voter16', 'password123', 'voter', 16),
('voter17', 'password123', 'voter', 17),
('voter18', 'password123', 'voter', 18),
('voter19', 'password123', 'voter', 19),
('voter20', 'password123', 'voter', 20),
('voter21', 'password123', 'voter', 21),
('voter22', 'password123', 'voter', 22),
('voter23', 'password123', 'voter', 23),
('voter24', 'password123', 'voter', 24),
('voter25', 'password123', 'voter', 25),
('voter26', 'password123', 'voter', 26),
('voter27', 'password123', 'voter', 27),
('voter28', 'password123', 'voter', 28),
('voter29', 'password123', 'voter', 29),
('voter30', 'password123', 'voter', 30);

-- Add all staff users (assuming staff IDs 1-6)
INSERT IGNORE INTO Users (username, password, role, reference_id) VALUES
('staff1', 'password123', 'staff', 1),
('staff2', 'password123', 'staff', 2),
('staff3', 'password123', 'staff', 3),
('staff4', 'password123', 'staff', 4),
('staff5', 'password123', 'staff', 5),
('staff6', 'password123', 'staff', 6);

-- Add all candidate users (assuming candidate IDs 1-8)
INSERT IGNORE INTO Users (username, password, role, reference_id) VALUES
('candidate1', 'password123', 'candidate', 1),
('candidate2', 'password123', 'candidate', 2),
('candidate3', 'password123', 'candidate', 3),
('candidate4', 'password123', 'candidate', 4),
('candidate5', 'password123', 'candidate', 5),
('candidate6', 'password123', 'candidate', 6),
('candidate7', 'password123', 'candidate', 7),
('candidate8', 'password123', 'candidate', 8);

-- ------------------------------------------------------------
-- TRIGGERS
-- ------------------------------------------------------------
DELIMITER //

CREATE TRIGGER check_voter_age_before_insert
BEFORE INSERT ON Voters
FOR EACH ROW
BEGIN
    DECLARE voter_age INT;
    SET voter_age = TIMESTAMPDIFF(YEAR, NEW.date_of_birth, CURDATE());
    IF voter_age < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Voter must be at least 18 years old to register.';
    END IF;
END;
//

CREATE TRIGGER check_candidate_age_before_insert
BEFORE INSERT ON Candidates
FOR EACH ROW
BEGIN
    DECLARE candidate_age INT;
    SET candidate_age = TIMESTAMPDIFF(YEAR, NEW.date_of_birth, CURDATE());
    IF candidate_age < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Candidate must be at least 18 years old to register.';
    END IF;
END;
//

CREATE TRIGGER enforce_single_vote
BEFORE INSERT ON Votes
FOR EACH ROW
BEGIN
  IF EXISTS (SELECT 1 FROM Votes WHERE voter_id = NEW.voter_id AND election_id = NEW.election_id) THEN
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Voter has already cast a vote in this election.';
  END IF;
END;
//

CREATE TRIGGER enforce_voter_age
BEFORE INSERT ON Votes
FOR EACH ROW
BEGIN
    DECLARE voter_age INT;
    DECLARE birth_date DATE;

    SELECT date_of_birth INTO birth_date 
    FROM Voters 
    WHERE voter_id = NEW.voter_id;

    IF birth_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Voter not found.';
    END IF;

    SET voter_age = TIMESTAMPDIFF(YEAR, birth_date, CURDATE());

    IF voter_age < 18 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Voter must be at least 18 years old to cast a vote.';
    END IF;
END;
//

CREATE TRIGGER log_new_candidate
AFTER INSERT ON Candidates
FOR EACH ROW
BEGIN
    INSERT INTO ElectionLogs (log_message)
    VALUES (CONCAT('NEW CANDIDATE REGISTERED: ', NEW.candidate_name, ' (ID: ', NEW.candidate_id, ')'));
END;
//
DELIMITER ;

-- ------------------------------------------------------------
-- STORED PROCEDURES & FUNCTIONS
-- ------------------------------------------------------------
DELIMITER //

CREATE PROCEDURE count_candidate_votes(IN cand_id INT)
BEGIN
  SELECT 
    c.candidate_name, 
    p.party_name, 
    COUNT(v.vote_id) AS total_votes 
  FROM Votes v
  JOIN Candidates c ON v.candidate_id = c.candidate_id
  JOIN Parties p ON c.party_id = p.party_id
  WHERE v.candidate_id = cand_id
  GROUP BY c.candidate_name, p.party_name;
END;
//

CREATE PROCEDURE complete_old_elections()
BEGIN
    UPDATE Elections
    SET status = 'Completed'
    WHERE end_date < CURRENT_DATE() AND status != 'Completed';
    SELECT ROW_COUNT() AS records_updated;
END;
//

CREATE FUNCTION get_party_name(cand INT)
RETURNS VARCHAR(100)
DETERMINISTIC
BEGIN
  DECLARE p_name VARCHAR(100);
  SELECT p.party_name INTO p_name
  FROM Parties p JOIN Candidates c ON p.party_id = c.party_id
  WHERE c.candidate_id = cand;
  RETURN p_name;
END;
//

CREATE FUNCTION total_voters_in_constituency(cname VARCHAR(100))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total INT;
    SELECT COUNT(voter_id) INTO total
    FROM Voters
    WHERE constituency = cname;
    RETURN total;
END;
//
DELIMITER ;
CREATE VIEW UserDetails AS
SELECT 
    u.user_id,
    u.username,
    u.role,
    u.reference_id,
    CASE 
        WHEN u.role = 'voter' THEN v.voter_name
        WHEN u.role = 'staff' THEN s.staff_name
        WHEN u.role = 'candidate' THEN c.candidate_name
    END AS full_name
FROM Users u
LEFT JOIN Voters v ON u.role = 'voter' AND u.reference_id = v.voter_id
LEFT JOIN ElectionStaff s ON u.role = 'staff' AND u.reference_id = s.staff_id
LEFT JOIN Candidates c ON u.role = 'candidate' AND u.reference_id = c.candidate_id;
-- ------------------------------------------------------------
-- TEST EXECUTION
-- ------------------------------------------------------------
CALL count_candidate_votes(1);
CALL complete_old_elections();
SELECT * FROM ElectionLogs;
SELECT get_party_name(1) AS CandidateParty;
SELECT total_voters_in_constituency('Bangalore South') AS TotalVotersSouth;