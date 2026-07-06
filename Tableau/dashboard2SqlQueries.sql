-- How has the type of offenses changed over the months? (top 3 crime in each month)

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
WHERE rc.CrimeRank <= 3
ORDER BY  cbm.dailyIncidentYear,cbm.dailyIncidentMonthNumber, cbm.offenseCount DESC;


-- What are the number of total incidents per month?
SELECT t.timeYear AS 'Year' ,t.timeMonth AS 'Month', COUNT(d.dailyIncidentID) AS 'Number of Incidents'
FROM DailyIncidentNearStation d, [Time] t
WHERE t.timeID = d.timeID
GROUP BY t.timeYear,t.timeMonth, MONTH(d.dailyIncidentDate)
ORDER BY t.timeYear, MONTH(d.dailyIncidentDate), COUNT(d.dailyIncidentID) DESC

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

