CREATE DATABASE IF NOT EXISTS ER_System;
USE ER_System;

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


CREATE INDEX idx_patient_time 
ON Vitals_Logs(Patient_ID, Record_Time);


INSERT INTO Patients VALUES
('BN001', 'Nguyen Van A', NOW()),
('BN002', 'Tran Thi B', NOW()),
('BN003', 'Le Van C', NOW());

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time) VALUES
('BN001', 80, '120/80', NOW()),
('BN001', 130, '140/90', NOW()), -- mới nhất
('BN002', 60, '110/70', NOW());


CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,

    -- Nếu chưa có dữ liệu thì hiện Pending
    IFNULL(v.Heart_Rate, 'Pending') AS Heart_Rate,

    v.Blood_Pressure,

    -- Mức độ khẩn cấp
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level

FROM Patients p

LEFT JOIN (
    -- Lấy bản ghi mới nhất mỗi bệnh nhân
    SELECT v1.*
    FROM Vitals_Logs v1
    JOIN (
        SELECT Patient_ID, MAX(Record_Time) AS latest_time
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) v2
    ON v1.Patient_ID = v2.Patient_ID 
    AND v1.Record_Time = v2.latest_time
) v
ON p.Patient_ID = v.Patient_ID;


SELECT * FROM ER_Dashboard_View;


UPDATE ER_Dashboard_View
SET Heart_Rate = 999
WHERE Patient_ID = 'BN001';