WINDOW FUNCTION 

The GROUP COUNT Window
SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,COUNT(salary) OVER (ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS Total_Count
FROM Employee
WHERE Department_Number = 401
ORDER BY 1;

• Note that the count is projected as a column in each row.
• There are 7 non-null salaries.
• The format for every row is the same so this can be projected from SQL Assistant.

,COUNT(salary) OVER (ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
To interpret the syntax, read it as it appears.
We want to count the salaries OVER the criteria defined within the parentheses.
1. Take ANY salary amount.
2. Count it with the all the non-nulls preceding it and all the non-nulls following it.
3. Project that count in this column for that row.

GROUP COUNT and Null
This window is termed a GROUP window because it is projecting a count for a “group” of rows.
The “group” for this particular query is the entire set of rows after qualifying on the WHERE
clause.
all nulls are ignored
Use COALESCE to add the nulls to the group's count

SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,COUNT(salary) OVER ( ) AS Total_Count
FROM Employee
WHERE Department_Number = 401
ORDER BY 1;

GROUP COUNT(*) - You can use COUNT(*) to count rows instead of values.
SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,COUNT(*) OVER ( ) AS Total_Count
FROM Employee
WHERE Department_Number = 401
ORDER BY 1;

Group SUM and AVG Window - Show employee details with their group SUM and AVG.
SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,SUM(salary) OVER ( )
,AVG(Salary) OVER ( )
FROM Employee
WHERE Department_Number = 401
ORDER BY 1;

In this example we are getting both the group sum and average.
Notice that the default headings describe the window as a Group Window.
There are 4 aggregate windows altogether.
The bottom 3 will be taught in the next module.
1. Group
2. Cumulative
3. Moving
4. Remaining

The ORDER BY can be an important consideration from a performance related point of view.

Group MIN and MAX Window
SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,MIN(salary) OVER ( )
,MAX(Salary) OVER ( )
FROM Employee
WHERE Department_Number = 401
ORDER BY 1;

Group AVG and QUALIFY
QUALIFY is to window aggregates as HAVING is to aggregates. The list shows the “Order of
Operations.” Notice, in the list, that window aggregates fall into a broader class of SQL referred
to as OLAP (On-Line Analytical Processing). This chart can be very helpful in understanding
result sets. Notice that window aggregates are performed after aggregations. In general:
• WHERE restricts rows that participate in those processes that follow it.
• HAVING gets applied after aggregation and, therefore, restricts rows participating in those processes following it.
• QUALIFY gets applied after window aggregates and, therefore, restricts rows participating in those processes following it.
• Although HAVING may be used to reference aggregates as well as non-aggregates,
WHERE may not reference aggregates because WHERE occurs prior to aggregation in the chart.
1. WHERE
2. AGGREGATION
3. HAVING
4. OLAP { [ PARTITION BY ] [ ORDER BY ] [ rows ] }
5. QUALIFY [ ORDER BY ]
6. SAMPLE | TOP N
7. ORDER BY
8. FORMAT
Find employees in department 401 whose salary is greater than their department average.
SELECT last_name AS Name
,salary_amount AS Salary
,department_numberAS Dept
,AVG(Salary) OVER ( ) AS GrpAvg
FROM Employee
WHERE Department_Number = 401
QUALIFY Salary > GrpAvg;

Qualifying a Non-Projected Column
You can qualify on a window aggregate value that is not being projected just like you can
perform a HAVING on a column that is not projected.
Find employees in department 401 whose salary is greater than their department average.
SELECT last_name AS Name
,salary_amount AS Salary
,department_numberAS Dept
,AVG(Salary) OVER ( ) AS GrpAvg
FROM Employee
WHERE Department_Number = 401
QUALIFY Salary > GrpAvg;

OR

SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
FROM Employee
WHERE Department_Number = 401
QUALIFY Salary > AVG(Salary) OVER ( );

GROUP COUNT and PARTITION
PARTITION is what is used to break results down by groupings. Not to confuse PARTITION
and GROUP, but the result, in the example, is still a GROUP COUNT because it acts on all rows
within a partition. In this case the partition is Department Number. Other than the fact that we
are using partition, everything works as described earlier, only with partitions, and not across the
entire set found in the table.
The keyword PARTITION may be used to return window aggregates within a
partition or group.
This is similar to GROUP BY in aggregation, but retains the detail.
Unlike GROUP BY, PARTITION performs ordering as well.
SELECT last_name AS Name
,salary_amount AS Salary
,department_number AS Dept
,COUNT(salary) OVER (PARTITION BY Dept)
FROM Employee
WHERE Department_Number IN (301, 501);

GROUP COUNT, PARTITION, and Null
Counting non-null salaries within a partition works the same as it does on a larger set. Nulls are
still ignored.