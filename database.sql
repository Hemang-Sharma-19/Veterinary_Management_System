CREATE DATABASE IF NOT EXISTS veterinary_management;
USE veterinary_management;

CREATE TABLE IF NOT EXISTS OWNER (
    Owner_id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    Address VARCHAR(150)
);

CREATE TABLE IF NOT EXISTS PET (
    Pet_id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Species VARCHAR(30) NOT NULL,
    Breed VARCHAR(30),
    Owner_id INT NOT NULL,
    CONSTRAINT fk_pet_owner FOREIGN KEY (Owner_id)
        REFERENCES OWNER(Owner_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE IF NOT EXISTS VETERINARIAN (
    Vet_id INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Specialization VARCHAR(50) NOT NULL,
    Phone VARCHAR(15)
);

CREATE TABLE IF NOT EXISTS APPOINTMENT (
    Appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    Appointment_date DATE NOT NULL,
    Reason VARCHAR(100) NOT NULL,
    Pet_id INT NOT NULL,
    Vet_id INT NOT NULL,
    Status ENUM('Scheduled','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT fk_appointment_pet FOREIGN KEY (Pet_id)
        REFERENCES PET(Pet_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_appointment_vet FOREIGN KEY (Vet_id)
        REFERENCES VETERINARIAN(Vet_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Demo data (safe to run once in a fresh database).
INSERT INTO OWNER (Name, Phone, Email, Address)
SELECT 'Aarav Sharma', '9876543210', 'aarav.demo@example.com', 'Jaipur'
WHERE NOT EXISTS (SELECT 1 FROM OWNER WHERE Email='aarav.demo@example.com');

INSERT INTO OWNER (Name, Phone, Email, Address)
SELECT 'Priya Verma', '9876501234', 'priya.demo@example.com', 'Kota'
WHERE NOT EXISTS (SELECT 1 FROM OWNER WHERE Email='priya.demo@example.com');

INSERT INTO VETERINARIAN (Name, Specialization, Phone)
SELECT 'Dr. Meera Singh', 'General Veterinary', '9811111111'
WHERE NOT EXISTS (SELECT 1 FROM VETERINARIAN WHERE Name='Dr. Meera Singh' AND Specialization='General Veterinary');

INSERT INTO VETERINARIAN (Name, Specialization, Phone)
SELECT 'Dr. Rahul Jain', 'Dermatology', '9822222222'
WHERE NOT EXISTS (SELECT 1 FROM VETERINARIAN WHERE Name='Dr. Rahul Jain' AND Specialization='Dermatology');

INSERT INTO PET (Name, Species, Breed, Owner_id)
SELECT 'Bruno', 'Dog', 'Labrador', o.Owner_id FROM OWNER o
WHERE o.Email='aarav.demo@example.com'
AND NOT EXISTS (SELECT 1 FROM PET WHERE Name='Bruno' AND Owner_id=o.Owner_id);

INSERT INTO PET (Name, Species, Breed, Owner_id)
SELECT 'Milo', 'Cat', 'Persian', o.Owner_id FROM OWNER o
WHERE o.Email='priya.demo@example.com'
AND NOT EXISTS (SELECT 1 FROM PET WHERE Name='Milo' AND Owner_id=o.Owner_id);

INSERT INTO APPOINTMENT (Appointment_date, Reason, Pet_id, Vet_id, Status)
SELECT '2026-10-27', 'Routine health check', p.Pet_id, v.Vet_id, 'Scheduled'
FROM PET p JOIN OWNER o ON o.Owner_id=p.Owner_id
JOIN VETERINARIAN v ON v.Name='Dr. Meera Singh'
WHERE p.Name='Bruno' AND o.Email='aarav.demo@example.com'
AND NOT EXISTS (SELECT 1 FROM APPOINTMENT a WHERE a.Pet_id=p.Pet_id AND a.Reason='Routine health check' AND a.Appointment_date='2026-10-27');

-- Useful evaluation queries
SELECT * FROM OWNER;
SELECT p.Pet_id, p.Name AS Pet, p.Species, p.Breed, o.Name AS Owner, o.Phone
FROM PET p JOIN OWNER o ON p.Owner_id=o.Owner_id;
SELECT a.Appointment_id, a.Appointment_date, p.Name AS Pet, o.Name AS Owner,
       v.Name AS Veterinarian, a.Reason, a.Status
FROM APPOINTMENT a
JOIN PET p ON a.Pet_id=p.Pet_id
JOIN OWNER o ON p.Owner_id=o.Owner_id
JOIN VETERINARIAN v ON a.Vet_id=v.Vet_id;
