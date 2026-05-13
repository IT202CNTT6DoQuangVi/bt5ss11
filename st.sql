CREATE DATABASE hospital_transfer_db;

USE hospital_transfer_db;

CREATE TABLE Departments(
    Dept_ID INT PRIMARY KEY,
    Dept_Name VARCHAR(100)
);

CREATE TABLE Beds(
    Bed_ID INT PRIMARY KEY,
    Dept_ID INT,
    Is_Occupied BOOLEAN,
    FOREIGN KEY (Dept_ID) REFERENCES Departments(Dept_ID)
);

CREATE TABLE Patients(
    Patient_ID INT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Status VARCHAR(30),
    Bed_ID INT,
    FOREIGN KEY (Bed_ID) REFERENCES Beds(Bed_ID)
);

INSERT INTO Departments
VALUES
(1,'Cardiology'),
(2,'Neurology'),
(3,'ICU');

INSERT INTO Beds
VALUES
(101,1,TRUE),
(102,1,FALSE),
(201,2,TRUE),
(202,2,FALSE),
(301,3,TRUE);

INSERT INTO Patients
VALUES
(1,'Nguyen Van A','Active',101),
(2,'Tran Thi B','Completed',201),
(3,'Le Van C','Active',301);

DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_DeptID INT,
    OUT o_BedID INT
)
BEGIN

    SELECT Bed_ID
    INTO o_BedID
    FROM Beds
    WHERE Dept_ID = p_DeptID
    AND Is_Occupied = FALSE
    LIMIT 1;
    
END //
DELIMITER ;
DELIMITER //
CREATE PROCEDURE TransferPatientBed(
    IN p_PatientID INT,
    IN p_NewDeptID INT,
    OUT o_NewBedID INT,
    OUT o_Message VARCHAR(255)
)
BEGIN
DECLARE v_Bed INT;
DECLARE v_Status VARCHAR(30);
DECLARE v_Name VARCHAR(100);
DECLARE v_Check INT;
START TRANSACTION;
SELECT COUNT(*)
INTO v_Check
FROM Departments
WHERE Dept_ID = p_NewDeptID;
IF v_Check = 0 THEN
SET o_NewBedID = NULL;
SET o_Message = 'Department not found';
ROLLBACK;
ELSE
SELECT Dept_Name
INTO v_Name
FROM Departments
WHERE Dept_ID = p_NewDeptID;
SELECT Status,Bed_ID
INTO v_Status,v_Bed
FROM Patients
WHERE Patient_ID = p_PatientID;
IF v_Status = 'Completed' THEN
SET o_NewBedID = NULL;
SET o_Message = 'Patient already discharged';
ROLLBACK;
ELSE
CALL FindAvailableBed(p_NewDeptID,o_NewBedID);
IF o_NewBedID IS NULL THEN
SET o_Message = CONCAT('Tu choi: Khoa ',v_Name,' da het giuong');
ROLLBACK;
ELSE
UPDATE Beds
SET Is_Occupied = FALSE
WHERE Bed_ID = v_Bed;
UPDATE Patients
SET Bed_ID = o_NewBedID
WHERE Patient_ID = p_PatientID;
UPDATE Beds
SET Is_Occupied = TRUE
WHERE Bed_ID = o_NewBedID;
SET o_Message = 'Chuyen giuong thanh cong';
COMMIT;
END IF;
END IF;
END IF;
END //

DELIMITER ;

CALL TransferPatientBed(1,2,@bed,@msg);
SELECT @bed,@msg;

CALL TransferPatientBed(1,3,@bed,@msg);
SELECT @bed,@msg;

CALL TransferPatientBed(2,1,@bed,@msg);
SELECT @bed,@msg;

CALL TransferPatientBed(1,99,@bed,@msg);
SELECT @bed,@msg;