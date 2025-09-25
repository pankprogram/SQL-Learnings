CSV values in a column split in rows 
==========================================


create view othercast_Movie as 
SEL count(*) CNT,othercast FROM
(SELECT *
FROM TABLE(REGEXP_SPLIT_TO_TABLE
(movies.moviename,movies.othercast,',','c')
RETURNS (MovieName VARCHAR(300) CHARACTER SET UNICODE,
castindex INTEGER,
OtherCast varchar(300) CHARACTER SET UNICODE)) AS t1
)  A GROUP BY OtherCast;

Replace a string
===================
SELECT REGEXP_REPLACE('Santa says ho ho ho', 'ho', 'HO!', 1, 2, 'c') as mystr2;

SELECT othercast, TRIM(REGEXP_REPLACE(othercast,' ','',1,1,'i'))
AS new_first,length(new_first) FROM othercast_movies 
where othercast like ' %'
ORDER BY 1,2;

Other common Queries
============================================================================================
update othercast_movies set othercast='Brahmanandam'
where othercast like 'Brhmanandam%'

sel * from othercast_movies order by 1 desc

del othercast_movies where CNT=32 and othercast is null

create multiset table  othercast_movies1  as  (
select sum(cnt) CNT,othercast from othercast_movies group by othercast) with data

drop table othercast_movies

rename table othercast_movies1 to othercast_movies


select heroin,sum(CNT) from
(select heroin,count(*) CNT from movies group by heroin 
UNION ALL
select heroin2,count(*) CNT from movies group by heroin2
UNION ALL
select othercast,cnt from othercast_Movies 
) A
group by Heroin
Order by 2 DESC

===============================================
D:\Users\pankaj\Downloads\_8.Teradata.Learnings\TDFact-130911_modifiedforuse1>bteq

 Teradata BTEQ 15.00.00.00 for WIN32. PID: 6080
 Copyright 1984-2014, Teradata Corporation. ALL RIGHTS RESERVED.
 Enter your logon or BTEQ command:
.RUN FILE = <path of the file>

D:\Users\pankaj\Downloads\_8.Teradata.Learnings\TDFact-130911_modifiedforuse1>bteq < 06ld_tables_tt.btq >28Jan24_log1.log
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Warning: Out of data.
 *** Failure 3807 Object 'CUSTOMER_SERVICE.Employee' does not exist.
                Statement# 1, Info =0

 *** Warning: Repeat is cancelled.
 *** Warning: EOF on INPUT stream.

D:\Users\pankaj\Downloads\_8.Teradata.Learnings\TDFact-130911_modifiedforuse1>bteq < 06ld_tables_tt.btq >28Jan24_log2.log
 *** Warning: Out of data.
 *** Warning: EOF on INPUT stream.
 
 ===============================================
 
