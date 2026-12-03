# Task 20 — Developer A vs. Developer B
## 1. Same result?
Rows returned by A: _419,597_   Rows returned by B: _419,597_   How I proved they are identical: both of them return the same columns from the same table, with the same no. of rows.
## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)
## 3. Operators            (every operator: what it does, why SQL Server chose it)
  - Index scan: meaning it reads all leaf pages of the index, and SQL Server chose it because the query needs to read all rows in the table.
  - Index seek: meaning it reads only the leaf pages that match the seek predicate, and SQL Server chose it because the query has a WHERE clause that can use the index, but in our examples, there is no WHERE clause, so it is not used.
  - Left semi join (short circuit): meaning it returns rows from the left table that have a match in the right table, and SQL Server chose it because the query needs to check for existence of related rows in another table.
  - Sort: meaning it orders the rows based on specified columns, and SQL Server chose it because the query has an ORDER BY clause.
  - Parallelism (gather streams): meaning it combines multiple threads of execution into a single stream, and SQL Server chose it because the query is complex and can benefit from parallel execution.
## 4. Duplicate enrollments (where each plan removes them)
  - In Left semi join, duplicate enrollments are removed because it only returns rows from the left table that have a match in the right table, effectively filtering out duplicates.
## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
  - Index scan on the StudentProfile and Enrollment tables, as both queries need to read all rows from these tables.
  - Index seek is not used in either query, as there are no WHERE clauses that can utilize the indexes, so it returns no rows.
  - Sort is used in both queries to order the results based on specified columns, as indicated by the ORDER BY clause.
## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)
## 7. Five runs after warm-up
| Run | Order  | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1   | A → B  |     1392       |     1380       |
| 2   | B → A  |     1388       |     1359       |
| 3   | A → B  |     1436       |     1359       |
| 4   | B → A  |     1358       |     1413       |
| 5   | A → B  |     1373       |     1466       |
| Avg |        |     1117.8     |     1405.4     |
## 8. Comparison
| Metric                    | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows             |   419,597   |   419,597   |
| Logical reads             | 17919 + 2343| 17919 + 2343|
| Physical reads            |      0      |      0      |
| Average CPU time (ms)     |    437.6    |    443.2    |
| Average elapsed time (ms) |   1117.8    |   1405.4    |
| Main logical operators    |  Adaptive join  |  Adaptive join           |
| Main physical operators   |  Semi left join  |  Semi left join           |
| Estimated subtree cost    |  15.1875   |  15.1875   |
| Final conclusion          |  Developer A is faster, it achieved slightly lower avg cpu and time  |   |
## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?
- Developer A is faster, as it achieved slightly lower average CPU and elapsed time compared to Developer B. However, the performance difference is not significant, because new SSMS versions internally convert the inner join to a left semi join, which is the same operator used by Developer A. 
- Both developers queries are expected to perform similarly as the data grows, but if the indexes change or if the data distribution changes significantly, it could potentially flip the performance results.