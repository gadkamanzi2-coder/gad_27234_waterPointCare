/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 13_running_repair_cost.sql
Business question: How do repair costs accumulate over time for
                   operational budget monitoring?
Window function: SUM OVER with an ordered running window.
*/
SELECT
    REPAIR_JOB_ID,
    ASSIGNED_DATE,
    REPAIR_COST,
    SUM(NVL(REPAIR_COST,0)) OVER (
        ORDER BY NVL(ASSIGNED_DATE, DATE '1900-01-01'), REPAIR_JOB_ID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RUNNING_REPAIR_COST
FROM REPAIR_JOBS
ORDER BY ASSIGNED_DATE, REPAIR_JOB_ID;
