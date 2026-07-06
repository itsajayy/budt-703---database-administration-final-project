USE BUDT703_Project_0506_05

-- What are the number of total incidents per month, which months are the highest?
SELECT t.timeMonth AS 'Month', COUNT(d.dailyIncidentID) AS 'Number of Incidents'
FROM DailyIncidentNearStation d, [Time] t
WHERE t.timeID = d.timeID
GROUP BY t.timeMonth
ORDER BY COUNT(d.dailyIncidentID) DESC


-- How has the type of offenses changed over time

SELECT t.timeYear AS 'Year', t.timeMonth AS 'Month', o.offenseCategory AS 'Type of Offense', COUNT(o.offenseCategory) AS 'Number of offenses'
FROM DailyIncidentNearStation d, [Time] t, Offense o, Involve i
WHERE i.dailyIncidentID = d.dailyIncidentID AND o.offenseID = i.offenseID AND d.timeID = t.timeID
GROUP BY t.timeYear, t.timeMonth, o.offenseCategory
ORDER BY t.timeYear, COUNT(o.offenseCategory) DESC


-- How has the type of offenses changed over the years (most popular crime in 2021,
-- most popular crime in 2022, etc)

SELECT t.timeYear AS 'Year', o.offenseCategory AS 'Type of Offense', COUNT(o.offenseID) AS 'Number of Offenses'
FROM Offense o, Involve i, DailyIncidentNearStation d, [Time] t
WHERE i.dailyIncidentID = d.dailyIncidentID AND o.offenseID = i.offenseID AND d.timeID = t.timeID
GROUP BY o.offenseCategory, t.timeYear
ORDER BY t.timeYear, COUNT(o.offenseCategory) DESC




-- Which transportation mode is the most risky overall?

SELECT 
    SUM(s.safetyRailEventRate + c.crimeRailRate) AS 'Risk of Rail',
    SUM(safetyBusEventRate + crimeBusRate) AS 'Risk of Bus'
FROM Safety s
JOIN CrimeView c ON s.timeID = c.timeID
JOIN CustomerInjuryView ci ON ci.timeID = c.timeID;

-- What are the most frequent offense types across the WMATA system? 
-- to see which offense is the most frequent/serious?

SELECT TOP 10 o.offenseCategory AS 'Type of Offense', COUNT(d.dailyIncidentID) AS 'Total Incidents'
FROM Offense o, Involve i, DailyIncidentNearStation d
WHERE o.offenseID = i.offenseID AND i.dailyIncidentID = d.dailyIncidentID
GROUP BY o.offenseCategory
ORDER BY COUNT(d.dailyIncidentID) DESC;


-- Which 5 days of the year have the highest number of crime? 

WITH DailyCounts AS (
        SELECT YEAR(d.dailyIncidentDate) AS IncidentYear, d.dailyIncidentDate AS 'Date', DATEPART(Quarter,d.dailyIncidentDate) AS Quarter ,FORMAT(d.dailyIncidentDate,'dddd') AS 'Day',COUNT(*) AS CrimeTotal,ROW_NUMBER() OVER ( 
            PARTITION BY YEAR(d.dailyIncidentDate)
            ORDER BY COUNT(*) DESC) AS rn
    FROM DailyIncident d
    GROUP BY YEAR(d.dailyIncidentDate), d.dailyIncidentDate)
SELECT IncidentYear, Date,Quarter, Day, CrimeTotal 
FROM DailyCounts
WHERE rn <= 5
ORDER BY IncidentYear, CrimeTotal DESC;




 
-- Which WMATA stations have the highest number of daily incidents, and how do they rank overall? 
SELECT s.stationName AS 'Station Name', COUNT(d.dailyIncidentID) AS 'Incident Count'
FROM DailyIncidentNearStation d
JOIN Station s
	ON d.stationID = s.stationID
GROUP BY s.stationID, s.stationName
ORDER BY COUNT(d.dailyIncidentID) DESC, stationName;

-- How does overall safety performance compare between Rail, Bus, and MetroAccess over time?

SELECT t.timeYear AS 'Year', t.timeMonth AS 'Month',
s.safetyBusCollision AS 'Safety Bus Collision', 
s.safetyBusFire AS 'Safety Bus Fire', 
s.safetyBusHazardousMaterialSpill AS 'Safety Bus Hazardous Material Spill',
s.safetyBusOtherEvent AS 'Bus Total Events',
s.safetyBusEventRate AS 'Bus Event Rate',
s.safetyRailCollision AS 'Safety Rail Collision',
s.safetyRailDerailment AS 'Safety Rail Derailment',
s.safetyRailFire AS 'Safety Rail Fire',
s.safetyRailHazardousMaterialSpill AS 'Safety Rail Other Event',
s.safetyRailOtherEvent AS 'Rail Other Events',
s.safetyRailEventRate AS 'Rail Event Rate',
s.safetyMetroAccessCollision AS 'Safety Metro Access Collision',
s.safetyMetroAccessFire  AS 'Safety Metro Access Fire',
s.safetyMetroAccessHazardousMaterialSpill AS 'Safety Metro Access Hazardous Material Spill',
s.safetyMetroAccessOtherEvent AS 'Safety Metro Access Other Event',
s.safetyMetroAccessEventRate AS 'Safety Metro Access Event Rate'
FROM Safety s
JOIN Time t
    ON s.timeID = t.timeID
ORDER BY t.timeYear, t.timeMonth;


-- How do customer injuries and employee injuries vary over time, and which group is most affected? 
SELECT t.timeYear AS 'Year', t.timeMonth AS 'Month',
ci.customerInjuryTotalRate AS 'Total Customer Injury Rate',
ei.employeeInjuryTotalRate AS 'Total Employee Injury Rate'
FROM Time t
JOIN CustomerInjury ci
	ON ci.timeID = t.timeID
JOIN EmployeeInjury ei
	ON ei.timeID = t.timeID
ORDER BY t.timeYear;



-- How many crime incidents occur on each day of the week?
SELECT DATENAME(weekday, d.dailyIncidentDate) AS 'Day',
    COUNT(d.dailyIncidentID) AS 'Count of Incidents'
FROM DailyIncident d
GROUP BY DATENAME(weekday, d.dailyIncidentDate)
ORDER BY COUNT(d.dailyIncidentID) DESC;
 
 
-- Which station line have the most amount of crime incidents?
SELECT sl.stationLine AS 'Station Line',
          	COUNT(d.dailyIncidentID) AS 'Count of Incidents'
FROM DailyIncidentNearStation d
          	JOIN station s ON s.stationID = d.stationID
          	JOIN StationLine sl ON sl.stationID = s.stationID
GROUP BY sl.stationLine
ORDER BY COUNT(d.dailyIncidentID) DESC;
 
-- Do stations with more lines tend to have more incidents?
WITH lines AS (
	SELECT s.stationID, s.stationName,
        COUNT(sl.stationLine) AS number_of_station_lines
	FROM station s
	JOIN StationLine sl ON s.stationID = sl.stationID
	GROUP BY s.stationID, s.stationName
),
incidents AS (
	SELECT s.stationID, s.stationName,
        COUNT(d.dailyIncidentID) AS number_of_incidents
	FROM DailyIncidentNearStation d
	JOIN station s ON s.stationID = d.stationID
	GROUP BY s.stationID, s.stationName
)
SELECT l.number_of_station_lines AS 'Count of Station Lines',
    AVG(i.number_of_incidents * 1.0) AS 'Average Number of Incidents'
FROM lines l
JOIN incidents i ON l.stationID = i.stationID
GROUP BY l.number_of_station_lines
ORDER BY AVG(i.number_of_incidents * 1.0) DESC;
 
 
-- How do the number of crime incidents differ during different time periods at each station?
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
	GROUP BY stationName
	HAVING COUNT(dailyIncidentID) >= 50 ) -- Filtering out stations with too few incidents
 
SELECT sc.stationName AS 'Station', sc.time_classification AS 'Time Period',
    COUNT(sc.dailyIncidentID) AS 'Count of Incidents',
	CASE
    	WHEN sc.time_classification = 'Off-Peak Hours' THEN COUNT(sc.dailyIncidentID) / 10.0
    	WHEN sc.time_classification = 'Morning Peak Hours' THEN COUNT(sc.dailyIncidentID) / 4.0
    	WHEN sc.time_classification = 'Evening Peak Hours' THEN COUNT(sc.dailyIncidentID) / 4.0
	END AS 'Number of Crimes per Hour'
FROM station_incident_time_classification sc
JOIN station_total_incidents sti
	ON sc.stationName = sti.stationName
GROUP BY sc.stationName, sc.time_classification
ORDER BY sc.stationName, [Number of Crimes per Hour] DESC;
 
 
-- Which offense types are most common at the top 10 stations during different time periods?
WITH station_incident_classification AS (
	SELECT s.stationName, d.dailyIncidentID, o.offenseCategory,
       	CASE
           	WHEN DATEPART(hour, d.dailyIncidentTime) BETWEEN 6 AND 9 THEN 'Morning Peak Hours'
           	WHEN DATEPART(hour, d.dailyIncidentTime) BETWEEN 15 AND 18 THEN 'Evening Peak Hours'
           	ELSE 'Off-Peak Hours'
       	END AS hours_classification
	FROM DailyIncidentNearStation d
    	JOIN station s ON d.stationID = s.stationID
    	JOIN involve l ON l.dailyIncidentID = d.dailyIncidentID
    	JOIN offense o ON o.offenseID = l.offenseID),
 
top_10_stations AS (
	SELECT stationName
	FROM (
    	SELECT stationName,
               COUNT(dailyIncidentID) AS total_incidents,
               DENSE_RANK() OVER (ORDER BY COUNT(dailyIncidentID) DESC) AS station_rank
    	FROM station_incident_classification
    	GROUP BY stationname
	) ranked
	WHERE station_rank <= 10 ),
 
station_aggregated AS (
	SELECT c.stationName, c.offenseCategory, c.hours_classification,
           COUNT(c.dailyIncidentID) AS number_of_incidents
	FROM station_incident_classification c
	JOIN top_10_stations t ON c.stationName = t.stationName
	GROUP BY c.stationName, c.offenseCategory, c.hours_classification ),
 
station_ranked AS (
	SELECT *,
           DENSE_RANK() OVER (
               PARTITION BY stationName ORDER BY number_of_incidents DESC
       	) AS offense_rank
	FROM station_aggregated )
 
SELECT s.stationName AS 'Station', s.offenseCategory AS 'Offense Category',
    s.hours_classification AS 'Time Period', s.number_of_incidents AS 'Count of Incidents'
FROM station_ranked s
WHERE offense_rank <= 3
ORDER BY stationName, offense_rank;
 
 
-- How do the number of monthly crime incident counts vary across the top 10 stations?
WITH top_10_stations AS (
	SELECT TOP 10 s.stationName, COUNT(DISTINCT d.dailyIncidentID) AS total_incidents
	FROM DailyIncidentNearStation d
    	JOIN station s ON d.stationID = s.stationID
	GROUP BY s.stationName
	ORDER BY total_incidents DESC
)
SELECT s.stationname AS 'Station', ti.timeMonth AS 'Month',
	COUNT(DISTINCT d.dailyIncidentID) AS 'Count of Incidents'
FROM DailyIncidentNearStation d
	JOIN station s ON d.stationID = s.stationID
	JOIN top_10_stations t ON s.stationname = t.stationname
	JOIN [Time] ti ON ti.timeID = d.timeID
GROUP BY s.stationName, ti.timeMonth, DATEPART(MONTH, d.dailyIncidentDate)
ORDER BY s.stationName, DATEPART(MONTH, d.dailyIncidentDate);





