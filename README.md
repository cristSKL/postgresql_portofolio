# Introduction
this project dive into the current software engineer job market. This project explore top paying software engineering jobs, the skills associated with them, and identifiying the most optimal skill to learn as a software engineer based on avarage salary and market demand 

🔎 SQL queries [here](/queries)

# Data Source
The data used for this analysis is hails from [this SQL Course](https://lukebarousse.com/sql).

# Questions to Answer
1. What are the top-paying software engineer jobs?
2. What skills are required for those top-paying jobs?
3. What are the most in-demand skills for software engineer?
4. What are the highest paying skills for software engineer?
5. What are the most optimal skills for software engineer based on avarage salary and market demand

# Tools I Used
- **SQL**: The backbone of the analysis, alowwing me to query database and unearth critical insight
- **postgresSQL**: The choosen database management system, ideal for handling job posting data
- **VsCode**: My go-to code editor
- **Pandas**: To process the resulting csv
- **Mathoplotlib**: To visualize the graph 
- **Git**: for sharing the project

# The Analysis
Specific aspect of the software engineer job market. Here's how I approached each questions:

## Top Paying Software Engineer Jobs
To identify the highest paying Software Engineer roles, I filtered and ordered software engineer position by their avarage yearly salary. This query will highlight the top 10 highest paying opportunities in the field.

### Query
```sql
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
```

### Visualization
![Visualization of Top Paying Software Engineering Role](graph/image/graph_1.png)

### Insight
- The highest compensated roles are hybrid of data engineering + software architecture. This hybrid roles are less automatable and require deep knowledge, making them resilient in AI disrupted job markets.
- Standard Senior Software Engineer roles top out near $250K in top markets. To grow further, it is recomended to either specialize or advance to Staff level.
- A staff engineer in ads or real-time data can out earn a principal engineer in generalist big data. This indicates that specialization is more determinative than title alone

## Skills Required For Top Paying Jobs
To identify the required skills for the top paying software engineering jobs, I used the query for the first questions as a CTE. After that, i join those CTE with the skills table to connect all the skills connected to each jobs

### Query
```sql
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
```

### Visualization
![Visualization of The Required Skills For Top Paying Role](graph/image/graph_2.png)

### Insight
- Python, AWS, and Go appear most frequently in the top paying jobs, suggesting that these three skills are critical for modern, high paying software engineering roles
- Skills tied to data piplines (Kafka, Airflow, Hadoop) are consistently present, showing skills in data infratructure is showing value

## The Most In-Demand Skills
To get the list of the most in-demand skills for software engineers, I simply join the jobs and skills tables, then aggregate the counts by grouping skills with the same name. Finally, I sort the data by skill frequency and select the top 5

### Query
```sql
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
```

### Visualization
![Visualization of The Required Skills For Top Paying Role](graph/image/graph_3.png)

### Insight
- Python is the highest demanded skill by far, beating sql by nearly 3000 listings. This reflects its dominance across Web Backend, Data Science, and Automation.
- Cloud skills like AWS and Azure are high in demand. This indicates that cloud platform are now mainstream.
- All of the most in-demand skills are broadly aplicable and required by many roles, none of them are niche specialization skills. This indicates that foundational skills like python and sql are more in demand.

## Highest Paying Skills
Getting the list of the highest paying skills is similar to finding the most in demand skills. However, this time I aggregate the avarage yearly salary value instead of the count

### Query
```sql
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
```

### Visualization
![Visualization of The Required Skills For Top Paying Role](graph/image/graph_4.png)

### Insight
- Unlike the most in demand skills, the highest paying skills are dominated by niche specializations. This indicates that while more niche and specialized skills are less in demand, they are more highly valued
- Debian, a linux distribution, shows up highly, indicating that deep Linux/system admin and infrastructure skills are highly valued.

## The Most Optimal Skill To Learn
To find out which skill is the most optimal to learn, i use the same logic to find the most in demand and the highest paying skills. Then, I prune all of the skill with less demand than 10 to eliminate all the skills that are too niche. Finally, i order the data by their avarage salary and demand count.

### Query
```sql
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
```

### Visualization
![Visualization of The Required Skills For Top Paying Role](graph/image/graph_5.png)

### Insight
- From the scatter plot above, the most optimal skill to learn is Go. While it is not the highest in demand, it has the highest demand among other high paying skills and offers significantly higher compensation compare to other skills.
- If you care more about stability, it is more optimal to learn Python. While it does not offer the highest compensation, it has overwhelmingly high demand compare to other skills.

# Conclusions
From all of the analysis above, several general insight emerged:
- **Foundational Skills Vs Specialization Skills**: More broad and foundational skills are in higher demand compared niche and specialized skills, while the more specialized skills are valued and compensated more than the foundational one.
- **Most Optimal Skills**: The most optimal skills to learn are both Go and Python, as they balance strong demand and competitive compensation