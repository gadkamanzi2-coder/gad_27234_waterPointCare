/*
Student Name : Gad Kamanzi
Student ID   : 27234
Group        : B
Project      : WaterPointCare Rwanda
Course       : INSY 8311 - Database Development with PL/SQL
Script       : 14_rank_maintenance_teams.sql
Business question: Which maintenance teams have completed the
                   greatest number of repair jobs?
Window function: DENSE_RANK.
*/
SELECT
    MT.TEAM_ID,
    MT.TEAM_NAME,
    COUNT(CASE WHEN RJ.REPAIR_STATUS = 'COMPLETED' THEN 1 END)
        AS COMPLETED_JOBS,
    DENSE_RANK() OVER (
        ORDER BY COUNT(CASE WHEN RJ.REPAIR_STATUS = 'COMPLETED' THEN 1 END) DESC
    ) AS COMPLETION_RANK
FROM MAINTENANCE_TEAMS MT
LEFT JOIN REPAIR_JOBS RJ
    ON RJ.TEAM_ID = MT.TEAM_ID
GROUP BY MT.TEAM_ID, MT.TEAM_NAME
ORDER BY COMPLETION_RANK, MT.TEAM_NAME;
