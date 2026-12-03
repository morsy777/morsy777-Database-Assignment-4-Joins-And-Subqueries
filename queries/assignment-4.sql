USE LmsTrainingLab;
GO

-- Task 01
DECLARE @PageNumber INT = 1; -- WE USUALLY TAKE THE PAGENO. FROM THE USER
DECLARE @PageSize INT = 6;

SELECT 
	C.[Code], 
	C.[Title], 
	D.[Name] AS [Department Name], 
	C.[CreditHours], 
	C.[Price]
FROM [academic].[Courses] AS C 
INNER JOIN [academic].[Departments] AS D
ON C.DepartmentId = D.Id
ORDER BY C.Price, C.Code
OFFSET (@PageNumber - 1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;



-- Task 02
SELECT 
	D.[Code] AS [Dept Code],  
	D.[Name] AS [Department], 
	C.[Code] AS [Course Code], 
	ISNULL(C.[Title], 'No Courses Available') AS [Course]
FROM [academic].[Courses] AS C 
INNER JOIN [academic].[Departments] AS D
ON C.DepartmentId = D.Id
ORDER BY [Department], [Course]



-- Task 03
SELECT 
	FORMAT(GETUTCDATE(), 'dd MMM yyyy') AS [Today],
	SP.StudentNumber AS [Student No],
	U.FirstName + ' ' + U.LastName AS [Full Name],
	U.Email AS [Email], 
	COALESCE(U.PhoneNumber, SP.EmergencyContactPhone, 'Not Provided') AS [Phone],
	SP.AdmissionDate AS [Admitted],
	DATEDIFF(DAY, SP.AdmissionDate, SYSDATETIME()) AS [Days Since Admission],
	SP.CurrentGpa AS [GPA]
FROM [identity].[StudentProfiles] AS SP 
INNER JOIN [identity].[Users] AS U
ON SP.UserId = U.Id
ORDER BY SP.AdmissionDate DESC, SP.StudentNumber



-- Task 04
SELECT 
	C.[Code] AS [Code], 
	C.[Title] AS [Course], 
	C.[CreditHours] AS [Credit Hours],  
	C.[Price] AS [Price]
FROM [academic].[Courses] AS C 
LEFT JOIN [content].[CourseModules] AS CM
ON C.Id = CM.CourseId
WHERE C.[IsActive] = 1 AND CM.Id IS NULL
ORDER BY [Credit Hours] DESC, [Course]

-- JUST FOR TESTING MY ANSER
SELECT *
FROM [academic].[Courses] AS C 
FULL OUTER JOIN [content].[CourseModules] AS CM
ON C.Id = CM.CourseId
WHERE C.[Code] = 'CS201'



-- Task 05
SELECT 
	FORMAT(GETUTCDATE(), 'dd MMM yyyy') AS [Today],
	SP.[StudentNumber] AS [Student No],
	I.[InvoiceNumber] AS [Invoice],
	I.[TotalAmount] AS [Total],
	I.[PaidAmount] AS [Paid],
	I.[TotalAmount] - I.[PaidAmount] AS [Remaining],
	I.[DueAtUtc] AS [Due (UTC)],
	DATEDIFF(DAY, SYSUTCDATETIME(), I.[DueAtUtc]) AS [Days Until Due]
FROM [identity].[StudentProfiles] AS SP
INNER JOIN [finance].[Invoices] AS I
ON SP.Id = I.StudentId
ORDER BY Remaining DESC, Invoice;



-- Task 06
SELECT
	I.[InvoiceNumber] AS [Invoice],
	I.[TotalAmount] AS [Invoice Total],
	I.[PaidAmount] AS [Payment],
	P.[PaidAtUtc] AS [Paid At (UTC)],
	CASE
		WHEN P.[Status] IS NULL THEN 'No Qualifying Payment'
		ELSE 'Payment Recorded'
	END AS [Status]
FROM [finance].[Invoices] AS I
LEFT JOIN [finance].[Payments] AS P
ON I.Id = P.InvoiceId AND I.[PaidAmount] >= 500 
ORDER BY [Invoice], [Paid At (UTC)] DESC



-- Task 07
SELECT	
	C.[Title] AS [Course],
	CONCAT(C.[Code], '-', S.[SectionCode]) AS [Section],
	T.[Name] AS [Term],
	S.[Capacity] AS [Seats],
	DATEDIFF(DAY, T.[StartDate], T.[EndDate]) AS [Term Length (days)]
FROM [academic].[Courses] AS C
INNER JOIN [delivery].[Sections] AS S
ON C.Id = S.CourseId
INNER JOIN [delivery].[AcademicTerms] AS T
ON T.Id = S.TermId
ORDER BY T.[StartDate] DESC, [Section]



-- Task 08
-- USER -> STUDENT -> ENROLLEMENT -> SECTION

SELECT 
	SP.[StudentNumber] AS [Student No],
	U.[FirstName] + ' ' + U.[LastName] AS [Full Name],
	S.[SectionCode] AS [Section],
	E.[EnrolledAtUtc] AS [Enrolled At (UTC)],
	E.[FinalScore] AS [Final Score],
	ISNULL([FinalGrade], 'Pending') AS [Grade]
FROM [identity].[Users] AS U
INNER JOIN [identity].[StudentProfiles] AS SP
ON U.Id = SP.UserId
INNER JOIN [delivery].[Enrollments] AS E
ON E.StudentId = SP.Id
INNER JOIN [delivery].[Sections] AS S
ON S.Id = E.SectionId
ORDER BY [Final Score] DESC, [Student No]



-- Task 09
-- COURSE -> MODULES -> LESSONS
SELECT
	C.Title AS [Course],
	CM.Title AS [Module],
	L.Title AS [Lesson],
	ISNULL(L.EstimatedMinutes, 0) AS [Minutes],
	CASE 
		WHEN CM.Title IS NULL THEN 'Module Missing'
		WHEN L.Title IS NULL THEN 'Lesson Missing'
		WHEN L.IsPublished = 0 THEN 'Draft'
		ELSE 'Ready'
	END AS [Status]
FROM [academic].[Courses] AS C
LEFT JOIN [content].[CourseModules] AS CM
ON C.Id = CM.CourseId
LEFT JOIN [content].[Lessons] AS L
ON L.ModuleId = CM.Id
ORDER BY Course, Module, Lesson



-- Task 10
-- USER -> INSTRUCTOR -> SectionInstructors -> Section -> Course

SELECT
	FORMAT(GETUTCDATE(), 'dd MMM yyyy') AS [Today], 
	IP.[EmployeeNumber] AS [Employee No],
	U.FirstName + ' ' + U.LastName [Instructor],
	IP.AcademicTitle AS [Title],
	C.Title AS [Course],
	S.SectionCode AS [Section],
	DATEDIFF(MONTH, [HireDate], GETDATE()) AS [Months of Service],
	CASE
		WHEN SI.IsPrimary = 1 THEN 'Lead Instructor'
		ELSE 'Supporting Instructor'
	END AS [Responsibility]
FROM [identity].[Users] AS U
INNER JOIN [identity].[InstructorProfiles] AS IP 
ON U.Id = IP.UserId
INNER JOIN [delivery].[SectionInstructors] AS SI
ON SI.InstructorId = IP.Id
INNER JOIN [delivery].[Sections] AS S
ON S.Id = SI.SectionId
INNER JOIN [academic].[Courses] AS C
ON S.CourseId = C.Id
ORDER BY IP.[HireDate], [Instructor]


-- Task 11
-- USER -> STUDENT -> ENROLLEMENT -> SECTION -> COURSE

SELECT 
	SP.[StudentNumber] AS [Student No],
	U.[FirstName] + ' ' + U.[LastName] AS [Full Name],
	C.[Code] AS [Code],
	C.[Title] AS [Course],
	S.[SectionCode] AS [Section],
	C.[PassingScore] AS [Pass Mark],
	E.[FinalScore] AS [Score],
	E.[FinalScore] - C.[PassingScore] AS [Difference] ,
	CASE
		WHEN E.[FinalScore] >= C.[PassingScore] THEN 'Passed'
		WHEN E.[FinalScore] IS NULL THEN 'Pending'
		ELSE 'Failed'
	END AS [Result]
FROM [identity].[Users] AS U
INNER JOIN [identity].[StudentProfiles] AS SP
ON U.Id = SP.UserId
INNER JOIN [delivery].[Enrollments] AS E
ON E.StudentId = SP.Id
INNER JOIN [delivery].[Sections] AS S
ON S.Id = E.SectionId
INNER JOIN [academic].[Courses] AS C
ON S.CourseId = C.Id
ORDER BY [Course], [Score] DESC



-- Task 12
-- COURSE -> SECTION -> ENROLLEMENT -> ENROLLEMENT STATUS (CountsTowardCapacity = 1)

-- BASED ON THE RESULTS I THINK THERE IS SOMETHING WRONG IN THE DATA
SELECT 
	C.[Title] AS [Course],
	S.[SectionCode] AS [Section],
	S.[Capacity] AS [Capacity],
	COUNT(E.[Id]) AS [Seats Taken],
	CAST(COUNT(E.[Id]) * 100.0 / NULLIF(S.[Capacity], 0) AS DECIMAL(18, 2)) AS [Occupancy %]
FROM [delivery].[Sections] AS S
INNER JOIN [academic].[Courses] AS C
ON S.CourseId = C.Id
INNER JOIN [delivery].[Enrollments] AS E
ON S.Id = E.SectionId
INNER JOIN [ref].[EnrollmentStatuses] AS ES
ON E.EnrollmentStatusId = ES.Id
WHERE C.IsActive = 1 AND ES.CountsTowardCapacity = 1
GROUP BY C.[Title], S.[SectionCode], S.[Capacity]
HAVING COUNT(E.Id) >= 20;

-- I TESTED HERE THE NO. OF STUDENTS IN EACH SECTION OF EACEH COURSE
SELECT
	C.Code,
	S.SectionCode,
	COUNT(E.Id) AS [STUDENT COUNT]
FROM [delivery].[Sections] AS S
INNER JOIN [academic].[Courses] AS C
ON S.CourseId = C.Id
INNER JOIN [delivery].[Enrollments] AS E
ON S.Id = E.SectionId
INNER JOIN [ref].[EnrollmentStatuses] AS ES
ON E.EnrollmentStatusId = ES.Id
WHERE C.IsActive = 1 AND ES.CountsTowardCapacity = 1
GROUP BY C.Code, SectionCode
ORDER BY C.Code



-- Task 13
-- COURSE -> SECTION -> ENROLLEMENT

-- INITIAL SOLUTION (BUT ITS WRONG BECASE COUNT(E.Id) WILL COUNT THE FINALT SCORE EVEN IS IT NULL 
WITH PassedStudents AS
(
    SELECT
        C.[Code] AS Code,
        COUNT(*) AS PassedCount
    FROM delivery.Sections AS S
    INNER JOIN [academic].[Courses] AS C
        ON S.CourseId = C.Id
    INNER JOIN [delivery].[Enrollments] AS E
        ON S.Id = E.SectionId
    WHERE E.FinalScore >= C.PassingScore AND E.FinalScore IS NOT NULL
    GROUP BY C.[Code]
)
SELECT
	C.Code AS [Code],
	C.Title AS [Course],
	COUNT(E.Id) AS [Graded],
	MAX(E.FinalScore) AS [Highest],
	MIN(E.FinalScore) AS [Lowest],
	AVG(E.FinalScore) AS [Average],
	PS.PassedCount AS [Passed],
	COUNT(E.Id) - PS.PassedCount AS [Failed]
FROM [delivery].[Sections] AS S
INNER JOIN [academic].[Courses] AS C
ON S.CourseId = C.Id
INNER JOIN [delivery].[Enrollments] AS E
ON S.Id = E.SectionId
INNER JOIN PassedStudents AS PS
ON PS.Code = C.Code
WHERE C.IsActive = 1 
GROUP BY C.Code, C.Title, PS.PassedCount
HAVING COUNT(E.Id) > 10
ORDER BY [Average] DESC, [Code];


-- OTHER SOLUTION
WITH CourseStats AS 
(
	SELECT
        C.[Code] AS Code,
        COUNT(E.FinalScore) AS [Graded],
		MAX(E.FinalScore) AS Highest,
        MIN(E.FinalScore) AS Lowest,
        AVG(E.FinalScore) AS Average,
		SUM(CASE WHEN E.FinalScore >= C.PassingScore THEN 1 ELSE 0 END) AS [Passed]
    FROM delivery.Sections AS S
    INNER JOIN [academic].[Courses] AS C
        ON S.CourseId = C.Id
    INNER JOIN [delivery].[Enrollments] AS E
        ON S.Id = E.SectionId
	WHERE E.FinalScore IS NOT NULL AND C.IsActive = 1
    GROUP BY C.[Code]
)

SELECT
	C.Code,
	C.Title AS [Course],
	CS.Graded,
	CS.Highest,
	CS.Lowest,
	CS.Average,
	CS.Passed,
	CS.Graded - CS.Passed AS [Failed]
FROM [academic].[Courses] AS C
INNER JOIN CourseStats AS CS
ON C.Code = CS.Code
WHERE CS.Graded >= 10 AND CS.Average >= 85 
ORDER BY CS.Average DESC, C.Code;

-- Task 14
-- COURSE -> SECTION - ENROLLEMENT

SELECT
	YEAR(E.[EnrolledAtUtc]) AS [Year],
	MONTH(E.[EnrolledAtUtc]) AS [Month#],
	DATENAME(MONTH, E.[EnrolledAtUtc]) AS [Month],
	COUNT(E.[Id]) AS [Enrollments],
	COUNT(DISTINCT E.[StudentId]) AS [Students],
	COUNT(DISTINCT C.[Id]) AS [Courses]
FROM [academic].[Courses] AS C
INNER JOIN [delivery].[Sections] AS S
ON C.Id = S.CourseId
INNER JOIN [delivery].[Enrollments] AS E
ON S.Id = E.SectionId
WHERE E.[EnrolledAtUtc] >= DATEFROMPARTS(YEAR(GETUTCDATE()), 1, 1) 
	AND E.[EnrolledAtUtc] < DATEFROMPARTS(YEAR(GETUTCDATE()) + 1, 1, 1)
GROUP BY YEAR(E.[EnrolledAtUtc]), MONTH(E.[EnrolledAtUtc]), DATENAME(MONTH, E.[EnrolledAtUtc])
HAVING COUNT(E.[Id]) > 20
ORDER BY [Year], [Month#]



-- Task 15
SELECT 
	[Code],
	[Title],
	[Price]
FROM [academic].[Courses]
WHERE [IsActive] = 1 AND [Price] > (
	SELECT  
		SUM([Price]) / COUNT([Id])
	FROM [academic].[Courses] 
	WHERE [IsActive] = 1
)



-- Task 16
SELECT
	[Code],
	[Title] AS [Course],
	[CreditHours] AS [Credit Hours],
	[Price] 
FROM [academic].[Courses]
WHERE [IsActive] = 1 AND [CreditHours] IN(
	SELECT TOP 2 [CreditHours]
	FROM [academic].[Courses]
	WHERE [IsActive] = 1
	GROUP BY [CreditHours]
	ORDER BY [CreditHours] DESC
)
ORDER BY [CreditHours] DESC


-- Task 17
SELECT
	[Code],
	[Title] AS [Course],
	[CreditHours] AS [Credit Hours],
	[Price] 
FROM [academic].[Courses]
WHERE [IsActive] = 1 AND [Price] = (
	SELECT
		MAX([Price]) 
	FROM [academic].[Courses]
	WHERE [IsActive] = 1 AND [Price] < (
		SELECT MAX([Price])
		FROM [academic].[Courses]
		WHERE [IsActive] = 1
		)
)



-- Task 18
SELECT
	D.Id,
	D.[Name],
	C.[Code],
	C.[Title],
	C.[Price]
FROM [academic].[Courses] AS C
INNER JOIN [academic].[Departments] AS D
ON D.Id = C.DepartmentId 
WHERE C.Price IN (
	SELECT MAX(C2.[Price])
	FROM [academic].[Courses] AS C2
	INNER JOIN [academic].[Departments] AS D2
	ON D2.Id = C2.DepartmentId AND D2.Id = D.Id
	WHERE C2.[IsActive] = 1 
) AND C.[IsActive] = 1 
ORDER BY D.Id, C.[Price]

-- WHEN I REVIEWD MY SOLU WITH GPT IT SUGGEST TO USE C2.DepartmentId
-- INSTEAD OF INNER JOIN AT INNER QUERY, I INTINTIALLY FOCUS ON THE BEST SOLUTION.

SELECT
	D.Id,
	D.[Name],
	C.[Code],
	C.[Title],
	C.[Price]
FROM [academic].[Courses] AS C
INNER JOIN [academic].[Departments] AS D
ON D.Id = C.DepartmentId 
WHERE C.Price IN (
	SELECT MAX(C2.[Price])
	FROM [academic].[Courses] AS C2
	WHERE C2.[IsActive] = 1 AND C2.DepartmentId = D.Id
) AND C.[IsActive] = 1 
ORDER BY D.Id, C.[Price]


-- JUST TO TEST THE PREVIOUS QUERY
SELECT
	D.Id,
	MAX(C.[Price])
FROM [academic].[Courses] AS C
INNER JOIN [academic].[Departments] AS D
ON D.Id = C.DepartmentId 
GROUP BY D.Id

-- Task 19
SELECT
	D.[Name] AS [Department],
	COUNT(N.[AVGPERCOURSE]) AS [Graded Courses],
	AVG(N.[AVGPERCOURSE]) AS [Department Average]
FROM [academic].[Departments] AS D
INNER JOIN 
(
	SELECT
	C2.Id AS [CID],
	C2.DepartmentId AS [DID],
	AVG(E2.FinalScore) AS [AVGPERCOURSE]
	FROM [academic].[Courses] AS C2
	INNER JOIN [delivery].[Sections] AS S2
	ON C2.Id = S2.CourseId
	INNER JOIN [delivery].[Enrollments] AS E2
	ON S2.Id = E2.SectionId
	GROUP BY C2.Id, C2.DepartmentId) AS N
ON D.Id = N.[DID] 
GROUP BY D.[Name]
ORDER BY [Department Average] DESC, [Department] ASC



-- Developer A
SET STATISTICS IO ON
SET STATISTICS TIME ON
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].[StudentProfiles] AS s
INNER JOIN delivery.Enrollments AS e
ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO OFF
SET STATISTICS TIME OFF

SET STATISTICS IO ON
SET STATISTICS TIME ON
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].[StudentProfiles] AS s
WHERE EXISTS
(
SELECT 1
FROM delivery.Enrollments AS e
WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;
SET STATISTICS IO OFF
SET STATISTICS TIME OFF

