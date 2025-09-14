-- ===================================================
-- Clinic Booking System - Complete Database Schema
-- MySQL Script
-- Designed for: Relational Modeling, Constraints, Real-World Use
-- Author: Student / Developer
-- Date: 2025-04-05
-- Tested on: MySQL 8.0+
-- ===================================================


-- 🔹 Step 1: Create the Database
DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_db;


-- 🔹 Step 2: Create Tables with Proper Constraints and Relationships

-- ✅ Table: specialties
-- Stores medical specialties (e.g., Cardiology, Dermatology)
-- One doctor can have one specialty; multiple doctors per specialty → One-to-Many
CREATE TABLE specialties (
    specialty_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ✅ Table: users
-- Central login system for patients and staff
-- Prevents duplicate emails
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('patient', 'doctor', 'admin') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_email (email),
    INDEX idx_role (role)
);


-- ✅ Table: patients
-- One-to-One with users (each patient has one user account)
-- Additional personal/medical info stored here
CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other', 'Prefer not to say') NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign Key to users (One-to-One relationship)
    CONSTRAINT fk_patient_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    
    -- Ensure one user maps to only one patient
    CONSTRAINT uk_patient_user UNIQUE (user_id),
    
    -- Indexes for faster queries
    INDEX idx_patient_name (last_name, first_name),
    INDEX idx_dob (date_of_birth)
);


-- ✅ Table: doctors
-- One-to-One with users
-- One-to-Many with appointments and medical_records
CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    specialty_id INT NOT NULL,
    phone VARCHAR(20),
    license_number VARCHAR(50) NOT NULL UNIQUE,
    bio TEXT,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign Keys
    CONSTRAINT fk_doctor_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_doctor_specialty FOREIGN KEY (specialty_id) REFERENCES specialties(specialty_id) ON DELETE RESTRICT,

    -- One user → one doctor
    CONSTRAINT uk_doctor_user UNIQUE (user_id),

    -- Indexes
    INDEX idx_specialty (specialty_id),
    INDEX idx_name (last_name, first_name)
);


-- ✅ Table: appointment_statuses
-- Lookup table for status options (normalized)
-- Avoids hardcoded strings like 'Scheduled', 'Cancelled'
CREATE TABLE appointment_statuses (
    status_id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE -- e.g., Scheduled, Completed, Cancelled, No-show
);

-- Insert default statuses
INSERT INTO appointment_statuses (status_name) VALUES 
('Scheduled'),
('Completed'),
('Cancelled'),
('No-show'),
('Rescheduled');


-- ✅ Table: appointments
-- Many-to-One with patients and doctors
-- Tracks bookings
CREATE TABLE appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    reason_for_visit TEXT,
    status_id INT NOT NULL DEFAULT 1, -- Default: Scheduled
    duration_minutes INT NOT NULL DEFAULT 30,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- Foreign Keys
    CONSTRAINT fk_appointment_patient FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
    CONSTRAINT fk_appointment_doctor FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE,
    CONSTRAINT fk_appointment_status FOREIGN KEY (status_id) REFERENCES appointment_statuses(status_id),

    -- Prevent overlapping appointments for the same doctor (basic constraint; full logic handled in app layer)
    -- But we can at least index to help application enforce it
    INDEX idx_doctor_datetime (doctor_id, appointment_date),
    INDEX idx_patient_datetime (patient_id, appointment_date),
    INDEX idx_status (status_id),
    
    -- Business rule: A patient cannot book two appointments at the same time
    -- This is partially enforced by app logic, but index helps
    UNIQUE KEY uk_patient_time (patient_id, appointment_date)
);


-- ✅ Table: medical_records
-- One-to-One with appointment (each visit generates one record)
-- Optional: Could link to patient instead, but this ties it to a specific visit
CREATE TABLE medical_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL,
    diagnosis TEXT NOT NULL,
    treatment_plan TEXT,
    prescribed_medications TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    -- One appointment → one medical record
    CONSTRAINT fk_record_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE,

    -- Enforce one record per appointment
    CONSTRAINT uk_record_appointment UNIQUE (appointment_id)
);


-- ✅ Table: medications
-- List of common medications (for reference/prescriptions)
CREATE TABLE medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    dosage_form VARCHAR(100), -- e.g., Tablet, Syrup
    manufacturer VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ✅ Junction Table: prescription_medications (Many-to-Many)
-- Links medical_records to multiple medications with dosage info
-- Since medical_records may prescribe several meds
CREATE TABLE prescription_medications (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT NOT NULL,
    medication_id INT NOT NULL,
    dosage VARCHAR(100) NOT NULL, -- e.g., "500mg twice daily"
    duration_days INT NOT NULL,   -- e.g., 7 days
    instructions TEXT,

    -- Foreign Keys
    CONSTRAINT fk_prescription_record FOREIGN KEY (record_id) REFERENCES medical_records(record_id) ON DELETE CASCADE,
    CONSTRAINT fk_prescription_medication FOREIGN KEY (medication_id) REFERENCES medications(medication_id) ON DELETE CASCADE,

    -- Prevent duplicate entries for same med in same prescription
    UNIQUE KEY uk_record_med (record_id, medication_id),

    -- Index for fast lookup
    INDEX idx_medication (medication_id)
);


-- 🔹 Step 3: Insert Sample Data for Testing

-- Add sample specialties
INSERT INTO specialties (name, description) VALUES
('General Medicine', 'Primary care and general health checkups'),
('Cardiology', 'Heart and cardiovascular system'),
('Dermatology', 'Skin, hair, and nail conditions'),
('Pediatrics', 'Medical care for infants, children, and adolescents');

-- Add users (password hashes are dummy; in real app, use bcrypt etc.)
INSERT INTO users (email, password_hash, role) VALUES
('alice.smith@patient.com', '$2y$10$dummyhash1234567890', 'patient'),
('james.wilson@patient.com', '$2y$10$dummyhash1234567891', 'patient'),
('dr.john.doe@clinic.com', '$2y$10$dummyhash1234567892', 'doctor'),
('dr.sarah.lee@clinic.com', '$2y$10$dummyhash1234567893', 'doctor'),
('admin@clinic.com', '$2y$10$dummyhash1234567894', 'admin');

-- Add patients
INSERT INTO patients (user_id, first_name, last_name, date_of_birth, gender, phone, address) VALUES
(1, 'Alice', 'Smith', '1990-05-15', 'Female', '+1234567890', '123 Main St, City, Country'),
(2, 'James', 'Wilson', '1985-11-22', 'Male', '+1234567891', '456 Oak Ave, City, Country');

-- Add doctors
INSERT INTO doctors (user_id, first_name, last_name, specialty_id, phone, license_number, bio) VALUES
(3, 'John', 'Doe', 1, '+1234567892', 'LIC1001', 'Experienced GP with 10 years in family medicine.'),
(4, 'Sarah', 'Lee', 3, '+1234567893', 'LIC1002', 'Board-certified dermatologist.');

-- Add medications
INSERT INTO medications (name, dosage_form, manufacturer) VALUES
('Paracetamol', 'Tablet', 'PharmaCorp'),
('Amoxicillin', 'Capsule', 'MediHealth'),
('Hydrocortisone Cream', 'Cream', 'SkinCare Ltd'),
('Ibuprofen', 'Tablet', 'PainFree Inc');

-- Book appointments
INSERT INTO appointments (patient_id, doctor_id, appointment_date, reason_for_visit, status_id) VALUES
(1, 1, '2025-04-10 10:00:00', 'General checkup and fatigue', 1),
(2, 2, '2025-04-11 14:30:00', 'Skin rash on arm', 1),
(1, 1, '2025-04-15 09:00:00', 'Follow-up on blood pressure', 1);

-- Add medical records
INSERT INTO medical_records (appointment_id, diagnosis, treatment_plan, prescribed_medications, notes) VALUES
(1, 'Mild anemia and vitamin deficiency', 'Supplements and diet change', 'Ferrous sulfate, Vitamin B12', 'Patient advised to return in 4 weeks.'),
(2, 'Allergic contact dermatitis', 'Topical steroid and avoid allergen', 'Hydrocortisone Cream', 'Patch testing recommended next visit.');

-- Add prescriptions
INSERT INTO prescription_medications (record_id, medication_id, dosage, duration_days, instructions) VALUES
(1, 1, '500mg every 6 hours', 7, 'Take after meals'),
(1, 4, '200mg twice daily', 5, 'With food'),
(2, 3, 'Apply twice daily', 14, 'Avoid sun exposure');


-- 🔹 Step 4: Add Useful Views (Optional but Professional)

-- View: Upcoming Appointments
CREATE OR REPLACE VIEW upcoming_appointments AS
SELECT 
    a.appointment_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
    s.name AS specialty,
    a.appointment_date,
    ast.status_name AS status,
    a.reason_for_visit
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
JOIN specialties s ON d.specialty_id = s.specialty_id
JOIN appointment_statuses ast ON a.status_id = ast.status_id
WHERE a.appointment_date > NOW()
  AND a.status_id IN (1, 5) -- Scheduled or Rescheduled
ORDER BY a.appointment_date;


-- View: Patient Medical Summary
CREATE OR REPLACE VIEW patient_medical_summary AS
SELECT
    p.patient_id,
    CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
    d.first_name AS doctor_first,
    d.last_name AS doctor_last,
    mr.diagnosis,
    mr.treatment_plan,
    a.appointment_date,
    m.name AS medication
FROM medical_records mr
JOIN appointments a ON mr.appointment_id = a.appointment_id
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
LEFT JOIN prescription_medications pm ON mr.record_id = pm.record_id
LEFT JOIN medications m ON pm.medication_id = m.medication_id
ORDER BY a.appointment_date DESC;


-- 🔹 Step 5: Add Triggers (Advanced - Ensure Data Integrity)

-- Trigger: Prevent double booking for the same doctor at the same time
DELIMITER $$
CREATE TRIGGER before_appointment_insert
    BEFORE INSERT ON appointments
    FOR EACH ROW
BEGIN
    DECLARE conflict_count INT DEFAULT 0;
    SELECT COUNT(*) INTO conflict_count
    FROM appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status_id IN (1, 5); -- Only check active appointments

    IF conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Appointment time conflicts with an existing booking for this doctor.';
    END IF;
END$$

CREATE TRIGGER before_appointment_update
    BEFORE UPDATE ON appointments
    FOR EACH ROW
BEGIN
    DECLARE conflict_count INT DEFAULT 0;
    IF NEW.appointment_date != OLD.appointment_date OR NEW.doctor_id != OLD.doctor_id THEN
        SELECT COUNT(*) INTO conflict_count
        FROM appointments
        WHERE doctor_id = NEW.doctor_id
          AND appointment_date = NEW.appointment_date
          AND appointment_id != NEW.appointment_id
          AND status_id IN (1, 5);

        IF conflict_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Update rejected: Appointment time conflicts with another booking.';
        END IF;
    END IF;
END$$
DELIMITER ;


-- 🔹 Step 6: Add Indexes (Already added above, but reminder: crucial for performance)

-- All important foreign keys and search fields are indexed:
-- user_id, patient_id, doctor_id, status_id, appointment_date, etc.


-- ✅ DONE! Database is ready for use.
-- You can now:
--   - Query data
--   - Build frontend/backend
--   - Test constraints
--   - Generate reports

-- Example test query:
-- SELECT * FROM upcoming_appointments;
