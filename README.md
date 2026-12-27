# Introduction

This project is an analysis to the data analyst job market, to find the in-demand skills, expected salary and job security to highlight what skills to learn.
Want a detailed look here it is [Skill_Benefit_Study folder](/1_high_demanded_skills.sql).
# Background

To enter the data analysis field this project is to answer some questions that are of interest to any enthusiast about the topic;

### The questions are:
1. What are the most in-demand skills for data analysts?,
How is it for jobs available in my location or remotely?
2. What are the available jobs for that skill set?
3. Out of the available jobs which ones pay the most?
4. What are the skills associated with highest pay?
5. what are the skills that are in high demand and pays well respectively?

# Tools I Used

For this analysis I used these tools:
- **SQL**: The main tool used in the analysis to query the database to find the data answering my questions.
- **postgreSQL**: The DBMS (database management system) of choice in the project.
- **pgAdmin 4**: postgreSQL native graphical administration tool used for better understanding and a clear picture of the database structure.
- **Visual Studio Code**: The text/code editor used to connect to the database and write the queries.
- **Git & GitHub**: used to save, share and control changes in my SQL queries .

# The Analysis
This is divided into five parts each one is a question and a query to answer it as follows:

### 1. High demand data analyst skills 
To identify the in-demand skills I looked for the skills mentioned more in data analyst roles job postings.
```SQL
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
```
High demand skills breakdown in 2023:
- **Database Manipulation** The most important skill for almost any data field technical role whether with sql, python or other languages this is the core of data analytics and data engineering.
- **Spreadsheets** Especially excel as the most common tool to gather the data from non-technical sources and from other employees inside the organization itself.
- **Visualization** Tableau and Power BI are the most used tools for data visualization after the analysis to represent the insights to management in a clear picture they understand away from the technical mess of the data.

### 2. Jobs with only high demand skills required
To find this I searched the job postings that lists skills from these in-demand ones only and excluded any that require any other skills; also I looked for jobs that are remote or are close to my location.
```SQL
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
SELECT job_id, job_title_short, job_no_degree_mention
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
        OR job_work_from_home = True);
```
Breakdown of the results:
- **Job Titles** The job titles of the jobs requiring only high demand skills vary with *data analyst*, *data scientist* and *data engineer* be the most common.
- **On-site or remote** There is no significant difference among different locations or remote jobs with *data analyst*, *data scientist*, *business analyst*, *data engineer* as most frequent job titles respectively, the skills requirement for the field is pretty universal and depends on the role more than the location.
- **Job security** The similarity of skill requirement globally has both an upside and downside, the upside is the no-ties to location, language or background making a good opportunity for disadvantaged people and a big pool of candidates for employers to choose from and the downside is the fierce global competition.

### 3. Top paying jobs with high demand skills
To find this I searched for and sorted by the salary of the jobs available for the skill set of high demand skills.
```SQL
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
```
The insights of the results
- **Payment schedule** There are jobs that pay a regular yearly salary and others that pay by the hour for those with a fixed yearly pay they have higher payment potential with the highest at $550,000 for a data scientist and $300,000 for a data engineer and a higher average though the difference shrinks in the mid-range.
- **Remote work pay** Strangely more remote jobs offer a fixed yearly pay (3273 jobs) rather than an hourly rate (2690 jobs) it becomes the opposite for data analyst jobs though but with a minor difference.
- **No degree situation** Having no degree in the field eliminates a good chunk of the top paying jobs for these workers making the top salary at $190,000 but doesn't affect the average payment much especially for remote jobs.

### 4. Top paying skills
To find this I sorted jobs by salary then extracted the skills associated with these jobs.
```SQL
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
```
The findings of the query are
- **Skill type** The first remark is that the skills that pay high are unique than the usual so for a data analyst web frameworks and programming languages (like asp.net core, lua and mongo) pay higher which is normal to compensate for the mix of unrelated skills.
- **Difference from demand** The high paying skills (like debian or lua) differs wildly from the high demand skills (like SQL and python) which is normal as high demand skills usually have a high supply but high paying skills are the rare ones.
- **Skill specificity** Something to keep in mind that the high paying skills alone don't give opportunities for example debian appears in 301 job postings! usually the high demand skills are the backbone of the job like sql that appears in 385,750 job postings, but a job pays more when on top of that it requires a very unique skill.

### 5. Optimal skills
To find the best of both worlds here I again brought up the most in-demand skills then sorted them from high to low pay making job security prior to extreme high income.
```SQL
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
```
The optimal skills to learn are
- **SQL** The single most important skill in data careers not only because of its use but also to learn data structures and the basis of analysis, associated with 7478 data analyst job postings and average pay of $116,505.
- **Excel** The most common spreadsheet program that is still the original source of most raw data for its ease of use for non-professional or to just learn the basics of what is needed, associated with 4773 data analyst job postings and average pay of $89,452.
- **Python** The most versatile programming language that is very useful for data specialists too as it handles huge amounts of data faster than any other tool while also opens software programming for data specialists which is of great use especially for automation, associated with 4473 data analyst job postings and average pay of $123,410.
- **Tableau & Power BI** The most important for visualization the last step in data pipeline and the bridge between specialists and decision makers, associated with 3868 and 2731 data analyst job postings respectively and average pay of $108,401 and $100,537 respectively.

# What I Learned

- **CTEs** How to use a common table expression or multiple ones in a query.
- **EXCEPT** How to use EXCEPT keyword to get a result set from two SELECT statements the first minus the second and when or why it is needed.
- **CASE inside Function** How to use a CASE statement inside another function to use the function on the results before retrieving it and how to deal with NULL values in the situation.
- **Best Practices** Writing slightly long and complex queries pushed me to learn some readability best practices to modify the queries efficiently till I get them to do what I want and to comment out a single line without affecting the rest of the query during troubleshooting and how to write the query to allow for this along with some other best practices to speed queries up with proper use of indexes and filtering.
- **Problem to Query** The practice on the project increased my ability to turn a real-world problem into a question into a query to find the data needed to solve the problem or make an informed decision.
- **Basics of Analysis** Working on solving problems with data pushes you not only to find the right data but also to analyze it to find the right information.
# Conclusion

### Insights

What the analysis shows these results:
1. **Most In-Demand Skills** SQL is the most demanded skill in data analysis roles followed by excel as a basic skill then python for big data manipulation.
2. **Frequently Posted Jobs** The most commonly posted jobs with the skills mentioned before are data analyst roles followed by data engineer roles then data scientist roles.
3. **Top-Paying Jobs** The top paying jobs available for my location or remotely pays $190,000 by the hour then one that pays a yearly flat salary of $145,000 .
4. **Skills with Higher Salaries** Specialized skills as ruby on rails or lua pays high salaries as they are low on supply as on demand.
5. **Optimal Skills For Market Value** SQL opens a variety of opportunity with high average salary in different roles in the  data field so does Python.

### Closing Thoughts

Working on this project gave me an experience to work first hand on real problems to find important insights to solve these problems and to make good data driven decisions doing so by acknowledging the problem, asking the right questions, searching for the related data and analyzing it, turn it into useful information that answers the question and finally make the right decision.