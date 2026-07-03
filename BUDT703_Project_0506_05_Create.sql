USE BUDT703_Project_0506_05

DROP TABLE IF EXISTS Involve;
DROP TABLE IF EXISTS DailyIncident;
DROP TABLE IF EXISTS StationLine;
DROP TABLE IF EXISTS Offense;
DROP TABLE IF EXISTS Station;
DROP TABLE IF EXISTS EmployeeInjury;
DROP TABLE IF EXISTS CustomerInjury;
DROP TABLE IF EXISTS Time;

CREATE TABLE Time (
  timeID CHAR(7) NOT NULL,
  timeYear INTEGER,
  timeMonth VARCHAR(10),
  CONSTRAINT pk_Time_timeID PRIMARY KEY (timeID) );

CREATE TABLE CustomerInjury (
  customerInjuryID CHAR(7) NOT NULL,
  customerInjuryRail INTEGER,
  customerInjuryBus INTEGER,
  customerInjuryMetroAccess INTEGER,
  customerInjuryRailRate DECIMAL(6,2),
  customerInjuryBusRate DECIMAL(6,2),
  customerInjuryMetroAccessRate DECIMAL(6,2),
  customerInjuryTotalRate DECIMAL(6,2),
  timeID CHAR(7),
  CONSTRAINT pk_CustomerInjury_customerInjuryID PRIMARY KEY (customerInjuryID),
  CONSTRAINT fk_CustomerInjury_timeID FOREIGN KEY (timeID)
    REFERENCES Time (timeID)
    ON DELETE NO ACTION ON UPDATE CASCADE );

CREATE TABLE EmployeeInjury (
  employeeInjuryID CHAR(7) NOT NULL,
  employeeInjuryTotal INTEGER,
  employeeInjuryTotalRate DECIMAL(6,2), 
  timeID CHAR(7),
  CONSTRAINT pk_EmployeeInjury_employeeInjuryID PRIMARY KEY (employeeInjuryID),
  CONSTRAINT fk_EmployeeInjury_timeID FOREIGN KEY (timeID)
    REFERENCES Time (timeID)
    ON DELETE NO ACTION ON UPDATE CASCADE );

CREATE TABLE Station (
  stationID CHAR(4) NOT NULL,
  stationName VARCHAR(50),
  stationAddress VARCHAR(100),
  stationLatitude DECIMAL(9,6),
  stationLongitude DECIMAL(9,6),
  CONSTRAINT pk_Station_stationID PRIMARY KEY (stationID));

CREATE TABLE StationLine (
  stationID CHAR(4) NOT NULL,
  stationLine VARCHAR(10),
  CONSTRAINT pk_StationLine_stationID_stationLine PRIMARY KEY (stationID, stationLine),
  CONSTRAINT fk_StationLine_stationID FOREIGN KEY (stationID)
    REFERENCES Station (stationID)
    ON DELETE NO ACTION ON UPDATE CASCADE );

CREATE TABLE Offense (
  offenseID CHAR(6) NOT NULL,
  offenseDescription VARCHAR(150),
  CONSTRAINT pk_Offense_offenseID PRIMARY KEY (offenseID) );

CREATE TABLE DailyIncident (
  dailyIncidentID CHAR(8) NOT NULL,
  dailyIncidentDate DATE,
  dailyIncidentTime TIME,
  dailyIncidentDisposition VARCHAR(50),
  dailyIncidentLocation VARCHAR(100),
  dailyIncidentLatitude DECIMAL(9,6),
  dailyIncidentLongitude DECIMAL(9,6),
  dailyIncidentDistanceFromStation DECIMAL(15,2),
  stationID CHAR(4),
  timeID CHAR(7),
  CONSTRAINT pk_DailyIncident_dailyIncidentID PRIMARY KEY (dailyIncidentID),
  CONSTRAINT fk_DailyIncident_stationID FOREIGN KEY (stationID)
    REFERENCES Station (stationID)
    ON DELETE NO ACTION ON UPDATE CASCADE,
  CONSTRAINT fk_DailyIncident_timeID FOREIGN KEY (timeID)
    REFERENCES Time (timeID)
    ON DELETE NO ACTION ON UPDATE CASCADE );

CREATE TABLE Involve (
  dailyIncidentID CHAR(8) NOT NULL,
  offenseID CHAR(6) NOT NULL,
  CONSTRAINT pk_Involve_dailyIncidentID_offenseID PRIMARY KEY (dailyIncidentID, offenseID),
  CONSTRAINT fk_Involve_dailyIncidentID FOREIGN KEY (dailyIncidentID)
    REFERENCES DailyIncident (dailyIncidentID)
    ON DELETE NO ACTION ON UPDATE CASCADE,
  CONSTRAINT fk_Involve_offenseID FOREIGN KEY (offenseID)
    REFERENCES Offense (offenseID)
    ON DELETE NO ACTION ON UPDATE CASCADE );

