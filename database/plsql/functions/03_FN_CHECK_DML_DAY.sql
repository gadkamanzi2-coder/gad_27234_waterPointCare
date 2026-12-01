/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI - Advanced Programming and Auditing
Script       : 03_FN_CHECK_DML_DAY.sql
Purpose      : Identify weekdays, weekends and public holidays.
*/

CREATE OR REPLACE FUNCTION FN_CHECK_DML_DAY (
    P_CHECK_DATE IN DATE DEFAULT TRUNC(SYSDATE)
)
RETURN VARCHAR2
IS
    V_HOLIDAY_COUNT NUMBER;
    V_DAY_NAME VARCHAR2(3);
BEGIN
    IF P_CHECK_DATE IS NULL THEN
        RAISE_APPLICATION_ERROR(-20061, 'Date cannot be NULL.');
    END IF;

    SELECT COUNT(*)
    INTO V_HOLIDAY_COUNT
    FROM HOLIDAYS
    WHERE HOLIDAY_DATE >= TRUNC(P_CHECK_DATE)
      AND HOLIDAY_DATE < TRUNC(P_CHECK_DATE) + 1;

    IF V_HOLIDAY_COUNT > 0 THEN
        RETURN 'HOLIDAY';
    END IF;

    V_DAY_NAME := TO_CHAR(
        P_CHECK_DATE,
        'DY',
        'NLS_DATE_LANGUAGE=ENGLISH'
    );

    IF V_DAY_NAME IN ('SAT', 'SUN') THEN
        RETURN 'WEEKEND';
    ELSE
        RETURN 'WEEKDAY';
    END IF;
END FN_CHECK_DML_DAY;
/
