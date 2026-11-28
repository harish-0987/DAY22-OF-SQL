-- ====================================================================
-- DAY 22 OF SQL: FOURTH & FIFTH NORMAL FORMS (4NF & 5NF)
-- Topic: Multi-Valued Dependencies & Join Dependencies in Action
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day22_db;
USE day22_db;

DROP TABLE IF EXISTS student_skills_sports_unf;
DROP TABLE IF EXISTS student_skills_4nf;
DROP TABLE IF EXISTS student_sports_4nf;
DROP TABLE IF EXISTS consultant_project_client_unf;
DROP TABLE IF EXISTS consultant_client_5nf;
DROP TABLE IF EXISTS client_project_5nf;
DROP TABLE IF EXISTS consultant_project_5nf;

-- ====================================================================
-- PART 1: FOURTH NORMAL FORM (4NF)
-- Topic: Eliminating Multi-Valued Dependencies (MVD)
-- ====================================================================

-- ❌ VIOLATION OF 4NF: Multi-Valued Dependency
-- Student has multiple independent skills AND multiple independent sports.
-- MVD 1: student_id ->> skill
-- MVD 2: student_id ->> sport
-- Notice: Storing this in 1 table forces a Cartesian product of combinations!
CREATE TABLE student_skills_sports_unf (
    student_id INT,
    skill VARCHAR(50),
    sport VARCHAR(50),
    PRIMARY KEY (student_id, skill, sport)
);

-- For 1 student with 2 skills and 2 sports, we must store 2 x 2 = 4 rows!
INSERT INTO student_skills_sports_unf VALUES
(101, 'Python', 'Cricket'),
(101, 'Python', 'Football'),
(101, 'SQL',    'Cricket'),
(101, 'SQL',    'Football');

SELECT * FROM student_skills_sports_unf;
-- Anomaly: If Harish learns 'Java', we must insert 2 new rows (one for each sport)!

-- ✅ 4NF DECOMPOSITION: Split into two independent binary tables
CREATE TABLE student_skills_4nf (
    student_id INT,
    skill VARCHAR(50),
    PRIMARY KEY (student_id, skill)
);

CREATE TABLE student_sports_4nf (
    student_id INT,
    sport VARCHAR(50),
    PRIMARY KEY (student_id, sport)
);

-- Clean, independent insertions with zero Cartesian duplication:
INSERT INTO student_skills_4nf VALUES
(101, 'Python'),
(101, 'SQL'),
(101, 'Java'); -- Adding a skill requires only ONE clean insert!

INSERT INTO student_sports_4nf VALUES
(101, 'Cricket'),
(101, 'Football');

SELECT * FROM student_skills_4nf;
SELECT * FROM student_sports_4nf;


-- ====================================================================
-- PART 2: FIFTH NORMAL FORM (5NF / PJNF)
-- Topic: Project-Join Normal Form & Cyclic Dependencies
-- ====================================================================

-- Context: Consultants, Projects, and Clients.
-- Rule: A consultant works on a project for a client ONLY if:
--   1. Consultant is authorized for the Client
--   2. Client uses the Project
--   3. Consultant has skills for the Project
CREATE TABLE consultant_project_client_unf (
    consultant_name VARCHAR(50),
    project_name VARCHAR(50),
    client_name VARCHAR(50),
    PRIMARY KEY (consultant_name, project_name, client_name)
);

INSERT INTO consultant_project_client_unf VALUES
('Harish', 'AI Chatbot',       'FinBank'),
('Harish', 'Cloud Migration',  'HealthCorp'),
('Rahul',  'AI Chatbot',       'FinBank');

-- ✅ 5NF DECOMPOSITION: Decompose into 3 binary tables (Join Dependency)
-- Table 1: Consultant - Client pairing
CREATE TABLE consultant_client_5nf (
    consultant_name VARCHAR(50),
    client_name VARCHAR(50),
    PRIMARY KEY (consultant_name, client_name)
);

-- Table 2: Client - Project pairing
CREATE TABLE client_project_5nf (
    client_name VARCHAR(50),
    project_name VARCHAR(50),
    PRIMARY KEY (client_name, project_name)
);

-- Table 3: Consultant - Project pairing
CREATE TABLE consultant_project_5nf (
    consultant_name VARCHAR(50),
    project_name VARCHAR(50),
    PRIMARY KEY (consultant_name, project_name)
);

INSERT INTO consultant_client_5nf VALUES
('Harish', 'FinBank'),
('Harish', 'HealthCorp'),
('Rahul',  'FinBank');

INSERT INTO client_project_5nf VALUES
('FinBank',    'AI Chatbot'),
('HealthCorp', 'Cloud Migration');

INSERT INTO consultant_project_5nf VALUES
('Harish', 'AI Chatbot'),
('Harish', 'Cloud Migration'),
('Rahul',  'AI Chatbot');

-- --------------------------------------------------------------------
-- REASSEMBLING 5NF TABLES VIA 3-WAY NATURAL JOIN
-- Proof of Lossless Join Decomposition (Zero spurious tuples produced!)
-- --------------------------------------------------------------------
SELECT 
    cc.consultant_name,
    cp.project_name,
    cc.client_name
FROM consultant_client_5nf cc
INNER JOIN client_project_5nf clp ON cc.client_name = clp.client_name
INNER JOIN consultant_project_5nf cp ON cc.consultant_name = cp.consultant_name 
                                    AND clp.project_name = cp.project_name
ORDER BY cc.consultant_name, cp.project_name;
