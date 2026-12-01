/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 07_FN_GET_REPAIR_DURATION.sql
Purpose      : Return elapsed repair days. Returns NULL until the
               repair has both a start date and completion date.
*/
CREATE OR REPLACE FUNCTION FN_GET_REPAIR_DURATION (
    P_REPAIR_JOB_ID IN REPAIR_JOBS.REPAIR_JOB_ID%TYPE
) RETURN NUMBER
IS
    V_START_DATE REPAIR_JOBS.START_DATE%TYPE;
    V_COMPLETION_DATE REPAIR_JOBS.COMPLETION_DATE%TYPE;
BEGIN
    IF P_REPAIR_JOB_ID IS NULL THEN
        RAISE_APPLICATION_ERROR(-20121,'Repair job ID is required.');
    END IF;

    SELECT START_DATE, COMPLETION_DATE
      INTO V_START_DATE, V_COMPLETION_DATE
      FROM REPAIR_JOBS
     WHERE REPAIR_JOB_ID = P_REPAIR_JOB_ID;

    IF V_START_DATE IS NULL OR V_COMPLETION_DATE IS NULL THEN
        RETURN NULL;
    END IF;

    IF V_COMPLETION_DATE < V_START_DATE THEN
        RAISE_APPLICATION_ERROR(-20122,'Completion date cannot be earlier than start date.');
    END IF;

    RETURN ROUND(V_COMPLETION_DATE - V_START_DATE, 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20123,'Repair job does not exist.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20124,
                'FN_GET_REPAIR_DURATION failed: ' || SQLERRM);
        END IF;
END FN_GET_REPAIR_DURATION;
/
