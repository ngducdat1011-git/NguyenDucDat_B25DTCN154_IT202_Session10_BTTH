CREATE DATABASE IF NOT EXISTS hospital; 
USE hospital; 

DROP TABLE IF EXISTS Vitals_Logs;
DROP TABLE IF EXISTS Patients;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

-- composite index / tt2 
CREATE INDEX idx_patient_recordtime ON Vitals_Logs (Patient_ID, Record_Time);

-- tt 3 
CREATE VIEW ER_Dashboard_View AS
SELECT
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,
    COALESCE(v.Heart_Rate), 
	'Pending'AS Heart_Rate,
    v.Blood_Pressure,
    v.Record_Time,
    CASE
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID

-- lấy bản ghi mới nhất
AND v.Record_Time = (
    SELECT MAX(v2.Record_Time)
    FROM Vitals_Logs v2
    WHERE v2.Patient_ID = p.Patient_ID
);

INSERT INTO Patients (Patient_ID,Full_Name) VALUES
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure) VALUES
('BN001', 85, '120/80'),
('BN002', 130, '150/95');

SELECT * FROM ER_Dashboard_View;

UPDATE Vitals_Logs
SET Heart_Rate = 136
WHERE Patient_ID = 'BN001';

INSERT INTO Patients (Patient_ID,Full_Name) 
VALUES 
	('BN999','Test Patient');

INSERT INTO Vitals_Logs (Patient_ID,Heart_Rate,Blood_Pressure)
VALUES ('BN999',100,'120/80');

SELECT * FROM ER_Dashboard_View;