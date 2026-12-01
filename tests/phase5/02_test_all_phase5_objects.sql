/*
========================================================
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 02_test_all_phase5_objects.sql
Purpose      : Integrated normal-path tests for the four procedures,
               four functions and package. Test DML is rolled back.
========================================================
*/
SET SERVEROUTPUT ON;

PROMPT === Confirm schema and PDB ===
SELECT USER AS CURRENT_USER FROM DUAL;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS CURRENT_PDB FROM DUAL;

DECLARE
    V_WATER_POINT_ID WATER_POINTS.WATER_POINT_ID%TYPE;
    V_FAULT_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
    V_TEAM_ID MAINTENANCE_TEAMS.TEAM_ID%TYPE;
    V_PART_ID SPARE_PARTS.PART_ID%TYPE;
    V_REPAIR_ID REPAIR_JOBS.REPAIR_JOB_ID%TYPE;
    V_USAGE_ID REPAIR_PART_USAGE.REPAIR_PART_USAGE_ID%TYPE;
    V_AUDIT_ID STATUS_AUDIT_LOG.AUDIT_ID%TYPE;
    V_STOCK_LEFT SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
    V_STATUS FAULT_REPORTS.STATUS%TYPE := 'IN_PROGRESS';
    V_ROWS PLS_INTEGER;
    V_DURATION NUMBER;
BEGIN
    SAVEPOINT SP_PHASE5_INTEGRATED_TEST;

    -- Resolve valid existing master records; do not assume identity values.
    SELECT WATER_POINT_ID
      INTO V_WATER_POINT_ID
      FROM (SELECT WATER_POINT_ID FROM WATER_POINTS ORDER BY WATER_POINT_ID)
     WHERE ROWNUM = 1;

    SELECT TEAM_ID INTO V_TEAM_ID
      FROM (SELECT TEAM_ID FROM MAINTENANCE_TEAMS
             WHERE TEAM_STATUS = 'ACTIVE' ORDER BY TEAM_ID)
     WHERE ROWNUM = 1;

    SELECT PART_ID INTO V_PART_ID
      FROM (SELECT PART_ID FROM SPARE_PARTS
             WHERE PART_STATUS = 'AVAILABLE'
               AND QUANTITY_IN_STOCK > 0 ORDER BY PART_ID)
     WHERE ROWNUM = 1;

    -- Function checks.
    IF FN_WATER_POINT_EXISTS(V_WATER_POINT_ID) <> 1 THEN
        RAISE_APPLICATION_ERROR(-20901,'Water-point lookup function failed.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: FN_WATER_POINT_EXISTS');

    -- Procedure 1: register fault.
    PR_REGISTER_FAULT(
        V_WATER_POINT_ID,
        'Phase V integrated test fault - rollback expected',
        'Mechanical',
        'Medium',
        'Phase V Test',
        '0780000000',
        V_FAULT_ID
    );
    DBMS_OUTPUT.PUT_LINE('PASS: PR_REGISTER_FAULT, ID=' || V_FAULT_ID);

    IF FN_GET_FAULT_AGE_DAYS(V_FAULT_ID) < 0 THEN
        RAISE_APPLICATION_ERROR(-20902,'Fault age calculation returned a negative value.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: FN_GET_FAULT_AGE_DAYS');

    -- Procedure 2: assign a repair job to an active team.
    PR_ASSIGN_REPAIR_JOB(
        V_FAULT_ID,
        V_TEAM_ID,
        'Phase V Test Technician',
        'Integrated test repair job',
        V_REPAIR_ID
    );
    DBMS_OUTPUT.PUT_LINE('PASS: PR_ASSIGN_REPAIR_JOB, ID=' || V_REPAIR_ID);

    -- Function 3: incomplete repair has no completed duration yet.
    V_DURATION := FN_GET_REPAIR_DURATION(V_REPAIR_ID);
    IF V_DURATION IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20903,'Incomplete repair should return NULL duration.');
    END IF;

    UPDATE REPAIR_JOBS
       SET START_DATE = TRUNC(SYSDATE) - 2,
           COMPLETION_DATE = TRUNC(SYSDATE) - 1
     WHERE REPAIR_JOB_ID = V_REPAIR_ID;

    V_DURATION := FN_GET_REPAIR_DURATION(V_REPAIR_ID);
    IF V_DURATION <> 1 THEN
        RAISE_APPLICATION_ERROR(-20906,'Completed repair duration calculation failed.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: FN_GET_REPAIR_DURATION for incomplete and completed jobs');

    -- Function 4: enough stock is available for one unit.
    IF FN_IS_PART_STOCK_AVAILABLE(V_PART_ID,1) <> 1 THEN
        RAISE_APPLICATION_ERROR(-20904,'Stock validation function failed.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: FN_IS_PART_STOCK_AVAILABLE');

    -- Procedure 3: record part use and decrement stock.
    PR_RECORD_PART_USAGE(
        V_REPAIR_ID,
        V_PART_ID,
        1,
        'Integrated test part usage',
        V_USAGE_ID,
        V_STOCK_LEFT
    );
    DBMS_OUTPUT.PUT_LINE('PASS: PR_RECORD_PART_USAGE, usage ID=' || V_USAGE_ID);

    -- Duplicate usage for the same job/part must be rejected.
    BEGIN
        PR_RECORD_PART_USAGE(
            V_REPAIR_ID, V_PART_ID, 1, 'Duplicate usage must fail',
            V_USAGE_ID, V_STOCK_LEFT
        );
        RAISE_APPLICATION_ERROR(-20907,'Duplicate part usage was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20046 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: duplicate part usage rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    -- Procedure 4: change fault from ASSIGNED to IN_PROGRESS and audit it.
    PR_UPDATE_FAULT_STATUS(
        V_FAULT_ID,
        V_STATUS,
        'PHASE5_TEST',
        'Integrated test status transition',
        V_AUDIT_ID
    );
    DBMS_OUTPUT.PUT_LINE('PASS: PR_UPDATE_FAULT_STATUS, audit ID=' || V_AUDIT_ID);

    -- Package public function and bulk cursor procedure.
    IF PKG_WATERPOINT_OPERATIONS.FN_ACTIVE_TEAM_COUNT < 1 THEN
        RAISE_APPLICATION_ERROR(-20905,'Package active-team count is unexpected.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: PKG_WATERPOINT_OPERATIONS.FN_ACTIVE_TEAM_COUNT');

    PKG_WATERPOINT_OPERATIONS.PR_REFRESH_PART_AVAILABILITY(V_ROWS);
    DBMS_OUTPUT.PUT_LINE('PASS: package BULK COLLECT/FORALL, rows=' || V_ROWS);

    ROLLBACK TO SP_PHASE5_INTEGRATED_TEST;
    DBMS_OUTPUT.PUT_LINE('PASS: all integrated test changes rolled back to savepoint.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO SP_PHASE5_INTEGRATED_TEST;
        DBMS_OUTPUT.PUT_LINE('INTEGRATED TEST FAILED: ' || SQLERRM);
        RAISE;
END;
/

PROMPT === Invalid-input checks ===
DECLARE
    V_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
    V_PART_ID SPARE_PARTS.PART_ID%TYPE;
BEGIN
    SELECT PART_ID INTO V_PART_ID
      FROM (SELECT PART_ID FROM SPARE_PARTS ORDER BY PART_ID)
     WHERE ROWNUM = 1;

    BEGIN
        PR_REGISTER_FAULT(
            'PHASE5-INVALID-WATERPOINT',
            'Invalid point test',
            'Mechanical',
            'High',
            'Tester',
            '0780000000',
            V_ID
        );
        RAISE_APPLICATION_ERROR(-20911,'Expected unknown water point rejection.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20006 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: invalid water point rejected.');
            ELSE
                RAISE;
            END IF;
    END;

    BEGIN
        IF FN_IS_PART_STOCK_AVAILABLE(V_PART_ID,0) = 0 THEN
            NULL;
        END IF;
        RAISE_APPLICATION_ERROR(-20912,'Expected zero quantity rejection.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20132 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: non-positive stock request rejected.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/

PROMPT Integrated Phase V tests completed. Review DBMS_OUTPUT and SQL errors.
