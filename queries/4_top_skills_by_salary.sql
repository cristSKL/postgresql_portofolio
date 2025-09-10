-- for every software engineer jobs
SELECT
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
GROUP BY skills.skills
ORDER BY avg_salary DESC
LIMIT 25;

-- only for remote software engineer jobs
SELECT 
    skills.skills,
    ROUND(AVG(jobs.salary_year_avg), 2) AS avg_salary
FROM job_postings_fact AS jobs
INNER JOIN skills_job_dim AS skills_job
    ON jobs.job_id = skills_job.job_id
INNER JOIN skills_dim AS skills
    ON skills_job.skill_id = skills.skill_id
WHERE 
    jobs.job_title_short = 'Software Engineer' AND 
    jobs.salary_year_avg IS NOT NULL AND
    jobs.job_work_from_home = True
GROUP BY skills.skills
ORDER BY avg_salary DESC
LIMIT 25;