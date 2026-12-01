/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Phase        : VI - Advanced Programming and Auditing
Script       : 01_phase6_audit_and_dml_triggers.sql
Purpose      : Enforce the weekday/public-holiday DML restriction and
               independently record allowed and denied DML attempts.
               Six simple triggers protect six operational tables.
               One compound trigger protects WATER_POINTS.
*/

-- ============================================================
-- 1. AUDIT PACKAGE SPECIFICATION
-- ============================================================

CREATE OR REPLACE PACKAGE PKG_PHASE6_AUDIT AS
    PROCEDURE PR_LOG_ATTEMPT (
        P_TABLE_NAME IN VARCHAR2,
        P_OPERATION  IN VARCHAR2,
        P_RESULT     IN VARCHAR2,
        P_MESSAGE    IN VARCHAR2
    );

    PROCEDURE PR_ENFORCE_DML (
        P_TABLE_NAME       IN VARCHAR2,
        P_OPERATION        IN VARCHAR2,
        P_LOG_ALLOWED      IN CHAR DEFAULT 'Y'
    );
END PKG_PHASE6_AUDIT;
/

-- ============================================================
-- 2. AUDIT PACKAGE BODY
-- ============================================================

CREATE OR REPLACE PACKAGE BODY PKG_PHASE6_AUDIT AS

    PROCEDURE PR_LOG_ATTEMPT (
        P_TABLE_NAME IN VARCHAR2,
        P_OPERATION  IN VARCHAR2,
        P_RESULT     IN VARCHAR2,
        P_MESSAGE    IN VARCHAR2
    )
    IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO PHASE6_AUDIT_LOG (
            USER_NAME,
            EVENT_TIMESTAMP,
            TABLE_NAME,
            OPERATION,
            RESULT,
            MESSAGE
        )
        VALUES (
            SYS_CONTEXT('USERENV', 'SESSION_USER'),
            SYSTIMESTAMP,
            UPPER(P_TABLE_NAME),
            UPPER(P_OPERATION),
            UPPER(P_RESULT),
            SUBSTR(P_MESSAGE, 1, 1000)
        );

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END PR_LOG_ATTEMPT;


    PROCEDURE PR_ENFORCE_DML (
        P_TABLE_NAME       IN VARCHAR2,
        P_OPERATION        IN VARCHAR2,
        P_LOG_ALLOWED      IN CHAR DEFAULT 'Y'
    )
    IS
        V_DAY_STATUS VARCHAR2(10);
        V_MESSAGE    VARCHAR2(1000);
    BEGIN
        V_DAY_STATUS := FN_CHECK_DML_DAY(TRUNC(SYSDATE));

        IF V_DAY_STATUS IN ('WEEKDAY', 'HOLIDAY') THEN
            V_MESSAGE :=
                'DENIED: ' || UPPER(P_OPERATION) || ' on ' ||
                UPPER(P_TABLE_NAME) || ' is blocked. Today is classified as ' ||
                V_DAY_STATUS || '. DML is permitted only on non-holiday weekends.';

            -- Autonomous commit preserves the denial even after the
            -- business statement is cancelled by RAISE_APPLICATION_ERROR.
            PR_LOG_ATTEMPT(
                P_TABLE_NAME,
                P_OPERATION,
                'DENIED',
                V_MESSAGE
            );

            RAISE_APPLICATION_ERROR(-20062, V_MESSAGE);
        END IF;

        -- Simple triggers log a policy-approved attempt immediately.
        -- The compound trigger logs its approved operation after the
        -- statement, including the number of affected rows.
        IF NVL(UPPER(P_LOG_ALLOWED), 'Y') = 'Y' THEN
            V_MESSAGE :=
                'ALLOWED: policy check passed. Day classification: ' ||
                V_DAY_STATUS || '.';

            PR_LOG_ATTEMPT(
                P_TABLE_NAME,
                P_OPERATION,
                'ALLOWED',
                V_MESSAGE
            );
        END IF;
    END PR_ENFORCE_DML;

END PKG_PHASE6_AUDIT;
/

-- ============================================================
-- 3. SIMPLE STATEMENT-LEVEL TRIGGERS
--    These protect six operational tables.
-- ============================================================

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_WP_ASSESSMENTS
BEFORE INSERT OR UPDATE OR DELETE ON WATER_POINT_ASSESSMENTS
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('WATER_POINT_ASSESSMENTS', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('WATER_POINT_ASSESSMENTS', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('WATER_POINT_ASSESSMENTS', 'DELETE');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_FAULT_REPORTS
BEFORE INSERT OR UPDATE OR DELETE ON FAULT_REPORTS
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('FAULT_REPORTS', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('FAULT_REPORTS', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('FAULT_REPORTS', 'DELETE');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_MAINT_TEAMS
BEFORE INSERT OR UPDATE OR DELETE ON MAINTENANCE_TEAMS
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('MAINTENANCE_TEAMS', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('MAINTENANCE_TEAMS', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('MAINTENANCE_TEAMS', 'DELETE');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_REPAIR_JOBS
BEFORE INSERT OR UPDATE OR DELETE ON REPAIR_JOBS
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_JOBS', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_JOBS', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_JOBS', 'DELETE');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_SPARE_PARTS
BEFORE INSERT OR UPDATE OR DELETE ON SPARE_PARTS
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('SPARE_PARTS', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('SPARE_PARTS', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('SPARE_PARTS', 'DELETE');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_PART_USAGE
BEFORE INSERT OR UPDATE OR DELETE ON REPAIR_PART_USAGE
BEGIN
    IF INSERTING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_PART_USAGE', 'INSERT');
    ELSIF UPDATING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_PART_USAGE', 'UPDATE');
    ELSIF DELETING THEN
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML('REPAIR_PART_USAGE', 'DELETE');
    END IF;
END;
/

-- ============================================================
-- 4. COMPOUND TRIGGER FOR WATER_POINTS
-- ============================================================

CREATE OR REPLACE TRIGGER TRG_P6_GUARD_WATER_POINTS
FOR INSERT OR UPDATE OR DELETE ON WATER_POINTS
COMPOUND TRIGGER

    G_OPERATION  VARCHAR2(10);
    G_DAY_STATUS VARCHAR2(10);
    G_ROW_COUNT  PLS_INTEGER := 0;

    BEFORE STATEMENT IS
    BEGIN
        IF INSERTING THEN
            G_OPERATION := 'INSERT';
        ELSIF UPDATING THEN
            G_OPERATION := 'UPDATE';
        ELSIF DELETING THEN
            G_OPERATION := 'DELETE';
        END IF;

        G_DAY_STATUS := FN_CHECK_DML_DAY(TRUNC(SYSDATE));

        -- Denied attempts are logged autonomously before the error
        -- is raised. Allowed attempts are logged after the statement.
        PKG_PHASE6_AUDIT.PR_ENFORCE_DML(
            'WATER_POINTS',
            G_OPERATION,
            'N'
        );
    END BEFORE STATEMENT;

    AFTER EACH ROW IS
    BEGIN
        G_ROW_COUNT := G_ROW_COUNT + 1;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
    BEGIN
        PKG_PHASE6_AUDIT.PR_LOG_ATTEMPT(
            'WATER_POINTS',
            G_OPERATION,
            'ALLOWED',
            'ALLOWED: policy check passed. Day classification: ' ||
            G_DAY_STATUS || '. Rows affected: ' || G_ROW_COUNT || '.'
        );
    END AFTER STATEMENT;

END TRG_P6_GUARD_WATER_POINTS;
/

-- ============================================================
-- 5. COMPILATION VERIFICATION
-- ============================================================

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'PKG_PHASE6_AUDIT',
    'TRG_P6_GUARD_WP_ASSESSMENTS',
    'TRG_P6_GUARD_FAULT_REPORTS',
    'TRG_P6_GUARD_MAINT_TEAMS',
    'TRG_P6_GUARD_REPAIR_JOBS',
    'TRG_P6_GUARD_SPARE_PARTS',
    'TRG_P6_GUARD_PART_USAGE',
    'TRG_P6_GUARD_WATER_POINTS'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;

SHOW ERRORS PACKAGE PKG_PHASE6_AUDIT;
SHOW ERRORS PACKAGE BODY PKG_PHASE6_AUDIT;
SHOW ERRORS TRIGGER TRG_P6_GUARD_WP_ASSESSMENTS;
SHOW ERRORS TRIGGER TRG_P6_GUARD_FAULT_REPORTS;
SHOW ERRORS TRIGGER TRG_P6_GUARD_MAINT_TEAMS;
SHOW ERRORS TRIGGER TRG_P6_GUARD_REPAIR_JOBS;
SHOW ERRORS TRIGGER TRG_P6_GUARD_SPARE_PARTS;
SHOW ERRORS TRIGGER TRG_P6_GUARD_PART_USAGE;
SHOW ERRORS TRIGGER TRG_P6_GUARD_WATER_POINTS;

SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE NAME LIKE 'PKG_PHASE6_AUDIT%'
   OR NAME LIKE 'TRG_P6_%'
ORDER BY NAME, SEQUENCE;
