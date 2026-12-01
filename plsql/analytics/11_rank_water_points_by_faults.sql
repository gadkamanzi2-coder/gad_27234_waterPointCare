/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 11_rank_water_points_by_faults.sql
Business question: Which water points have the highest number of
                   reported faults and should be prioritized?
Window function: DENSE_RANK.
*/
SELECT
    F.WATER_POINT_ID,
    COUNT(*) AS TOTAL_FAULTS,
    DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS FAULT_RANK
FROM FAULT_REPORTS F
GROUP BY F.WATER_POINT_ID
ORDER BY FAULT_RANK, F.WATER_POINT_ID;
