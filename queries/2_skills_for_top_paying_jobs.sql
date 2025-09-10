WITH top_paying_jobs AS (
    SELECT
        jobs.job_id,
        jobs.job_title,
        jobs.job_location,
        jobs.job_schedule_type,
        jobs.salary_year_avg,
        jobs.job_posted_date,
        company.name AS company_name
    FROM job_postings_fact as jobs
    LEFT JOIN company_dim as company
        ON jobs.company_id = company.company_id
    WHERE
        job_title_short = 'Software Engineer' AND
        salary_year_avg IS NOT NULL
    ORDER BY salary_year_avg DESC
    LIMIT 10
)

SELECT *
FROM top_paying_jobs AS top_jobs
INNER JOIN skills_job_dim AS skill_job
    ON top_jobs.job_id = skill_job.job_id
INNER JOIN skills_dim AS skills
    ON skill_job.skill_id = skills.skill_id
