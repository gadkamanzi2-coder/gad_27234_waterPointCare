/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 08_FN_IS_PART_STOCK_AVAILABLE.sql
Purpose      : Return 1 when a part exists, is AVAILABLE and has
               enough stock; otherwise return 0.
*/
CREATE OR REPLACE FUNCTION FN_IS_PART_STOCK_AVAILABLE (
    P_PART_ID IN SPARE_PARTS.PART_ID%TYPE,
    P_REQUIRED_QUANTITY IN NUMBER
) RETURN NUMBER
IS
    V_STOCK SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
    V_STATUS SPARE_PARTS.PART_STATUS%TYPE;
BEGIN
    IF P_PART_ID IS NULL THEN
        RAISE_APPLICATION_ERROR(-20131,'Part ID is required.');
    END IF;
    IF P_REQUIRED_QUANTITY IS NULL OR P_REQUIRED_QUANTITY <= 0 THEN
        RAISE_APPLICATION_ERROR(-20132,'Required quantity must be greater than zero.');
    END IF;

    SELECT QUANTITY_IN_STOCK, PART_STATUS
      INTO V_STOCK, V_STATUS
      FROM SPARE_PARTS
     WHERE PART_ID = P_PART_ID;

    RETURN CASE
        WHEN V_STATUS = 'AVAILABLE' AND V_STOCK >= P_REQUIRED_QUANTITY THEN 1
        ELSE 0
    END;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20133,'Spare part does not exist.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20134,
                'FN_IS_PART_STOCK_AVAILABLE failed: ' || SQLERRM);
        END IF;
END FN_IS_PART_STOCK_AVAILABLE;
/
