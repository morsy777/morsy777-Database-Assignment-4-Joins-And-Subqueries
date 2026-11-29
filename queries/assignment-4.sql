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





-- Task 08





-- Task 09





-- Task 10





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0





-- Task 0






