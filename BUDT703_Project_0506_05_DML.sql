USE BUDT703_Project_0506_05

-- Business Transaction 1
-- What is the share of total incidents across all station lines?

SELECT sl.stationLine AS 'Station Line',
  CAST(ROUND(COUNT(d.dailyIncidentID) * 100.0 /
	(SELECT COUNT(*) FROM DailyIncidentNearStation),1) AS FLOAT) 
		AS 'Percent of Total Incidents'
FROM DailyIncidentNearStation d
	JOIN station s ON s.stationID = d.stationID
    JOIN StationLine sl ON sl.stationID = s.stationID
GROUP BY sl.stationLine
ORDER BY [Percent of Total Incidents] DESC;


-- Business Transaction 2
-- What are the top stations by number of incidents and how do they differ during different time periods?

WITH station_incident_time_classification AS (
  SELECT s.stationName, d.dailyIncidentID,
  CASE
  WHEN DATEPART(hour, dailyIncidentTime) BETWEEN 6 AND 9 THEN 'Morning Peak Hours'
  WHEN DATEPART(hour, dailyIncidentTime) BETWEEN 15 AND 18 THEN 'Evening Peak Hours'
  ELSE 'Off-Peak Hours'
  END AS time_classification
  FROM DailyIncidentNearStation d
    JOIN station s ON d.stationID = s.stationID ),

station_total_incidents AS (
  SELECT stationName, COUNT(dailyIncidentID) AS total_incidents
  FROM station_incident_time_classification
  GROUP BY stationName )

SELECT sc.stationName AS 'Station', sc.time_classification AS 'Time of Day',
 CAST(ROUND(COUNT(sc.dailyIncidentID) * 100.0 / sti.total_incidents, 1) AS FLOAT) AS 
  'Percent of Total Incidents',
 CASE
  WHEN sc.time_classification = 'Off-Peak Hours' THEN CAST(COUNT(sc.dailyIncidentID) / 10.0 AS FLOAT)
  WHEN sc.time_classification = 'Morning Peak Hours' THEN CAST(COUNT(sc.dailyIncidentID) / 4.0 AS FLOAT)
  WHEN sc.time_classification = 'Evening Peak Hours' THEN CAST(COUNT(sc.dailyIncidentID) / 4.0 AS FLOAT)
 END AS 'Number of Crimes per Hour'
FROM station_incident_time_classification sc
  JOIN station_total_incidents sti ON sc.stationName = sti.stationName
GROUP BY sc.stationName, sc.time_classification, sti.total_incidents
ORDER BY sti.total_incidents DESC, [Number of Crimes per Hour] DESC;


-- Business Transaction 3
-- Do stations with more lines tend to have more incidents?

WITH lines AS (
	SELECT s.stationID, s.stationName,
        COUNT(sl.stationLine) AS number_of_station_lines
	FROM Station s
	JOIN StationLine sl ON s.stationID = sl.stationID
	GROUP BY s.stationID, s.stationName ),

incidents AS (
	SELECT s.stationID, s.stationName,
        COUNT(d.dailyIncidentID) AS number_of_incidents
	FROM DailyIncidentNearStation d
	JOIN Station s ON s.stationID = d.stationID
	GROUP BY s.stationID, s.stationName )

SELECT l.number_of_station_lines AS 'No. of Station Lines',
    CAST(ROUND(AVG(i.number_of_incidents * 1.0), 1) AS FLOAT) 
AS 'Avg Incidents per No. of Lines'
FROM lines l
	JOIN incidents i ON l.stationID = i.stationID
GROUP BY l.number_of_station_lines
ORDER BY l.number_of_station_lines;


-- Business Transaction 4
-- What are the top 10 most frequently occuring offense types?

SELECT TOP 10 f.offenseCategory AS 'Offense Type', 
	COUNT(d.dailyIncidentID) AS 'Total Number of Incidents'
FROM DailyIncidentNearStation d
	JOIN Involve i ON i.dailyIncidentID = d.dailyIncidentID
	JOIN Offense f ON f.offenseID = i.offenseID
GROUP BY f.offenseCategory
ORDER BY [Total Number of Incidents] DESC


-- Business Transaction 5
-- What are the total number of incidents?

SELECT COUNT(dailyIncidentID) AS 'Total Incidents'
FROM DailyIncidentNearStation

-- Business Transaction 6
-- What is the share of total incidents by time of the day?

WITH IncidentTimeOfDay AS (
	SELECT d.dailyIncidentID,
		CASE
			WHEN DATEPART(hour, dailyIncidentTime) BETWEEN 6 AND 9 THEN 'Morning Peak Hours'
			WHEN DATEPART(hour, dailyIncidentTime) BETWEEN 15 AND 18 THEN 'Evening Peak Hours'
			ELSE 'Off-Peak Hours'
		END AS time_of_day
	FROM DailyIncidentNearStation d )

SELECT i.time_of_day AS 'Time of Day', 
	CAST(ROUND(COUNT(i.dailyIncidentID) * 100.0 / 
		(SELECT COUNT(dailyIncidentID) FROM IncidentTimeOfDay), 2) AS FLOAT) AS 'Share of Total Incidents'	
FROM IncidentTimeOfDay i
GROUP BY i.time_of_day



-- Business Transaction 7
-- What is the station with the most number of incidents?

SELECT TOP 1 s.stationName AS 'Station', COUNT(d.dailyIncidentID) 'Total No. of Incidents'
FROM DailyIncidentNearStation d
	JOIN Station s ON s.stationID = d.stationID
GROUP BY s.stationName
ORDER BY [Total No. of Incidents] DESC


-- Business Transaction 8
-- Which station line has the most number of incidents?

SELECT TOP 1 sl.stationLine AS 'Station Line', COUNT(d.dailyIncidentID) AS 'Number of Incidents'
FROM DailyIncidentNearStation d
	JOIN StationLine sl ON sl.stationID = d.stationID
GROUP BY sl.stationLine
ORDER BY [Number of Incidents] DESC


-- Business Transaction 9
-- What is the total number of crime over the months?

SELECT t.timeYear AS 'Year' ,t.timeMonth AS 'Month', COUNT(d.dailyIncidentID) AS 'Number of Incidents'
FROM DailyIncidentNearStation d, [Time] t
WHERE t.timeID = d.timeID
GROUP BY t.timeYear,t.timeMonth, MONTH(d.dailyIncidentDate)
ORDER BY t.timeYear, MONTH(d.dailyIncidentDate), COUNT(d.dailyIncidentID) DESC


-- Business Transaction 10
-- How has customer and employee injury changed over time? 

SELECT t.timeYear AS 'Year', t.timeMonth AS 'Month',
	ci.customerInjuryTotalRate AS 'Total Customer Injury Rate',
	ei.employeeInjuryTotalRate AS 'Total Employee Injury Rate'
FROM Time t
	JOIN CustomerInjury ci ON ci.timeID = t.timeID
	JOIN EmployeeInjury ei ON ei.timeID = t.timeID
ORDER BY t.timeYear;


-- Business Transaction 11
-- How have the most frequent types of offenses changed over the months? 

WITH CrimeByMonth AS (
    SELECT YEAR(d.dailyIncidentDate) AS dailyIncidentYear,
        MONTH(d.dailyIncidentDate) AS dailyIncidentMonthNumber,
        DATENAME(MONTH, d.dailyIncidentDate) AS dailyIncidentMonth,
        o.offenseCategory AS offenseType,
        COUNT(d.dailyIncidentID) AS offenseCount
    FROM DailyIncident d
    	JOIN Involve i ON d.dailyIncidentID = i.dailyIncidentID
    	JOIN Offense o ON i.offenseID = o.offenseID
    GROUP BY YEAR(d.dailyIncidentDate), MONTH(d.dailyIncidentDate),
        DATENAME(MONTH, d.dailyIncidentDate), o.offenseCategory ),

YearlyCrimeTotals AS (
    SELECT dailyIncidentYear, offenseType,
        SUM(offenseCount) AS totalYearlyOffense
    FROM CrimeByMonth
    GROUP BY dailyIncidentYear, offenseType ),


RankedCrimes AS (
    SELECT dailyIncidentYear, offenseType, totalYearlyOffense,
        DENSE_RANK() OVER (PARTITION BY dailyIncidentYear
            ORDER BY totalYearlyOffense DESC) AS CrimeRank
    FROM YearlyCrimeTotals )

SELECT cbm.dailyIncidentYear AS "Year",
    cbm.dailyIncidentMonthNumber AS "Month Number",
    cbm.dailyIncidentMonth AS "Month",
    cbm.offenseType AS "Offense Type",
    cbm.offenseCount AS "Number of Incidents"
FROM CrimeByMonth cbm 
JOIN RankedCrimes rc ON cbm.dailyIncidentYear = rc.dailyIncidentYear
    AND cbm.offenseType = rc.offenseType
WHERE rc.CrimeRank <= 3
ORDER BY  cbm.dailyIncidentYear,cbm.dailyIncidentMonthNumber, cbm.offenseCount DESC;




        

