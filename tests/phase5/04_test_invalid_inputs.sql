/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 04_test_invalid_inputs.sql
Purpose      : Verify user-defined validation errors for all standalone
               procedures and functions. No DML should be committed.
*/
SET SERVEROUTPUT ON;

DECLARE
    V_FAULT_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
    V_REPAIR_ID REPAIR_JOBS.REPAIR_JOB_ID%TYPE;
    V_AUDIT_ID STATUS_AUDIT_LOG.AUDIT_ID%TYPE;
    V_USAGE_ID REPAIR_PART_USAGE.REPAIR_PART_USAGE_ID%TYPE;
    V_STOCK SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
    V_STATUS FAULT_REPORTS.STATUS%TYPE := 'NOT_A_STATUS';
    V_RESULT NUMBER;
BEGIN
    -- PR_REGISTER_FAULT: required description.
    BEGIN
        PR_REGISTER_FAULT(
            'Gicumbisurveys-9E7X58', ' ', 'Mechanical', 'High',
            'Tester', '0780000000', V_FAULT_ID
        );
        RAISE_APPLICATION_ERROR(-20921,'PR_REGISTER_FAULT accepted a blank description.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20002 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: PR_REGISTER_FAULT rejects blank description.');
            ELSE
                RAISE;
            END IF;
    END;

    -- PR_ASSIGN_REPAIR_JOB: missing identifiers.
    BEGIN
        PR_ASSIGN_REPAIR_JOB(NULL,NULL,'Tester','Test repair',V_REPAIR_ID);
        RAISE_APPLICATION_ERROR(-20922,'PR_ASSIGN_REPAIR_JOB accepted missing IDs.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20021 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: PR_ASSIGN_REPAIR_JOB rejects missing IDs.');
            ELSE
                RAISE;
            END IF;
    END;

    -- PR_UPDATE_FAULT_STATUS: missing fault ID.
    BEGIN
        PR_UPDATE_FAULT_STATUS(NULL,V_STATUS,'Tester','Invalid test',V_AUDIT_ID);
        RAISE_APPLICATION_ERROR(-20923,'PR_UPDATE_FAULT_STATUS accepted a missing ID.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20031 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: PR_UPDATE_FAULT_STATUS rejects missing ID.');
            ELSE
                RAISE;
            END IF;
    END;

    -- PR_RECORD_PART_USAGE: missing IDs.
    BEGIN
        PR_RECORD_PART_USAGE(NULL,NULL,1,'Invalid test',V_USAGE_ID,V_STOCK);
        RAISE_APPLICATION_ERROR(-20924,'PR_RECORD_PART_USAGE accepted missing IDs.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20041 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: PR_RECORD_PART_USAGE rejects missing IDs.');
            ELSE
                RAISE;
            END IF;
    END;

    -- FN_WATER_POINT_EXISTS: NULL key.
    BEGIN
        V_RESULT := FN_WATER_POINT_EXISTS(NULL);
        RAISE_APPLICATION_ERROR(-20925,'FN_WATER_POINT_EXISTS accepted NULL.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20101 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: FN_WATER_POINT_EXISTS rejects NULL.');
            ELSE
                RAISE;
            END IF;
    END;

    -- FN_GET_FAULT_AGE_DAYS: unknown key.
    BEGIN
        V_RESULT := FN_GET_FAULT_AGE_DAYS(-999999);
        RAISE_APPLICATION_ERROR(-20926,'FN_GET_FAULT_AGE_DAYS accepted unknown ID.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20112 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: FN_GET_FAULT_AGE_DAYS rejects unknown ID.');
            ELSE
                RAISE;
            END IF;
    END;

    -- FN_GET_REPAIR_DURATION: unknown key.
    BEGIN
        V_RESULT := FN_GET_REPAIR_DURATION(-999999);
        RAISE_APPLICATION_ERROR(-20927,'FN_GET_REPAIR_DURATION accepted unknown ID.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20123 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: FN_GET_REPAIR_DURATION rejects unknown ID.');
            ELSE
                RAISE;
            END IF;
    END;

    -- FN_IS_PART_STOCK_AVAILABLE: NULL part key.
    BEGIN
        V_RESULT := FN_IS_PART_STOCK_AVAILABLE(NULL,1);
        RAISE_APPLICATION_ERROR(-20928,'FN_IS_PART_STOCK_AVAILABLE accepted NULL ID.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20131 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: FN_IS_PART_STOCK_AVAILABLE rejects NULL part ID.');
            ELSE
                RAISE;
            END IF;
    END;
END;
/

PROMPT Invalid-input tests completed. Every PASS line confirms the expected application error.
