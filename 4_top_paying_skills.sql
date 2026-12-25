/* Question: What are the skills associated with
highest pay? adjusting for hourly and yearly pay
estimating a regular 40 hours a week for 48 weeks
a year for hourly pay*/
/* Note that these are highest paying so it works as 
the most valuable extra on top of the high demand skills 
not the essintials of these roles */

SELECT
    skills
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
ORDER BY
    average_yearly_pay DESC
LIMIT 50;
