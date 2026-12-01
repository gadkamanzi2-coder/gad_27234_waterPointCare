/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 05_test_transaction_control.sql
Purpose      : Demonstrate SAVEPOINT, ROLLBACK TO SAVEPOINT,
               COMMIT and full ROLLBACK without retaining data changes.
*/
SET SERVEROUTPUT ON;

DECLARE
    V_PART_ID SPARE_PARTS.PART_ID%TYPE;
    V_ORIGINAL_STOCK SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
    V_CHECK_STOCK SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
BEGIN
    SELECT PART_ID, QUANTITY_IN_STOCK
      INTO V_PART_ID, V_ORIGINAL_STOCK
      FROM (
          SELECT PART_ID, QUANTITY_IN_STOCK
            FROM SPARE_PARTS
           ORDER BY PART_ID
      )
     WHERE ROWNUM = 1
       FOR UPDATE;

    -- SAVEPOINT and ROLLBACK TO SAVEPOINT.
    SAVEPOINT SP_TXN_DEMO;
    UPDATE SPARE_PARTS
       SET QUANTITY_IN_STOCK = QUANTITY_IN_STOCK + 1
     WHERE PART_ID = V_PART_ID;

    ROLLBACK TO SP_TXN_DEMO;

    SELECT QUANTITY_IN_STOCK
      INTO V_CHECK_STOCK
      FROM SPARE_PARTS
     WHERE PART_ID = V_PART_ID;

    IF V_CHECK_STOCK <> V_ORIGINAL_STOCK THEN
        RAISE_APPLICATION_ERROR(-20301,'ROLLBACK TO SAVEPOINT did not restore stock.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: ROLLBACK TO SAVEPOINT restored original stock.');

    -- COMMIT the transaction after its temporary change has been rolled back.
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('PASS: COMMIT completed with no net stock change.');

    -- Demonstrate full ROLLBACK.
    UPDATE SPARE_PARTS
       SET QUANTITY_IN_STOCK = QUANTITY_IN_STOCK + 1
     WHERE PART_ID = V_PART_ID;

    ROLLBACK;

    SELECT QUANTITY_IN_STOCK
      INTO V_CHECK_STOCK
      FROM SPARE_PARTS
     WHERE PART_ID = V_PART_ID;

    IF V_CHECK_STOCK <> V_ORIGINAL_STOCK THEN
        RAISE_APPLICATION_ERROR(-20302,'Full ROLLBACK did not restore stock.');
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: full ROLLBACK restored original stock.');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20303,'No spare-part row is available for transaction test.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

PROMPT Transaction control demonstration completed.
