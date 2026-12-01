/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 05_FN_WATER_POINT_EXISTS.sql
Purpose      : Return 1 when a water point exists, otherwise 0.
*/
CREATE OR REPLACE FUNCTION FN_WATER_POINT_EXISTS (
    P_WATER_POINT_ID IN WATER_POINTS.WATER_POINT_ID%TYPE
) RETURN NUMBER
IS
    V_COUNT PLS_INTEGER;
BEGIN
    IF P_WATER_POINT_ID IS NULL OR TRIM(P_WATER_POINT_ID) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20101,'Water point ID must be supplied.');
    END IF;

    SELECT COUNT(*)
      INTO V_COUNT
      FROM WATER_POINTS
     WHERE WATER_POINT_ID = TRIM(P_WATER_POINT_ID);

    RETURN CASE WHEN V_COUNT > 0 THEN 1 ELSE 0 END;
EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(-20102,'Invalid water point ID value.');
    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20999 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(-20103,
                'FN_WATER_POINT_EXISTS failed: ' || SQLERRM);
        END IF;
END FN_WATER_POINT_EXISTS;
/
