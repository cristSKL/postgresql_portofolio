-- With CTE and previous query (pretty long and not recomended)
WITH in_demand_skills AS (
    SELECT
        skills.skill_id,
        skills.skills,
        COUNT(*) AS demand_count
    FROM job_postings_fact AS jobs
    INNER JOIN skills_job_dim AS skills_job
        ON jobs.job_id = skills_job.job_id
    INNER JOIN skills_dim AS skills
        ON skills_job.skill_id = skills.skill_id
    WHERE 
        jobs.job_title_short = 'Software Engineer' AND
        jobs.salary_year_avg IS NOT NULL
    GROUP BY skills.skill_id
), high_paying_skills AS ( 
    SELECT
        skills.skill_id,
        skills.skills,
        ROUND(AVG(jobs.salary_year_avg), 2) AS avg_salary
    FROM job_postings_fact AS jobs
    INNER JOIN skills_job_dim AS skills_job
        ON jobs.job_id = skills_job.job_id
    INNER JOIN skills_dim AS skills
        ON skills_job.skill_id = skills.skill_id
    WHERE 
        jobs.job_title_short = 'Software Engineer' AND 
        jobs.salary_year_avg IS NOT NULL
    GROUP BY skills.skill_id
)

SELECT 
    in_demand.skill_id,
    in_demand.skills,
    in_demand.demand_count,
    high_paying.avg_salary
FROM in_demand_skills AS in_demand
INNER JOIN high_paying_skills AS high_paying
    ON in_demand.skill_id = high_paying.skill_id
WHERE in_demand.demand_count > 10
ORDER BY 
    high_paying.avg_salary DESC,
    in_demand.demand_count DESC
LIMIT 25;

-- more simplified and better versions
SELECT
    skills.skill_id,
    skills.skills,
    COUNT(*) AS demand_count,
    ROUND(AVG(jobs.salary_year_avg), 2) as avg_salary
FROM job_postings_fact AS jobs
INNER JOIN skills_job_dim AS skill_job
    ON jobs.job_id = skill_job.job_id
INNER JOIN skills_dim AS skills
    ON skills.skill_id = skill_job.skill_id
WHERE 
    jobs.job_title_short = 'Software Engineer' AND 
    jobs.salary_year_avg IS NOT NULL
GROUP BY skills.skill_id
HAVING  COUNT(*)  > 10
ORDER BY 
    avg_salary DESC,
    demand_count DESC
LIMIT 25;