
/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI
Script       : 02_phase6_sql_injection_protection_test.sql
Purpose      : Demonstrate SQL injection protection using bind variables.
               Verify that malicious input is treated as a value,
               not executable SQL code.
*/

SET SERVEROUTPUT ON;

DECLARE
    V_INPUT          VARCHAR2(200);
    V_RECORD_COUNT   NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('======================================');
    DBMS_OUTPUT.PUT_LINE('PHASE VI SQL INJECTION PROTECTION TEST');
    DBMS_OUTPUT.PUT_LINE('======================================');

    -- TEST 1: Normal water point identifier
    V_INPUT := 'Gicumbisurveys-9E7X58';

    EXECUTE IMMEDIATE
        'SELECT COUNT(*) FROM GAD_ADMIN.WATER_POINTS
         WHERE WATER_POINT_ID = :input_value'
    INTO V_RECORD_COUNT
    USING V_INPUT;

    DBMS_OUTPUT.PUT_LINE('TEST 1 - Normal Input');
    DBMS_OUTPUT.PUT_LINE('Input: ' || V_INPUT);
    DBMS_OUTPUT.PUT_LINE('Records found: ' || V_RECORD_COUNT);

    -- TEST 2: Malicious SQL injection input
    V_INPUT := ''' OR ''1''=''1';

    EXECUTE IMMEDIATE
        'SELECT COUNT(*) FROM GAD_ADMIN.WATER_POINTS
         WHERE WATER_POINT_ID = :input_value'
    INTO V_RECORD_COUNT
    USING V_INPUT;

    DBMS_OUTPUT.PUT_LINE(' ');
    DBMS_OUTPUT.PUT_LINE('TEST 2 - SQL Injection Attempt');
    DBMS_OUTPUT.PUT_LINE('Malicious input: ' || V_INPUT);
    DBMS_OUTPUT.PUT_LINE('Records found: ' || V_RECORD_COUNT);

    IF V_RECORD_COUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'RESULT: PASS - Malicious input was treated as data.'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE(
            'RESULT: REVIEW - Unexpected records returned.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('======================================');
END;
/
