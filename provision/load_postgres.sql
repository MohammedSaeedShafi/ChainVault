--this will make that table belong to clinic_user
SET ROLE clinic_user;
--deletes the old table and it creates new table so that we can run the file without any errors
DROP TABLE IF EXISTS doctors;
CREATE TABLE doctors (
    doctor_id TEXT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT
);
\copy doctors FROM 'doctors.csv' WITH (FORMAT csv,HEADER)
DROP TABLE IF EXISTS patients;
CREATE TABLE patients (
    patient_id TEXT PRIMARY KEY,
    first_name TEXT,
    last_name TEXT,
    birthdate DATE
);
\copy patients FROM 'patients.csv' WITH (FORMAT csv,HEADER)
DROP TABLE IF EXISTS appointments;
CREATE TABLE appointments (
    appointment_id TEXT PRIMARY KEY,
    patient_id TEXT,
    doctor_id TEXT,
    date DATE,
    purpose TEXT
);
\copy appointments FROM 'appointments.csv' WITH (FORMAT csv,HEADER)