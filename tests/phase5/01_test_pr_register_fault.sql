/*
========================================================
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 01_test_pr_register_fault.sql
Purpose      : Test successful fault registration and expected
               validation failures. All test DML is rolled back.
========================================================
*/

SET SERVEROUTPUT ON;

-- Confirm the test is running in the project schema and PDB.
SELECT USER AS current_user FROM dual;
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_container
FROM dual;

-- TEST 1: Successful registration.
DECLARE
    V_NEW_FAULT_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
    V_FOUND_COUNT  NUMBER;
BEGIN
    SAVEPOINT BEFORE_REGISTER_FAULT_TEST;

    PR_REGISTER_FAULT(
        P_WATER_POINT_ID    => 'Gicumbisurveys-9E7X58',
        P_FAULT_DESCRIPTION => 'Phase V test: demonstration pump inspection required',
        P_FAULT_CATEGORY    => 'Mechanical',
        P_PRIORITY          => 'High',
        P_REPORTED_BY       => 'Phase V Tester',
        P_CONTACT_INFO      => '0780000099',
        P_FAULT_REPORT_ID   => V_NEW_FAULT_ID
    );

    SELECT COUNT(*)
      INTO V_FOUND_COUNT
      FROM FAULT_REPORTS
     WHERE FAULT_REPORT_ID = V_NEW_FAULT_ID
       AND WATER_POINT_ID = 'Gicumbisurveys-9E7X58'
       AND STATUS = 'OPEN';

    IF V_FOUND_COUNT = 1 THEN
        DBMS_OUTPUT.PUT_LINE('TEST 1 PASSED: Fault row inserted.');
        DBMS_OUTPUT.PUT_LINE('Generated FAULT_REPORT_ID = ' || V_NEW_FAULT_ID);
    ELSE
        RAISE_APPLICATION_ERROR(-20101,
            'TEST 1 FAILED: Inserted fault row was not found.');
    END IF;

    ROLLBACK TO BEFORE_REGISTER_FAULT_TEST;
    DBMS_OUTPUT.PUT_LINE('TEST 1 cleanup: test insert rolled back.');
END;
/

-- TEST 2: Unknown water point must be rejected with ORA-20006.
DECLARE
    V_NEW_FAULT_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
BEGIN
    PR_REGISTER_FAULT(
        P_WATER_POINT_ID    => 'PHASE5-UNKNOWN-WATER-POINT',
        P_FAULT_DESCRIPTION => 'This record must not be inserted',
        P_FAULT_CATEGORY    => 'Mechanical',
        P_PRIORITY          => 'High',
        P_REPORTED_BY       => 'Phase V Tester',
        P_CONTACT_INFO      => '0780000099',
        P_FAULT_REPORT_ID   => V_NEW_FAULT_ID
    );

    RAISE_APPLICATION_ERROR(-20102,
        'TEST 2 FAILED: Unknown water point was accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20006 THEN
            DBMS_OUTPUT.PUT_LINE(
                'TEST 2 PASSED: Unknown water point rejected correctly.');
            DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ELSE
            RAISE;
        END IF;
END;
/

-- TEST 3: Blank fault description must be rejected with ORA-20002.
DECLARE
    V_NEW_FAULT_ID FAULT_REPORTS.FAULT_REPORT_ID%TYPE;
BEGIN
    PR_REGISTER_FAULT(
        P_WATER_POINT_ID    => 'Gicumbisurveys-9E7X58',
        P_FAULT_DESCRIPTION => '   ',
        P_FAULT_CATEGORY    => 'Mechanical',
        P_PRIORITY          => 'High',
        P_REPORTED_BY       => 'Phase V Tester',
        P_CONTACT_INFO      => '0780000099',
        P_FAULT_REPORT_ID   => V_NEW_FAULT_ID
    );

    RAISE_APPLICATION_ERROR(-20103,
        'TEST 3 FAILED: Blank description was accepted.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20002 THEN
            DBMS_OUTPUT.PUT_LINE(
                'TEST 3 PASSED: Blank description rejected correctly.');
            DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ELSE
            RAISE;
        END IF;
END;
/

PROMPT PR_REGISTER_FAULT test script completed.
PROMPT No test records were committed.
