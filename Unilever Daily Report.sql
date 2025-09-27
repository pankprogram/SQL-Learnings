----------------Two Queries: First one for Workload wise for CPU and Second for AWT--------------

-------Workload Wise CPU---------------

SELECT 
D.CDATE AS "DATE",
D.CTIME  (FORMAT'99:99:99')  AS "TIME",
SUM (CASE WHEN D.CWORKLOAD IN ('WD-BATCH_LONG_HIGH','WD-BATCH_LONG_LOW','WD-BATCH_MEDIUM','WD-BATCH_SHORT') THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS WDBATCH,
SUM (CASE WHEN D.CWORKLOAD IN  ('WD-BUS-RPT_LONG','WD-BUS-RPT_MEDIUM','WD-BUS-RPT_SHORT') THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS WDREPORTING,
----SUM (CASE WHEN D.CWORKLOAD IN  ('WD-BUS-RPT_ADHOC') THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS WDADHOC, /*Commented on 11Jan2016 by Raj B*/
SUM (CASE WHEN D.CWORKLOAD IN  ('WD-BUS-RPT_ADHOC','WD-BUS-RSRCT-SANDBOX') THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS WDADHOC, /*Changed on 11Jan2016 by Raj B due to change in TASM ruleset on ULC which introduced a new workload WD-BUS-RSRCT-SANDBOX */
SUM (CASE WHEN D.CWORKLOAD IN ('WD-COLLECTSTATS','WD-DBA_SUPPORT')  THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS WDMAINTENANCE,
SUM (CASE WHEN D.CWORKLOAD IN ('WD-CONTAINMENT')  THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS CONTAINMENT,
----SUM (CASE WHEN D.CWORKLOAD IN ('WD-DEFAULT','WD-TACTICAL')  THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS OTHERS, /*Commented on 11Jan2016 by Raj B*/
SUM (CASE WHEN D.CWORKLOAD NOT IN ('WD-BATCH_LONG_HIGH','WD-BATCH_LONG_LOW','WD-BATCH_MEDIUM','WD-BATCH_SHORT','WD-BUS-RPT_LONG','WD-BUS-RPT_MEDIUM','WD-BUS-RPT_SHORT','WD-BUS-RPT_ADHOC','WD-BUS-RSRCT-SANDBOX','WD-COLLECTSTATS','WD-DBA_SUPPORT','WD-CONTAINMENT','WD-DEFAULT','WD-TACTICAL')  THEN 100*CCPU/CMAXCPU ELSE 0 END (DEC(18,2))) AS OTHERS,/*Improved the logic to handle all workloads contributing to OTHERS category instead of the earlier just two workloads, changed on 11Jan2016 by Raj B*/
SUM(100.00*D.CCPU/D.CMAXCPU) (DEC(18,2)) AS USEDCPU,
MAX(100.00*D.CMAXCPU/D.CMAXCPU) (DEC(18,2)) AS MAXCPU
FROM
(
SELECT 
C.THEDATE AS "CDATE",
C.THETIME AS "CTIME",
C.WDNAME AS "CWORKLOAD",
SUM(C.WDCPU) AS "CCPU",
(MAX(C.TOTALCPU)
---*6
) AS "CMAXCPU"
FROM
(
SELECT
THEDATE,
THETIME,
ROWINDEX1,
B.WLCNAME AS WDNAME,
SUM(CENTISECS * NCPUS * 10 )  (DEC(18,0)) AS TOTALCPU,
SUM(CPUTIME) (DEC(18,0)) AS WDCPU
FROM
 DBC.RESSPSVIEW A INNER JOIN
 (
  SEL RULEID AS WLCID,RULENAME AS WLCNAME  FROM TDWM.RULEDEFS
WHERE REMOVEDATE=0
AND  CONFIGID = (SELECT PARAMVALUE FROM TDWM.GLOBALPARAMS
WHERE PARAMNAME = 'CURRENT_CONFIG_ID')
 ) B
 
 ON A.WDID=B.WLCID
 AND A.THEDATE =DATE-1
 AND A.VPRTYPE='AMP'
 GROUP BY 1,2,3,4
 ) C
 GROUP BY 1,2,3
 
 )D 
GROUP BY 1,2
ORDER BY 1,2,3;

----------------AWT Consumption-------------

LOCK ROW ACCESS
SELECT 
THEDATE,
THETIME (FORMAT '99:99:99') ,
---MAX(AVAILABLE+WORKTYPEINUSE00+WORKTYPEINUSE01) 
62 AS AWTTHRESHOLD,
MAX(INUSEMAX) AS AWTCONSUMPTION,
 /*
 If Less than 62, AWTs are not exhausted
 If between 62 and 68,it is likely the unreserved pool of AWTs is used up
 If above 68, this is an indication that internal work types (WorkAbort,
WorkSpawn, WorkControl) are drawing on their reserves.You can assume that you
are out of AWTs at this point. Use the individual work type max in-use columns to
understand which work types are contributing to this condition and to what degree

*/
SUM(FLOWCTLCNT) AS FLOWCTLCOUNT
/*
This is total number of times all the AMPs have gone into flowcontrol in the collectinterval
*/
----MAX(MAILBOXDEPTH) AS MESSAGEQUEUE
/*
MailBoxDepth indicates that there is some waiting in the message
queue for an AWT, if messagequeue is present, system is busy, if it reaches its max i.e 20 , system is screwed
*/

FROM DBC.ResUsageSAWT 
WHERE THEDATE=DATE-1
AND SummaryFlag='N'
GROUP BY 1,2
ORDER BY 1,2;