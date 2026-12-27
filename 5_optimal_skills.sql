/* Question: what are the skills that are in high
demand and pays well respectively? */

WITH average_pay AS (
    SELECT
        skills
        , skill_id
        , ROUND(AVG(
            CASE
            WHEN salary_hour_avg IS NOT NULL THEN (salary_hour_avg * 1920)
            WHEN salary_year_avg IS NOT NULL THEN (salary_year_avg)
            ELSE NULL
            END
            ), 2) AS average_yearly_pay
    FROM skills_dim
    INNER JOIN skills_job_dim USING (skill_id)
    INNER JOIN job_postings_fact USING (job_id)
    WHERE
        salary_hour_avg IS NOT NULL
        OR salary_year_avg IS NOT NULL
    GROUP BY 
        skills
        , skill_id
)
, demanded_skills AS (
    SELECT skills
        , skill_id
        , COUNT(skills_job_dim.job_id) AS demand
    FROM skills_job_dim
    INNER JOIN skills_dim USING (skill_id)
    INNER JOIN job_postings_fact USING (job_id)
    WHERE job_title_short = 'Data Analyst'
        AND (job_location LIKE '%Egypt%' 
            OR job_work_from_home = True)
    GROUP BY 
        skills
        , skill_id
)
SELECT
    demanded_skills.skills
    , demand
    , average_yearly_pay AS average_salary
FROM demanded_skills
INNER JOIN average_pay USING (skill_id)
GROUP BY
    demanded_skills.skills
    , demand
    , average_salary
ORDER BY
    demand DESC
    , average_salary DESC;

