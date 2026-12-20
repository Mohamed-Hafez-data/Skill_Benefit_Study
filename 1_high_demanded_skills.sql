/* Questions:
What are the most in-demand skils for data analysts?
How is it for jobs available in my location or remotely?
*/

SELECT skills, skill_id
    , COUNT(skills_job_dim.job_id) AS demand
FROM skills_job_dim
INNER JOIN skills_dim USING (skill_id)
INNER JOIN job_postings_fact USING (job_id)
WHERE job_title_short = 'Data Analyst'
    AND (job_location LIKE '%Egypt%' 
        OR job_work_from_home = True)
GROUP BY skills, skill_id
ORDER BY demand DESC
LIMIT 5;
