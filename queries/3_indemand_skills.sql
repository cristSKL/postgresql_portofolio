SELECT
    skills.skills,
    COUNT(*) AS demand_count
FROM job_postings_fact AS jobs
INNER JOIN skills_job_dim AS skills_job
    ON jobs.job_id = skills_job.job_id
INNER JOIN skills_dim AS skills
    ON skills_job.skill_id = skills.skill_id
WHERE jobs.job_title_short = 'Software Engineer'
GROUP BY skills.skills
ORDER BY demand_count DESC
LIMIT 5


