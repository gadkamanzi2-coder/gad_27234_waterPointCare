/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 06_FN_GET_FAULT_AGE_DAYS.sql
Purpose      : Calculate elapsed days from report date to resolution,
               or to today when the fault is not yet resolved.
*/
CREATE OR REPLACE FUNCTION FN_GET_FAULT_AGE_DAYS (
    P_FAULT_REPORT_ID IN FAULT_REPORTS.FAULT_REPORT_ID%TYPE
) RETURN NUMBER
IS
    V_REPORT_DATE FAULT_REPORTS.REPORT_DATE%TYPE;
    V_RESOLVED_DATE FAULT_REPORTS.RESOLVED_DATE%TYPE;
BEGIN
    IF P_FAULT_REPORT_ID IS NULL THEN
        RAISE_APPLICATION_ERROR(-20111,'Fault report ID is required.');
    END IF;

    SELECT REPORT_DATE, RESOLVED_DATE
      INTO V_REPORT_DATE, V_RESOLVED_DATE
      FROM FAULT_REPORTS
     WHERE FAULT_REPORT_ID = P_FAULT_REPORT_ID;

    RETURN TRUNC(NVL(V_RESOLVED_DATE, SYSDATE) - V_REPORT_DATE);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20112,'Fault report does not exist.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20113,
                'FN_GET_FAULT_AGE_DAYS failed: ' || SQLERRM);
        END IF;
END FN_GET_FAULT_AGE_DAYS;
/
