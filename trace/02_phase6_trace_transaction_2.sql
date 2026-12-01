
/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI
Script       : 02_phase6_trace_transaction_2.sql
Purpose      : Trace a read-only join and aggregation transaction
               for performance comparison using TKPROF.
*/


ALTER SESSION SET TRACEFILE_IDENTIFIER = 'P6_TXN2_FIX';


ALTER SESSION SET SQL_TRACE = TRUE;

-
SELECT A.LEVEL_OF_SERVICE,
       COUNT(DISTINCT WP.WATER_POINT_ID) AS TOTAL_WATER_POINTS,
       COUNT(A.ASSESSMENT_ID) AS TOTAL_ASSESSMENTS
FROM GAD_ADMIN.WATER_POINTS WP
INNER JOIN GAD_ADMIN.WATER_POINT_ASSESSMENTS A
        ON WP.WATER_POINT_ID = A.WATER_POINT_ID
GROUP BY A.LEVEL_OF_SERVICE
ORDER BY A.LEVEL_OF_SERVICE;

ALTER SESSION SET SQL_TRACE = FALSE;


SELECT VALUE AS TRACE_FILE_LOCATION
FROM V$DIAG_INFO
WHERE NAME = 'Default Trace File';
