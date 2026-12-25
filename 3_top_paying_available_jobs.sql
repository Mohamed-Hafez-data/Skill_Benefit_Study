/* Question:
Out of the available jobs which ones pay the most?
*/
-- Previous query for available jobs

WITH Demanded_skills AS (
    SELECT skills, skill_id
    ,COUNT(skills_job_dim.job_id) AS demand
    FROM skills_job_dim
    INNER JOIN skills_dim USING (skill_id)
    INNER JOIN job_postings_fact USING (job_id)
    WHERE 
        job_title_short = 'Data Analyst'
        AND (job_location LIKE '%Egypt%'
            OR job_work_from_home = True)
    GROUP BY skills, skill_id
    ORDER BY demand DESC
    LIMIT 5
)
SELECT job_id, job_title_short, salary_year_avg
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

/*The CTE and its mention in the query 
turned into a subquery and modified to retrieve
only one column to avoid a syntax error */

SELECT skills_job_dim.skill_id AS demand 
FROM skills_job_dim
INNER JOIN job_postings_fact USING (job_id)
WHERE job_title_short = 'Data Analyst'
GROUP BY skill_id
ORDER BY COUNT(skills_job_dim.job_id) DESC
LIMIT 5

-- The subquery implemented

SELECT job_id, job_title_short, salary_year_avg
FROM job_postings_fact
WHERE job_id IN(
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE skill_id IN(
        SELECT skills_job_dim.skill_id
        FROM skills_job_dim
        INNER JOIN job_postings_fact USING (job_id)
        WHERE job_title_short = 'Data Analyst'
        GROUP BY skill_id
        ORDER BY COUNT(skills_job_dim.job_id) DESC
        LIMIT 5) 
    EXCEPT
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE skill_id NOT IN(
        SELECT skills_job_dim.skill_id AS demand 
        FROM skills_job_dim
        INNER JOIN job_postings_fact USING (job_id)
        WHERE job_title_short = 'Data Analyst'
        GROUP BY skill_id
        ORDER BY COUNT(skills_job_dim.job_id) DESC
        LIMIT 5)
    )
    AND (job_location LIKE '%Egypt%' 
        OR job_work_from_home = True)

/* The job query turned into a CTE and joined
with another table to provide company information
needed to apply to the best suitable jobs */

WITH Available_jobs AS(
SELECT
    job_id
    , company_id
    , job_title_short
    , salary_year_avg
    , salary_hour_avg
    , job_no_degree_mention
FROM
    job_postings_fact
WHERE job_id IN(
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE 
        skill_id IN(
            SELECT skills_job_dim.skill_id
            FROM skills_job_dim
            INNER JOIN job_postings_fact USING (job_id)
            WHERE job_title_short = 'Data Analyst'
            GROUP BY skill_id
            ORDER BY COUNT(skills_job_dim.job_id) DESC
            LIMIT 5) 
    EXCEPT
    SELECT DISTINCT(job_id)
    FROM skills_job_dim 
    WHERE
        skill_id NOT IN(
            SELECT skills_job_dim.skill_id AS demand 
            FROM skills_job_dim
            INNER JOIN job_postings_fact USING (job_id)
            WHERE job_title_short = 'Data Analyst'
            GROUP BY skill_id
            ORDER BY COUNT(skills_job_dim.job_id) DESC
            LIMIT 5)
    )
    AND (job_location LIKE '%Egypt%' 
        OR job_work_from_home = True)
    AND (salary_year_avg IS NOT NULL
        OR salary_hour_avg IS NOT NULL)
)
SELECT
    name AS company_name
    , job_title_short
    , salary_year_avg
    , salary_hour_avg
    , job_no_degree_mention
    , link
    , link_google
FROM
    Available_jobs
INNER JOIN
    company_dim USING (company_id)
WHERE
    job_no_degree_mention = true
ORDER BY
salary_year_avg DESC
, salary_hour_avg DESC;
