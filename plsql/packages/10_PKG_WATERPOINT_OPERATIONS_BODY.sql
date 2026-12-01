/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 10_PKG_WATERPOINT_OPERATIONS_BODY.sql
Purpose      : Package implementation. Includes private helper,
               explicit cursor, BULK COLLECT and FORALL processing.
*/
CREATE OR REPLACE PACKAGE BODY PKG_WATERPOINT_OPERATIONS AS

    -- Private helper: determine the correct availability label.
    FUNCTION F_PART_STATUS (
        P_STOCK IN SPARE_PARTS.QUANTITY_IN_STOCK%TYPE
    ) RETURN SPARE_PARTS.PART_STATUS%TYPE
    IS
    BEGIN
        IF P_STOCK <= 0 THEN
            RETURN 'UNAVAILABLE';
        ELSE
            RETURN 'AVAILABLE';
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20201,'Private F_PART_STATUS failed: ' || SQLERRM);
    END F_PART_STATUS;

    PROCEDURE PR_REFRESH_PART_AVAILABILITY (
        O_ROWS_PROCESSED OUT PLS_INTEGER
    )
    IS
        CURSOR C_PARTS IS
            SELECT PART_ID, QUANTITY_IN_STOCK
              FROM SPARE_PARTS
             ORDER BY PART_ID;

        TYPE T_PART_ID_TAB IS TABLE OF SPARE_PARTS.PART_ID%TYPE;
        TYPE T_STOCK_TAB IS TABLE OF SPARE_PARTS.QUANTITY_IN_STOCK%TYPE;
        TYPE T_STATUS_TAB IS TABLE OF SPARE_PARTS.PART_STATUS%TYPE;

        V_PART_IDS T_PART_ID_TAB;
        V_STOCKS T_STOCK_TAB;
        V_STATUSES T_STATUS_TAB;
    BEGIN
        O_ROWS_PROCESSED := 0;

        OPEN C_PARTS;
        LOOP
            FETCH C_PARTS BULK COLLECT
                INTO V_PART_IDS, V_STOCKS
                LIMIT 100;

            EXIT WHEN V_PART_IDS.COUNT = 0;

            -- The fetched status collection is derived from stock in bulk.
            V_STATUSES := T_STATUS_TAB();
            V_STATUSES.EXTEND(V_PART_IDS.COUNT);
            FOR I IN 1 .. V_PART_IDS.COUNT LOOP
                V_STATUSES(I) := F_PART_STATUS(V_STOCKS(I));
            END LOOP;

            FORALL I IN 1 .. V_PART_IDS.COUNT
                UPDATE SPARE_PARTS
                   SET PART_STATUS = V_STATUSES(I)
                 WHERE PART_ID = V_PART_IDS(I);

            O_ROWS_PROCESSED := O_ROWS_PROCESSED + SQL%ROWCOUNT;
        END LOOP;
        CLOSE C_PARTS;

        DBMS_OUTPUT.PUT_LINE('Part availability refreshed for ' || O_ROWS_PROCESSED || ' rows.');
    EXCEPTION
        WHEN OTHERS THEN
            IF C_PARTS%ISOPEN THEN
                CLOSE C_PARTS;
            END IF;
            RAISE_APPLICATION_ERROR(-20202,
                'PR_REFRESH_PART_AVAILABILITY failed: ' || SQLERRM);
    END PR_REFRESH_PART_AVAILABILITY;

    FUNCTION FN_ACTIVE_TEAM_COUNT
        RETURN PLS_INTEGER
    IS
        V_COUNT PLS_INTEGER;
    BEGIN
        SELECT COUNT(*)
          INTO V_COUNT
          FROM MAINTENANCE_TEAMS
         WHERE TEAM_STATUS = 'ACTIVE';
        RETURN V_COUNT;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20203,'FN_ACTIVE_TEAM_COUNT failed: ' || SQLERRM);
    END FN_ACTIVE_TEAM_COUNT;

END PKG_WATERPOINT_OPERATIONS;
/
