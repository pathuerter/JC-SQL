--https://www.db-fiddle.com/f/5jhx9Mxr3v2qEvgYxMZbi4/0 - orig
--https://www.db-fiddle.com/f/5jhx9Mxr3v2qEvgYxMZbi4/6 - upadate for dbfiddle and mysql5.7

USE DB

-- IF OBJECT_ID('tempdb..#UnqMemDOB') IS NOT NULL DROP TABLE #UnqMemDOB; 
DROP TABLE IF EXISTS #UnqMemDOB;

SELECT DISTINCT MemberId AS MEMBERID, dbo.FN_ToDate(DATEADD(dd,((PatientAge*365)*-1),GETDATE())) as DOB 
INTO #UnqMemDOB
FROM ClaimsTable

SELECT MEMBERID, COUNT(MEMBERID) AS [COUNT]
FROM #UnqMemDOB tt
GROUP BY MEMBERID
HAVING COUNT(MEMBERID) > 1 

DROP TABLE #UnqMemDOB 


IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL DROP TABLE #tmpTable;
IF OBJECT_ID('tempdb..#DupMembers') IS NOT NULL DROP TABLE #DupMembers;
IF OBJECT_ID('dbo.MaxDOB') IS NOT NULL DROP FUNCTION dbo.MaxDOB
ß
SELECT DISTINCT MemberId, PatientAge
--, dbo.FN_ToDate(DATEADD(dd,((PatientAge*365)*-1),GETDATE())) as DOB 
INTO #tmpTable
FROM ClaimsTable
GO


CREATE FUNCTION dbo.MaxDOB(@memberid AS varchar(50)) RETURNS TABLE
AS 
  RETURN
    SELECT MAX(PatientAge) AS MaxAge
    FROM ClaimsTable
    WHERE MemberId = @MemberId
GO

SELECT DISTINCT c.MemberID, c.PatientAge
INTO #DupMembers
FROM dbo.ClaimsTable c
WHERE c.MemberID IN
(
      SELECT DISTINCT MEMBERID
      FROM dbo.#tmpTable tt
      GROUP BY MEMBERID
      HAVING COUNT(MEMBERID) > 1 
)
ORDER BY c.MemberID
GO

BEGIN TRAN

UPDATE c
	SET c.PatientAge = a.MaxAge
-- SELECT DISTINCT c.MemberID, a.MaxAge
FROM dbo.ClaimsTable c
JOIN dbo.#DupMembers dm ON dm.MemberID = c.MemberID
CROSS APPLY dbo.MaxDOB(c.MemberId) AS a

IF OBJECT_ID('tempdb..#UnqMemDOB') IS NOT NULL DROP TABLE #tmpTable; 

SELECT DISTINCT MemberId AS MEMBERID, dbo.FN_ToDate(DATEADD(dd,((PatientAge*365)*-1),GETDATE())) as DOB 
INTO #UnqMemDOB
FROM ClaimsTable

SELECT MEMBERID, COUNT(MEMBERID) AS [COUNT]
FROM #UnqMemDOB tt
GROUP BY MEMBERID
HAVING COUNT(MEMBERID) > 1 

DROP TABLE #UnqMemDOB 
