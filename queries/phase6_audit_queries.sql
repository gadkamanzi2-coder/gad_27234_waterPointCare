
/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI
Script       : phase6_audit_queries.sql
Purpose      : Review Phase VI audit records, including denied
               operations, allowed operations, and table activity.
*/

-- 1. Display the latest audit records
SELECT AUDIT_ID,
       USER_NAME,
       EVENT_TIMESTAMP,
       TABLE_NAME,
       OPERATION,
       RESULT,
       MESSAGE
FROM PHASE6_AUDIT_LOG
ORDER BY EVENT_TIMESTAMP DESC;

-- 2. Display all denied operations
SELECT AUDIT_ID,
       USER_NAME,
       EVENT_TIMESTAMP,
       TABLE_NAME,
       OPERATION,
       RESULT,
       MESSAGE
FROM PHASE6_AUDIT_LOG
WHERE RESULT = 'DENIED'
ORDER BY EVENT_TIMESTAMP DESC;

-- 3. Count audit records by table and result
SELECT TABLE_NAME,
       RESULT,
       COUNT(*) AS TOTAL_ATTEMPTS
FROM PHASE6_AUDIT_LOG
GROUP BY TABLE_NAME, RESULT
ORDER BY TABLE_NAME, RESULT;

-- 4. Count operations by type
SELECT OPERATION,
       RESULT,
       COUNT(*) AS TOTAL_ATTEMPTS
FROM PHASE6_AUDIT_LOG
GROUP BY OPERATION, RESULT
ORDER BY OPERATION, RESULT;
