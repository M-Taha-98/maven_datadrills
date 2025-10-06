-- *** Task ***:
/*
create a leaderboard of the top 10 users, based on the longest daily active streaks.

The streak length is the number of consecutive days with at least one lesson completion

For the purpose of this drill, consider the current date to be 2025-09-29

For a streak to be considered “active”, the user must have completed a lesson on the previous day (2025-09-28)
*/

-- *** Brainstorming ***
		-- filter out active users who have a session on 2025-09-28 or 2025-09-29
		-- partition by user_id, order by date asc
		-- datediff(current row_date - lag(date)) as interval
		-- filter out rows where interval > 1
		-- interval =  1 and includes '2025-09-28' is active streak
		-- count the days for users that meet the above criteria
		-- rank them descending and pick top 10 users.

-- *** CODE ***

DROP TABLE IF EXISTS active_streak;
CREATE	TEMPORARY TABLE active_streak
select *
from lessonstreaks
where user_id in 
	(select distinct user_id
	from lessonstreaks
	group by user_id
	having max(date) in ('2025-09-28','2025-09-29')); 	-- filters out users who do not have a session on 28th or 29th 

DROP TABLE IF EXISTS streak_summary;
CREATE TEMPORARY TABLE streak_summary AS
WITH unique_sessions as (
select distinct date, user_id, user_name 
from active_streak
)
select *,
		datediff(date, lag(date) over(partition by user_id order by date asc)) as days_interval
from unique_sessions;

DROP TABLE IF EXISTS conse_days_summary;
CREATE TEMPORARY TABLE conse_days_summary
select user_id, max(date) as max_date
from streak_summary
where days_interval != 1
group by user_id;

/*
with streak_length as (
select *
from streak_summary as s1
where (s1.date > 
	(select max_date
	from conse_days_summary as s2     
    where s1.user_id = s2.user_id
	))
	-- or (s1.user_id not in (select user_id from conse_days_summary))
)
select user_id, user_name, count(*) as streak_days,
        dense_rank() over(order by count(*) desc) as leaderboard
from streak_length
group by user_id, user_name;
*/

WITH streak_length AS (
SELECT s1.*
FROM streak_summary as s1
LEFT JOIN conse_days_summary as s2
	ON s1.user_id = s2.user_id
WHERE s2.max_date IS NULL OR s1.date >= s2.max_date
)
select user_id, user_name, count(*) as streak_days,
        dense_rank() over(order by count(*) desc) as leaderboard
from streak_length
group by user_id, user_name;



