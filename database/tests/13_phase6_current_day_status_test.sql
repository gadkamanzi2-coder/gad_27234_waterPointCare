/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : Phase VI
Script       : 13_phase6_current_day_status_test.sql
Purpose      : Verify whether the current date is classified as a weekday,
               weekend or public holiday.
*/

SELECT TRUNC(SYSDATE) AS TEST_DATE,
       FN_CHECK_DML_DAY(TRUNC(SYSDATE)) AS DAY_STATUS
FROM DUAL;
