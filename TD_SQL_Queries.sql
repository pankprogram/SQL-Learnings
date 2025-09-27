******* CPU Utilization ****

SEL username, statementtype, SUM(ampcputime+parsercputime) AS totalcpu
FROM PDCRINFO.DBQLogTbl_Hst
WHERE logdate ='2013-09-24'
AND EXTRACT (HOUR FROM CollectTimeStamp) BETWEEN 06 AND 12
GROUP BY 1,2
ORDER BY 3 DESC


***** DISK IO ******

SEL username, statementtype, totaliocount, SUM(ampcputime+parsercputime) AS totalcpu
FROM PDCRINFO.DBQLogTbl_Hst
--WHERE CollectTimeStamp BETWEEN '23/8/201309:00:00.00' AND '23/8/201310:00:00.00'
WHERE logdate ='2013-09-24'
AND EXTRACT (HOUR FROM CollectTimeStamp) BETWEEN 06 AND 12
GROUP BY 1,2,3
ORDER BY 4 DESC

*** Workload wise CPU****
sel username,querytext,ampcputime,wdname from  pdcrinfo.dbqlogtbl_hst where logdate between '2015-07-01' and '2015-09-30' and trim(wdname) ='Loads-Other'                    
order by ampcputime desc 


***** AWT Chart ******

SEL username,statementtype, COUNT(sessionid) FROM PDCRINFO.dbqlogtbl_hst
--WHERE username ='DWBATCH'
WHERE collecttimestamp BETWEEN '2013-09-09 00:01:00' AND '2013-09-09 08:59:59'
GROUP BY 1,2;

***** Flow control ******

SEL thetime, MAX(CAST ((awt_total)/62 AS DECIMAL(5,2))*100 (INT)) AS awtpct
FROM PDCRINFO.resusagesawt WHERE thedate ='2013-09-09' AND EXTRACT(HOUR FROM thetime) BETWEEN 3 AND 9
GROUP BY 1
ORDER BY awtpct DESC

-------------------------------------------------------
Query to get system configuration details –

Select
     LogDate        
    ,NodeType          
    ,NodeCPUs        
    ,Nodes          
    ,AMPs           
    ,PEs              
    ,Gateways  
    ,(Nodes * NodeCPUs * 3600) as CPUSec_Hr              
    ,MemSize_GBs        
    ,AMPSPACE_GBs    
    ,(AMPs * AMPSPACE_GBs)/1024  as SystemSpace_TBs  
    ,NodeAMPs        
    ,NodePEs         
From
(Select         
     LogDate        
    ,NodeType          
    ,NCPU as NodeCPUs        
    ,Count(DIstinct(dt.NodeID)) as Nodes          
    ,MAX(dt.AMPs) * Nodes  as AMPs           
    ,MAX(dt.PEs) * Nodes as PEs              
    ,MAX(dt.GTW) * Nodes as Gateways             
    ,MAX(MemSize) /1024         as MemSize_GBs        
    ,MAX(AMPSize)  /1073741824  as AMPSPACE_GBs    
    ,MAX(dt.AMPs) as NodeAMPs        
    ,MAX(dt.PEs)  as NodePEs     
FROM        
(Select         
     PMA.LogDate        
    ,NodeID        
    ,Case WHEN AMPS > 0 THEN Model ELSE Model || 'No_AMP' END  as NodeType 
    ,NCPU    
    ,AMPs 
    ,PEs
    ,GTW
    ,MemSize        
    ,Case WHEN AMPS > 0 THEN MaxPerm_ ELSE 0 END  as AMPSize
FROM      
  (SELECT        
     Distinct(NodeID) as NodeId  
    ,Nodetype         as Model   
    ,NCPUs            as NCPU    
    ,VPROC1           as AMPs 
    ,VPROC2           as PEs
    ,VPROC3           as GTW
    ,MemSize          as MemSize 
    ,thedate          as Logdate
  From DBC.ResUsageSPMA  
  Where Logdate =  date  ) PMA
INNER JOIN             
 ( SELECT 
     Date as Logdate        
     ,VPROC        
    ,SUM(CURRENTPERM) AS CurrentPerm        
    ,SUM(PEAKPERM)    AS PeakPerm        
    ,SUM(MAXPERM)     AS MaxPerm_        
    ,(AVG(a.CURRENTPERM)/NULLIFZERO(MAX(a.CURRENTPERM))) * 100  AS CurrentPermSkew        
    ,(SUM(CURRENTPERM)/NULLIFZERO(SUM(MAXPERM ))) * 100          AS PermPctUsed        
 FROM DBC.DISKSPACE  a        
 WHERE   a.maxPERM > 0        
 GROUP BY 1,2  ) DS  
 ON PMA.Logdate = DS.Logdate 
 Group by 1,2,3,4,5,6,7,8,9   ) dt 
    Group by 1,2,3   ) dt1        
 ;
----------------------------------------------

SHOW STATISTICS VALUES COLUMN  (Std_Fiscal_Period_Week_Name) ON Master_Core.FISCAL_CALENDAR
 COLLECT STATISTICS COLUMN ((fiscal_year * 100 )+fiscal_quarter) AS ST_190717434164_3_fiscal_week ON
    SALESFIN_ENT_APP.fiscal_week;

COLLECT STATISTICS USING MAXVALUELENGTH 50 COLUMN ( P_NAME ) ON CAB.product; 

collect stats USING maxintervals 400 COLUMN  (Route_Mkt_CLvl_5_Cd) ON SALESFIN_ENT_APP.map_back_geo_x

collect stats USING MAXVALUELENGTH 400   and maxintervals 400 COLUMN  (Lang_Cd,Ref_Type_Cd,Source_Id,ETL_Action_Cd,Ref_Cd) ON  Master_CORE.REFERENCE_TYPE

collect stats column(TRANSLATE((Mkt_Route_Cd )USING LATIN_TO_UNICODE)(VARCHAR(3), CHARACTER SET UNICODE, NOTCASESPECIFIC)) Mkt_Route_Cd_exp on GRID_APP.agg_sfin_booking_weekly; 
