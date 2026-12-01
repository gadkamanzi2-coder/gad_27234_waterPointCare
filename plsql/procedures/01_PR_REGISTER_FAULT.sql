/*
========================================================
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : PR_REGISTER_FAULT.sql
Purpose      : Register a fault report for an existing water point.
               Validate required input and return the generated
               FAULT_REPORT_ID to the calling program.
========================================================

TRANSACTION NOTE:
This procedure does not COMMIT. The calling program controls
COMMIT or ROLLBACK so that this operation can participate in
a larger transaction.
*/

CREATE OR REPLACE PROCEDURE PR_REGISTER_FAULT (
    P_WATER_POINT_ID    IN  WATER_POINTS.WATER_POINT_ID%TYPE,
    P_FAULT_DESCRIPTION IN  FAULT_REPORTS.FAULT_DESCRIPTION%TYPE,
    P_FAULT_CATEGORY    IN  FAULT_REPORTS.FAULT_CATEGORY%TYPE,
    P_PRIORITY          IN  FAULT_REPORTS.PRIORITY%TYPE,
    P_REPORTED_BY       IN  FAULT_REPORTS.REPORTED_BY%TYPE,
    P_CONTACT_INFO      IN  FAULT_REPORTS.CONTACT_INFORMATION%TYPE,
    P_FAULT_REPORT_ID   OUT FAULT_REPORTS.FAULT_REPORT_ID%TYPE
)
IS
    V_EXISTING_WATER_POINT WATER_POINTS.WATER_POINT_ID%TYPE;
    V_PRIORITY             FAULT_REPORTS.PRIORITY%TYPE;
BEGIN
    -- 1. Validate required input values.
    IF P_WATER_POINT_ID IS NULL
       OR TRIM(P_WATER_POINT_ID) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Water point ID is required.');
    END IF;

    IF P_FAULT_DESCRIPTION IS NULL
       OR TRIM(P_FAULT_DESCRIPTION) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Fault description is required.');
    END IF;

    IF P_FAULT_CATEGORY IS NULL
       OR TRIM(P_FAULT_CATEGORY) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20003,
            'Fault category is required.');
    END IF;

    IF P_PRIORITY IS NULL OR TRIM(P_PRIORITY) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20004,
            'Fault priority is required.');
    END IF;

    -- 2. Normalize priority to match the Phase IV CHECK constraint.
    V_PRIORITY := INITCAP(TRIM(P_PRIORITY));

    IF V_PRIORITY NOT IN ('Low', 'Medium', 'High', 'Critical') THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Invalid priority. Use Low, Medium, High, or Critical.');
    END IF;

    -- 3. Confirm that the water point exists.
    -- NO_DATA_FOUND is handled by the procedure-level exception section.
    SELECT WATER_POINT_ID
      INTO V_EXISTING_WATER_POINT
      FROM WATER_POINTS
     WHERE WATER_POINT_ID = TRIM(P_WATER_POINT_ID);

    -- 4. Insert the new fault report and return its generated ID.
    INSERT INTO FAULT_REPORTS (
        WATER_POINT_ID,
        REPORT_DATE,
        FAULT_DESCRIPTION,
        FAULT_CATEGORY,
        PRIORITY,
        STATUS,
        REPORTED_BY,
        CONTACT_INFORMATION
    )
    VALUES (
        V_EXISTING_WATER_POINT,
        SYSDATE,
        TRIM(P_FAULT_DESCRIPTION),
        TRIM(P_FAULT_CATEGORY),
        V_PRIORITY,
        'OPEN',
        TRIM(P_REPORTED_BY),
        TRIM(P_CONTACT_INFO)
    )
    RETURNING FAULT_REPORT_ID INTO P_FAULT_REPORT_ID;

    DBMS_OUTPUT.PUT_LINE(
        'Fault report registered successfully. Fault Report ID: '
        || P_FAULT_REPORT_ID
    );

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20006,
            'Cannot register fault: water point ID does not exist.');

    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20007,
            'Fault report could not be registered because a unique value already exists.');

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20008,
            'Invalid value or value length. Check the supplied input.');

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20009,
                'PR_REGISTER_FAULT failed: ' || SQLERRM);
        END IF;
END PR_REGISTER_FAULT;
/
