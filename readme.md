# Clinic Booking System – Database Schema

This project provides a robust, production-ready MySQL database schema for a **Clinic Booking System**. It supports patient and doctor management, appointment scheduling, medical records, prescriptions, and more, with strong data integrity and real-world constraints.

## Features

- **User Management:** Centralized login for patients, doctors, and admins.
- **Specialties:** Manage medical specialties for doctors.
- **Appointments:** Book, track, and manage appointments with status control.
- **Medical Records:** Store diagnoses, treatment plans, and visit notes.
- **Medications & Prescriptions:** Reference medications and link them to medical records.
- **Views:** Predefined views for upcoming appointments and patient summaries.
- **Triggers:** Prevent double-booking for doctors and enforce business rules.
- **Sample Data:** Includes demo users, doctors, patients, appointments, and medications.

---

## Database Structure

- **specialties:** Medical specialties (e.g., Cardiology, Dermatology)
- **users:** Login credentials and roles (patient, doctor, admin)
- **patients:** Patient profiles (linked 1:1 with users)
- **doctors:** Doctor profiles (linked 1:1 with users and specialties)
- **appointment_statuses:** Lookup for appointment status
- **appointments:** Bookings between patients and doctors
- **medical_records:** One record per appointment
- **medications:** Medication reference list
- **prescription_medications:** Junction table for prescriptions

---

## Setup Instructions

### 1. Requirements

- **MySQL 8.0+** (or compatible MariaDB)
- MySQL client (Workbench, CLI, phpMyAdmin, etc.)

### 2. Installation

1. **Clone or Download** this repository and locate `clinic_booking_system.sql`.

2. **Open your MySQL client** and run the script:

   ```sh
   mysql -u your_username -p < clinic_booking_system.sql
   ```

   Or, copy and paste the contents into your SQL editor and execute.

3. **Database Created:**  
   The script will:
   - Drop any existing `clinic_db` database
   - Create a fresh `clinic_db`
   - Build all tables, constraints, indexes, triggers, and views
   - Insert sample data for immediate testing

### 3. Testing

- **Check sample data:**
  ```sql
  USE clinic_db;
  SELECT * FROM users;
  SELECT * FROM appointments;
  SELECT * FROM upcoming_appointments;
  ```

- **Try booking an appointment at the same time for the same doctor:**  
  The triggers will prevent double-booking and return an error.

- **Explore views:**  
  - `upcoming_appointments` – See all future appointments.
  - `patient_medical_summary` – Get a summary of patient visits and prescriptions.

---

## Customization

- **Add more specialties, users, doctors, or medications** as needed.
- **Integrate with your backend/frontend** by connecting to the `clinic_db` database.
- **Modify triggers or constraints** to fit your business rules.

---

## Notes

- **Passwords:** The sample user passwords are dummy hashes. In production, use secure hashing (e.g., bcrypt).
- **Data Integrity:** Foreign keys, unique constraints, and triggers enforce business logic and prevent invalid data.
- **Performance:** Indexes are added on all major search and join fields.

---

## Example Query

Get all upcoming appointments for a doctor:

```sql
SELECT * FROM upcoming_appointments WHERE doctor_name = 'John Doe';
```

---

## License

This project is provided for educational and demonstration purposes. Adapt and use as needed for your own clinic management solutions.

---

## Author

- Designed by Mercy Kinyua
- Date: 2025-09-14

---

