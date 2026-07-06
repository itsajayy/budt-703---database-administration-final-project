-- Which transportation mode is the most risky overall?

SELECT 
    SUM(s.safetyRailEventRate + c.crimeRailRate) AS 'railRisk',
    SUM(safetyBusEventRate + crimeBusRate) AS 'busRisk'
FROM Safety s
JOIN CrimeView c ON s.timeID = c.timeID
JOIN CustomerInjuryView ci ON ci.timeID = c.timeID;

-- What are the most frequent offense types across the WMATA system? 
-- to see which offense is the most frequent/serious?

SELECT TOP 10 offenseDescription AS OffenseType, COUNT(dailyIncidentID) AS TotalIncidents
FROM incidentoffensestation
GROUP BY offenseDescription
ORDER BY TotalIncidents DESC;


-- Which 5 days of the year have the highest rates of crime? 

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

