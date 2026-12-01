/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 12_compare_faults_using_lag.sql
Business question: How long after the previous fault was another
                   fault reported at the same water point?
Window function: LAG.
*/
SELECT
    WATER_POINT_ID,
    FAULT_REPORT_ID,
    REPORT_DATE,
    LAG(REPORT_DATE) OVER (
        PARTITION BY WATER_POINT_ID
        ORDER BY REPORT_DATE, FAULT_REPORT_ID
    ) AS PREVIOUS_REPORT_DATE,
    REPORT_DATE - LAG(REPORT_DATE) OVER (
        PARTITION BY WATER_POINT_ID
        ORDER BY REPORT_DATE, FAULT_REPORT_ID
    ) AS DAYS_SINCE_PREVIOUS_REPORT
FROM FAULT_REPORTS
ORDER BY WATER_POINT_ID, REPORT_DATE, FAULT_REPORT_ID;
