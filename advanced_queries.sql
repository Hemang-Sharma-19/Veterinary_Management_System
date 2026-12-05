```sql
USE veterinary_management;

-- ==================================================
-- PART 1: CREATE VIEWS
-- ==================================================

-- 1. View: Pet and Owner Details
CREATE OR REPLACE VIEW Pet_Owner_View AS
SELECT
    p.Pet_id,
    p.Name AS Pet_Name,
    p.Species,
    p.Breed,
    o.Owner_id,
    o.Name AS Owner_Name,
    o.Phone,
    o.Email,
    o.Address
FROM PET p
JOIN OWNER o ON p.Owner_id = o.Owner_id;


-- 2. View: Complete Appointment Details
CREATE OR REPLACE VIEW Appointment_Details AS
SELECT
    a.Appointment_id,
    a.Appointment_date,
    p.Name AS Pet_Name,
    p.Species,
    o.Name AS Owner_Name,
    o.Phone AS Owner_Phone,
    v.Name AS Veterinarian_Name,
    v.Specialization,
    a.Reason,
    a.Status
FROM APPOINTMENT a
JOIN PET p ON a.Pet_id = p.Pet_id
JOIN OWNER o ON p.Owner_id = o.Owner_id
JOIN VETERINARIAN v ON a.Vet_id = v.Vet_id;


-- 3. View: Pet Appointment Summary
CREATE OR REPLACE VIEW Pet_Appointment_Summary AS
SELECT
    p.Pet_id,
    p.Name AS Pet_Name,
    p.Species,
    COUNT(a.Appointment_id) AS Total_Appointments
FROM PET p
LEFT JOIN APPOINTMENT a ON p.Pet_id = a.Pet_id
GROUP BY p.Pet_id, p.Name, p.Species;


-- ==================================================
-- PART 2: TEST AND MANAGE VIEWS
-- ==================================================

-- Display pet and owner details
SELECT * FROM Pet_Owner_View;

-- Display complete appointment details
SELECT * FROM Appointment_Details;

-- Display appointment count for each pet
SELECT * FROM Pet_Appointment_Summary;

-- Display only scheduled appointments
SELECT *
FROM Appointment_Details
WHERE Status = 'Scheduled';

-- Show all views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

-- Display the definition of a view
SHOW CREATE VIEW Pet_Owner_View;


-- ==================================================
-- PART 3: AGGREGATE FUNCTIONS
-- ==================================================

-- 1. COUNT: Total owners
SELECT COUNT(*) AS Total_Owners
FROM OWNER;

-- 2. COUNT: Total pets
SELECT COUNT(*) AS Total_Pets
FROM PET;

-- 3. COUNT: Total veterinarians
SELECT COUNT(*) AS Total_Veterinarians
FROM VETERINARIAN;

-- 4. COUNT: Total appointments
SELECT COUNT(*) AS Total_Appointments
FROM APPOINTMENT;

-- 5. GROUP BY: Count pets by species
SELECT
    Species,
    COUNT(*) AS Total_Pets
FROM PET
GROUP BY Species;

-- 6. GROUP BY: Count appointments by status
SELECT
    Status,
    COUNT(*) AS Total_Appointments
FROM APPOINTMENT
GROUP BY Status;

-- 7. MIN and MAX: Appointment date range
SELECT
    MIN(Appointment_date) AS First_Appointment,
    MAX(Appointment_date) AS Last_Appointment
FROM APPOINTMENT;

-- 8. HAVING: Owners with more than one pet
SELECT
    o.Owner_id,
    o.Name AS Owner_Name,
    COUNT(p.Pet_id) AS Total_Pets
FROM OWNER o
JOIN PET p ON o.Owner_id = p.Owner_id
GROUP BY o.Owner_id, o.Name
HAVING COUNT(p.Pet_id) > 1;

-- 9. HAVING: Veterinarians with appointments
SELECT
    v.Vet_id,
    v.Name AS Veterinarian_Name,
    COUNT(a.Appointment_id) AS Total_Appointments
FROM VETERINARIAN v
JOIN APPOINTMENT a ON v.Vet_id = a.Vet_id
GROUP BY v.Vet_id, v.Name
HAVING COUNT(a.Appointment_id) > 0;

-- 10. AVG: Average appointments per pet
SELECT AVG(Appointment_Count) AS Avg_Appointments_Per_Pet
FROM (
    SELECT
        p.Pet_id,
        COUNT(a.Appointment_id) AS Appointment_Count
    FROM PET p
    LEFT JOIN APPOINTMENT a ON p.Pet_id = a.Pet_id
    GROUP BY p.Pet_id
) AS Pet_Counts;
```