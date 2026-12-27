/* Question:
With the most in-demand skills idenitified
what are the available jobs for that skillset?
*/

WITH Demanded_skills AS (
    SELECT skills, skill_id,
        COUNT(skills_job_dim.job_id) AS demand
    FROM skills_job_dim
    INNER JOIN skills_dim USING (skill_id)
    INNER JOIN job_postings_fact USING (job_id)
    WHERE job_title_short = 'Data Analyst'
        AND (job_location LIKE '%Egypt%'
            OR job_work_from_home = True)
    GROUP BY skills, skill_id
    ORDER BY demand DESC
    LIMIT 5
)
SELECT job_title_short, COUNT(job_id) AS job_demand 
FROM job_postings_fact
WHERE job_id IN(
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE skill_id IN(
        SELECT skill_id
        FROM Demanded_skills) 
    EXCEPT
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE skill_id NOT IN(
        SELECT skill_id 
        FROM Demanded_skills)
    )
    AND (job_location LIKE '%Egypt%' 
        OR job_work_from_home = True)
GROUP BY job_title_short
ORDER BY job_demand DESC;