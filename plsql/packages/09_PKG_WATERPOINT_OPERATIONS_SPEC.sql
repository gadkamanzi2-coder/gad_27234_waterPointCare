/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 09_PKG_WATERPOINT_OPERATIONS_SPEC.sql
Purpose      : Public interface for WaterPointCare operational
               package, including a bulk inventory status process.
*/
CREATE OR REPLACE PACKAGE PKG_WATERPOINT_OPERATIONS AS
    PROCEDURE PR_REFRESH_PART_AVAILABILITY (
        O_ROWS_PROCESSED OUT PLS_INTEGER
    );

    FUNCTION FN_ACTIVE_TEAM_COUNT
        RETURN PLS_INTEGER;
END PKG_WATERPOINT_OPERATIONS;
/
