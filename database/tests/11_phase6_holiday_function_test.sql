/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI - Advanced Programming and Auditing
Script       : 11_phase6_holiday_function_test.sql
Purpose      : Test weekday, weekend and registered holiday detection.
*/

-- Test current date.
SELECT TRUNC(SYSDATE) AS TEST_DATE,
       TO_CHAR(SYSDATE, 'DAY') AS DAY_NAME,
       FN_CHECK_DML_DAY(TRUNC(SYSDATE)) AS RESULT
FROM DUAL;

-- Test Saturday and Sunday.
SELECT DATE '2026-12-05' AS TEST_DATE,
       FN_CHECK_DML_DAY(DATE '2026-12-05') AS RESULT
FROM DUAL;

SELECT DATE '2026-12-06' AS TEST_DATE,
       FN_CHECK_DML_DAY(DATE '2026-12-06') AS RESULT
FROM DUAL;

-- Insert a temporary holiday to test holiday precedence.
INSERT INTO HOLIDAYS (HOLIDAY_DATE, HOLIDAY_NAME, DESCRIPTION)
VALUES (
    DATE '2026-12-07',
    'Phase VI Test Holiday',
    'Temporary record for testing FN_CHECK_DML_DAY'
);
COMMIT;

SELECT HOLIDAY_DATE, HOLIDAY_NAME
FROM HOLIDAYS
WHERE HOLIDAY_DATE = DATE '2026-12-07';

SELECT DATE '2026-12-07' AS TEST_DATE,
       FN_CHECK_DML_DAY(DATE '2026-12-07') AS RESULT
FROM DUAL;
