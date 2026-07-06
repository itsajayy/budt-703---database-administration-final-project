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
    cbm.dailyIncidentYear,
    cbm.dailyIncidentMonthNumber,
    cbm.dailyIncidentMonth,
    cbm.offenseType,
    cbm.offenseCount
FROM CrimeByMonth cbm
JOIN RankedCrimes rc
    ON cbm.dailyIncidentYear = rc.dailyIncidentYear
    AND cbm.offenseType = rc.offenseType
WHERE rc.CrimeRank <= 3;
GO

SELECT * FROM Top3CrimesView
ORDER BY dailyIncidentYear, dailyIncidentMonthNumber;