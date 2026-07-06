USE BUDT703_Project_0506_05


-- Station Incidents during Time of Day View

DROP VIEW IF EXISTS station_incident_summary AS
GO 
CREATE VIEW station_incident_summary AS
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
GROUP BY sc.stationName, sc.time_classification;


-- Top 3 Offense Types over time

DROP VIEW IF EXISTS Top3CrimesView;
GO
CREATE VIEW Top3CrimesView
AS
WITH CrimeByMonth AS (
    SELECT 
        YEAR(d.dailyIncidentDate) AS dailyIncidentYear,
        MONTH(d.dailyIncidentDate) AS dailyIncidentMonthNumber,
        DATENAME(MONTH, d.dailyIncidentDate) AS dailyIncidentMonth,
        o.offenseCategory AS offenseType,
        COUNT(d.dailyIncidentID) AS offenseCount
    FROM DailyIncident d
    JOIN Involve i 
        ON d.dailyIncidentID = i.dailyIncidentID
    JOIN Offense o 
        ON i.offenseID = o.offenseID
    GROUP BY 
        YEAR(d.dailyIncidentDate),
        MONTH(d.dailyIncidentDate),
        DATENAME(MONTH, d.dailyIncidentDate),
        o.offenseCategory
),
YearlyCrimeTotals AS (
    SELECT 
        dailyIncidentYear,
        offenseType,
        SUM(offenseCount) AS totalYearlyOffense
    FROM CrimeByMonth
    GROUP BY 
        dailyIncidentYear, 
        offenseType
),
RankedCrimes AS (
    SELECT 
        dailyIncidentYear,
        offenseType,
        totalYearlyOffense,
        DENSE_RANK() OVER (
            PARTITION BY dailyIncidentYear
            ORDER BY totalYearlyOffense DESC
        ) AS CrimeRank
    FROM YearlyCrimeTotals
)
SELECT 
    cbm.dailyIncidentYear AS "Year",
    cbm.dailyIncidentMonthNumber AS "Month Number",
    cbm.dailyIncidentMonth AS "Month",
    cbm.offenseType AS "Offense Type",
    cbm.offenseCount AS "Number of Incidents"
FROM CrimeByMonth cbm 
JOIN RankedCrimes rc
    ON cbm.dailyIncidentYear = rc.dailyIncidentYear
    AND cbm.offenseType = rc.offenseType
WHERE rc.CrimeRank <= 3;
GO


-- Filter incidents that are less than or equal to 0.5 km to its nearest station

DROP VIEW IF EXISTS DailyIncidentNearStation AS
GO 
CREATE VIEW DailyIncidentNearStation AS
SELECT *
FROM DailyIncident
WHERE dailyIncidentDistanceNearStation <= 0.5


DROP VIEW IF EXISTS CustomerInjuryView
GO
CREATE VIEW CustomerInjuryView AS (
	SELECT i.timeID, i.customerInjuryRail, i.customerInjuryBus, i.customerInjuryMetroAccess, 
		i.customerInjuryRail + i.customerInjuryBus + i.customerInjuryMetroAccess AS customerInjuryTotal, 
		i.customerInjuryRailRate, i.customerInjuryBusRate, i.customerInjuryMetroAccessRate, i.customerInjuryTotalRate
	FROM CustomerInjury i )
GO


DROP VIEW IF EXISTS IncidentOffenseStation
GO
CREATE VIEW IncidentOffenseStation AS (
	SELECT d.*, o.offenseDescription, s.stationName, s.stationAddress
	FROM Offense o, DailyIncident d, Station s, Involve i
	WHERE i.dailyIncidentID = d.dailyIncidentID AND o.offenseID = i.offenseID AND 
		d.stationID = s.stationID )
GO



