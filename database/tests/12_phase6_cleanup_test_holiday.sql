/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI - Advanced Programming and Auditing
Script       : 12_phase6_cleanup_test_holiday.sql
Purpose      : Remove the temporary holiday test record.
*/

DELETE FROM HOLIDAYS
WHERE HOLIDAY_NAME = 'Phase VI Test Holiday'
  AND HOLIDAY_DATE = DATE '2026-12-07';

COMMIT;

SELECT COUNT(*) AS REMAINING_TEST_RECORDS
FROM HOLIDAYS
WHERE HOLIDAY_NAME = 'Phase VI Test Holiday';
