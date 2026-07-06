USE BUDT703_Project_0506_05


-- What is the most frequent offense type over time?

SELECT t.timeYear AS 'Year', t.timeMonth AS 'Month', o.offenseCategory AS 'Type of Offense', COUNT(o.offenseId) AS 'Number of offenses'
FROM DailyIncidentNearStation d, [Time] t, Offense o, Involve i
WHERE i.dailyIncidentID = d.dailyIncidentID AND o.offenseID = i.offenseID AND d.timeID = t.timeID
GROUP BY t.timeYear, t.timeMonth, o.offenseCategory,  t.timeID
ORDER BY t.timeID, COUNT(o.offenseCategory) DESC


-- How has the type of offenses changed over the years

SELECT t.timeYear AS 'Year', o.offenseCategory AS 'Type of Offense', COUNT(o.offenseID) AS 'Number of Offenses'
FROM Offense o, Involve i, DailyIncidentNearStation d, [Time] t
WHERE i.dailyIncidentID = d.dailyIncidentID AND o.offenseID = i.offenseID AND d.timeID = t.timeID
GROUP BY o.offenseCategory, t.timeYear
ORDER BY t.timeYear, COUNT(o.offenseCategory) DESC

