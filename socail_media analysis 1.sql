/* =====================================================================
   SOCIAL MEDIA (IG CLONE) — STUDENT ANSWER TEMPLATE
   ===================================================================== */

USE ig_clone;


/* =====================================================================
   OBJECTIVE QUESTIONS
   ===================================================================== */

-- O1.
-- Are there any tables with duplicate or missing null values? If so, how
-- would you handle them?
-- My approach is using the where clause to find out null values and count function with having clause to get the duplicate values. 

-- 1a. users — rows with NULL username
select id, username, created_at from users 
where username is  null
or created_at is null;

-- 1b. users — duplicate usernames
select username, count(username) as count
from users 
group by username
having count(username) >  1;

-- 1c. comments — rows with NULL comment_text / user_id / photo_id / created_at
SELECT id, comment_text, photo_id, user_id, created_at
FROM comments
WHERE comment_text IS NULL 
OR user_id IS NULL 
OR photo_id IS NULL 
OR created_at IS NULL;

-- 1d.  duplicate (image_url, user_id) pairs

SELECT image_url, user_id, count(*) as count
FROM photos
group by image_url, user_id
having count(*) > 1;

-- 1e. rows with NULL comment_text / user_id / photo_id / created_at
select id, comment_text, photo_id, user_id, created_at
FROM comments 
where comment_text is null
or user_id is null
or photo_id is null
or created_at is null;

-- 1f. comments — duplicate (comment_text, user_id, photo_id) triples
select comment_text, user_id, photo_id,
count(*) as count
from comments 
group by comment_text, user_id, photo_id
having count(*) > 1;

-- 1g. likes — rows with NULL user_id / photo_id / created_at
select user_id, photo_id, created_at 
from likes 
where  user_id is null
or photo_id is null 
or created_at is null;

-- 1h. likes — duplicate (user_id, photo_id) pairs
select user_id, photo_id,
count(*) as count
from likes 
group by user_id, photo_id 
having count(*) > 1;

-- 1i. follows — rows with NULL follower_id / followee_id / created_at
select follower_id, followee_id, created_at
from follows 
where follower_id is null
or followee_id is null
or created_at is null;

-- 1j. follows — duplicate (follower_id, followee_id) pairs
select follower_id, followee_id, 
count(*) as count
from follows 
group by follower_id, followee_id
having count(*) > 1;


-- O2.
-- What is the distribution of user activity levels (e.g., number of posts,
-- likes, comments) across the user base?
select u.id as user_id, u.username, 
coalesce(p.total_posts,0) as total_posts,
coalesce(l.total_likes,0) as total_likes_given,
coalesce(c.total_comments,0) as total_comments_made 
from users as u
left join (
    SELECT user_id, COUNT(*) AS total_posts
    FROM photos
    GROUP BY user_id
) as  p ON u.id = p.user_id

left join 
(select user_id, count(*)  as total_likes 
from likes 
group by user_id 
) as l on u.id = l.user_id

left join 
(select user_id, count(*) as total_comments 
from comments 
group by user_id
) as c on u.id = c.user_id 
order by u.id;


-- O3.
-- Calculate the average number of tags per post (photo_tags and photos
-- tables).

WITH cte AS (SELECT
        photo_id,
        COUNT(tag_id) AS tag_counts
    FROM photo_tags
    GROUP BY photo_id)
SELECT
    AVG(tag_counts) AS AverageTags 
FROM cte;
-- O4.
-- Identify the top users with the highest engagement rates (likes, comments)
-- on their posts and rank them.
 
WITH cte1 AS (
    SELECT
        photo_id,
        COUNT(*) AS likes_count
    FROM likes
    GROUP BY photo_id
),
cte2 AS (
    SELECT
        photo_id,
        COUNT(*) AS comments_count
    FROM comments
    GROUP BY photo_id
),
cte3 AS (
    SELECT
        p.user_id,
        COALESCE(l.likes_count, 0) +
        COALESCE(c.comments_count, 0) AS total
    FROM photos AS p
    LEFT JOIN cte1 AS l
        ON p.id = l.photo_id
    LEFT JOIN cte2 AS c
        ON p.id = c.photo_id
)
SELECT
    user_id,
    SUM(total) AS Total,
    RANK() OVER (ORDER BY SUM(total) DESC) AS rnk
FROM cte3
GROUP BY user_id
ORDER BY rnk, user_id;
-- O5.
-- Which users have the highest number of followers and followings?

WITH followers AS (
    SELECT
        followee_id AS user_id,
        COUNT(*) AS total_followers
    FROM follows
    GROUP BY followee_id
),
followings AS (
    SELECT
        follower_id AS user_id,
        COUNT(*) AS total_following
    FROM follows
    GROUP BY follower_id
)
SELECT
    u.id AS user_id,
    u.username,
    COALESCE(f.total_followers, 0) AS followers,
    COALESCE(g.total_following, 0) AS following
FROM users AS u
LEFT JOIN followers AS f
    ON u.id = f.user_id
LEFT JOIN followings AS g
    ON u.id = g.user_id
ORDER BY
    followers DESC,
    following DESC;

-- O6.
-- Calculate the average engagement rate (likes, comments) per post for each
-- user.
SELECT
    u.id,
    u.username,
    (COUNT(DISTINCT l.photo_id, l.user_id) +
     COUNT(DISTINCT c.id)) / COUNT(DISTINCT p.id) AS avg_engagement
FROM users u
JOIN photos p ON u.id = p.user_id
LEFT JOIN likes l ON p.id = l.photo_id
LEFT JOIN comments c ON p.id = c.photo_id
GROUP BY u.id, u.username
ORDER BY u.id;


-- O7.
-- Get the list of users who have never liked any post (users and likes
-- tables)


SELECT u.id, u.username
FROM users u
WHERE u.id NOT IN (SELECT DISTINCT user_id FROM likes);




-- O8.
-- How can you leverage user-generated content (posts, hashtags, photo tags)
-- to create more personalized and engaging ad campaigns?
WITH photo_engagement AS (
    SELECT
        p.id AS photo_id,
        p.user_id,
        (SELECT COUNT(*)
         FROM likes l
         WHERE l.photo_id = p.id) AS likes_cnt,

        (SELECT COUNT(*)
         FROM comments c
         WHERE c.photo_id = p.id) AS comments_cnt
    FROM photos p
)

SELECT
    pe.user_id,
    u.username,
    t.tag_name,
    COUNT(*) AS tag_usage,
    SUM(pe.likes_cnt) AS total_likes_received,
    SUM(pe.comments_cnt) AS total_comments_received,
    SUM(pe.likes_cnt + pe.comments_cnt) AS total_engagement

FROM photo_engagement pe
JOIN photo_tags pt
    ON pt.photo_id = pe.photo_id
JOIN tags t
    ON t.id = pt.tag_id
JOIN users u
    ON u.id = pe.user_id

GROUP BY
    pe.user_id,
    u.username,
    t.id,
    t.tag_name

ORDER BY
    pe.user_id,
    t.id;


-- O9.
-- Are there any correlations between user activity levels and specific
-- content types (e.g., photos, videos, reels)? How can this information
-- guide content creation and curation strategies?

WITH cmnt_received AS (
    SELECT
        p.user_id,
        COUNT(*) AS cmnt
    FROM photos p
    JOIN comments c
        ON p.id = c.photo_id
    GROUP BY p.user_id
),

likes_received AS (
    SELECT
        p.user_id,
        COUNT(*) AS lik
    FROM photos p
    JOIN likes l
        ON p.id = l.photo_id
    GROUP BY p.user_id
),

post_received AS (
    SELECT
        user_id,
        COUNT(*) AS posts
    FROM photos
    GROUP BY user_id
)

SELECT
    p.user_id,
    p.posts as total_posts,
    COALESCE(l.lik, 0) AS total_likes,
    COALESCE(c.cmnt, 0) AS total_comment,
    COALESCE(l.lik, 0) + COALESCE(c.cmnt, 0) AS total_engagement
FROM post_received p
LEFT JOIN cmnt_received c
    ON p.user_id = c.user_id
LEFT JOIN likes_received l
    ON p.user_id = l.user_id
ORDER BY p.posts DESC;



-- O10.
-- Calculate the total number of likes, comments, and photo tags for each
-- user.
WITH engagement AS (
    SELECT p.user_id, 'like' AS activity
    FROM photos p
    JOIN likes l ON p.id = l.photo_id

    UNION ALL

    SELECT p.user_id, 'comment'
    FROM photos p
    JOIN comments c ON p.id = c.photo_id

    UNION ALL

    SELECT p.user_id, 'tag'
    FROM photos p
    JOIN photo_tags pt ON p.id = pt.photo_id
)

SELECT
    u.id AS user_id,
    u.username,
    COUNT(CASE WHEN e.activity = 'like' THEN 1 END) AS total_likes,
    COUNT(CASE WHEN e.activity = 'comment' THEN 1 END) AS total_comments,
    COUNT(CASE WHEN e.activity = 'tag' THEN 1 END) AS total_tags
FROM users u
LEFT JOIN engagement e
    ON u.id = e.user_id
GROUP BY u.id, u.username
ORDER BY u.id;


-- O11.
-- Rank users based on their total engagement (likes, comments, shares) over a
-- month.
WITH monthly_likes AS (
    SELECT
        user_id,
        COUNT(*) AS likes_given
    FROM likes
    WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
    GROUP BY user_id
),

monthly_comments AS (
    SELECT
        user_id,
        COUNT(*) AS comments_made
    FROM comments
    WHERE created_at >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
    GROUP BY user_id
),

user_engagement AS (
    SELECT
        u.id AS user_id,
        u.username,
        COALESCE(l.likes_given, 0) AS likes_given,
        COALESCE(c.comments_made, 0) AS comments_made,
        COALESCE(l.likes_given, 0) +
        COALESCE(c.comments_made, 0) AS total_engagement
    FROM users u
    LEFT JOIN monthly_likes l
        ON u.id = l.user_id
    LEFT JOIN monthly_comments c
        ON u.id = c.user_id
)

SELECT
    user_id,
    username,
    likes_given,
    comments_made,
    total_engagement,
    RANK() OVER (
        ORDER BY total_engagement DESC, user_id ASC
    ) AS engagement_rank
FROM user_engagement
ORDER BY engagement_rank;

-- O12.
-- Retrieve the hashtags that have been used in posts with the highest average
-- number of likes. Use a CTE to calculate the average likes for each
-- hashtag first.

WITH hashtag_engagement AS (
    SELECT
        t.id AS tag_id,
        t.tag_name,
        pt.photo_id,
        COUNT(l.photo_id) AS likes_count
    FROM tags t
    JOIN photo_tags pt
        ON t.id = pt.tag_id
    LEFT JOIN likes l
        ON pt.photo_id = l.photo_id
    GROUP BY
        t.id,
        t.tag_name,
        pt.photo_id
)

SELECT
    tag_id,
    tag_name,
    ROUND(AVG(likes_count), 2) AS avg_likes_per_photo,
    SUM(likes_count) AS total_likes,
    COUNT(*) AS total_photos
FROM hashtag_engagement
GROUP BY tag_id, tag_name
ORDER BY avg_likes_per_photo DESC
LIMIT 10;




-- O13.
-- Retrieve the users who have started following someone after being followed
-- by that person.
WITH mutual_follows AS (
    SELECT 
        f1.follower_id,
        f1.followee_id,
        f1.created_at
    FROM follows f1
    JOIN follows f2
        ON f1.follower_id = f2.followee_id
       AND f1.followee_id = f2.follower_id
),
ranked_follows AS (
    SELECT 
        follower_id,
        followee_id,
        created_at,
        ROW_NUMBER() OVER (
            PARTITION BY 
                CASE 
                    WHEN follower_id < followee_id THEN follower_id
                    ELSE followee_id
                END,
                CASE 
                    WHEN follower_id < followee_id THEN followee_id
                    ELSE follower_id
                END
            ORDER BY created_at
        ) AS rn
    FROM mutual_follows
)
SELECT DISTINCT
    u.id,
    u.username
FROM ranked_follows rf
JOIN users u
    ON u.id = rf.follower_id
WHERE rf.rn = 2
ORDER BY u.id;
    





/* =====================================================================
   SUBJECTIVE QUESTIONS
   ===================================================================== */

-- S1.
-- Based on user engagement and activity levels, which users would you
-- consider the most loyal or valuable? How would you reward or incentivize
-- these users?
WITH user_posts AS (
    SELECT user_id, COUNT(*) AS total_posts
    FROM photos
    GROUP BY user_id
),
user_likes AS (
    SELECT user_id, COUNT(*) AS likes_given
    FROM likes
    GROUP BY user_id
),
user_comments AS (
    SELECT user_id, COUNT(*) AS comments_made
    FROM comments
    GROUP BY user_id
),
likes_received AS (
    SELECT p.user_id, COUNT(*) AS likes_received
    FROM photos p
    JOIN likes l ON p.id = l.photo_id
    GROUP BY p.user_id
),
comments_received AS (
    SELECT p.user_id, COUNT(*) AS comments_received
    FROM photos p
    JOIN comments c ON p.id = c.photo_id
    GROUP BY p.user_id
)
SELECT
    u.id,
    u.username,
    up.total_posts,
    ul.likes_given,
    uc.comments_made,
    lr.likes_received,
    cr.comments_received,
    (
        up.total_posts * 2 +
        ul.likes_given +
        uc.comments_made * 2 +
        lr.likes_received * 3 +
        cr.comments_received * 3
    ) AS engagement_score
FROM users u
JOIN user_posts up ON u.id = up.user_id
JOIN user_likes ul ON u.id = ul.user_id
JOIN user_comments uc ON u.id = uc.user_id
JOIN likes_received lr ON u.id = lr.user_id
JOIN comments_received cr ON u.id = cr.user_id
ORDER BY engagement_score DESC;

-- S2.
-- For inactive users, what strategies would you recommend to re-engage them
-- and encourage them to start posting or engaging again?

WITH user_activity AS (
    SELECT user_id, created_dat AS activity_date
    FROM photos
    UNION ALL
    SELECT user_id, created_at AS activity_date
    FROM likes
	UNION ALL
    SELECT user_id, created_at AS activity_date
    FROM comments
),
last_activity AS (
    SELECT
	user_id,
	MAX(activity_date) AS last_active
    FROM user_activity
    GROUP BY user_id
)
SELECT
    u.id,
    u.username,
    la.last_active,
    DATEDIFF(CURDATE(), la.last_active) AS inactive_days,
    CASE
	WHEN la.last_active IS NULL THEN 'Never Active'
	WHEN DATEDIFF(CURDATE(), la.last_active) >= 90 THEN 'Highly Inactive'
	ELSE 'Inactive'
    END AS user_status
FROM users u
LEFT JOIN last_activity la
ON u.id = la.user_id
WHERE la.last_active IS NULL
OR DATEDIFF(CURDATE(), la.last_active) >= 30
ORDER BY inactive_days DESC;


-- S3.
-- Which hashtags or content topics have the highest engagement rates? How can
-- this information guide content strategy and ad campaigns?

WITH likes_count AS (
    SELECT
	photo_id,
	COUNT(*) AS total_likes
    FROM likes
    GROUP BY photo_id
),
comments_count AS (
    SELECT
	photo_id,
	COUNT(*) AS total_comments
    FROM comments
    GROUP BY photo_id
),
photo_engagement AS (
    SELECT
	p.id AS photo_id,
	COALESCE(l.total_likes, 0) AS likes,
	COALESCE(c.total_comments, 0) AS comments
    FROM photos p
    LEFT JOIN likes_count l
	ON p.id = l.photo_id
    LEFT JOIN comments_count c
	ON p.id = c.photo_id
)
SELECT
    t.tag_name,
    COUNT(DISTINCT pt.photo_id) AS total_posts,
    SUM(pe.likes) AS total_likes,
    SUM(pe.comments) AS total_comments,
    SUM(pe.likes + pe.comments) AS total_engagement,
    ROUND(
	AVG(pe.likes + pe.comments), 2
    ) AS avg_engagement_per_post
FROM photo_tags pt
JOIN tags t
ON pt.tag_id = t.id
JOIN photo_engagement pe
ON pt.photo_id = pe.photo_id
GROUP BY t.id, t.tag_name
ORDER BY avg_engagement_per_post desc;

-- S4.
-- Are there any patterns or trends in user engagement based on demographics
-- (age, location, gender) or posting times? How can these insights inform
-- targeted marketing campaigns?

WITH likes_cte AS (
    SELECT
        photo_id,
        COUNT(*) AS total_likes
    FROM likes
    GROUP BY photo_id
),
comments_cte AS (
    SELECT
        photo_id,
        COUNT(*) AS total_comments
    FROM comments
    GROUP BY photo_id
)
SELECT
    HOUR(p.created_dat) AS posting_hour,
    COUNT(p.id) AS total_posts,
    SUM(COALESCE(l.total_likes, 0)) AS total_likes,
    SUM(COALESCE(c.total_comments, 0)) AS total_comments,
    ROUND(
        AVG(
            COALESCE(l.total_likes, 0) +
            COALESCE(c.total_comments, 0)
        ), 2
    ) AS avg_engagement_per_post
FROM photos p
LEFT JOIN likes_cte l
    ON p.id = l.photo_id
LEFT JOIN comments_cte c
    ON p.id = c.photo_id
GROUP BY HOUR(p.created_dat)
ORDER BY avg_engagement_per_post DESC;

-- S5.
-- Based on follower counts and engagement rates, which users would be ideal
-- candidates for influencer marketing campaigns? How would you approach
-- and collaborate with these influencers?
WITH likes_cte AS (
    SELECT
        photo_id,
        COUNT(*) AS total_likes
    FROM likes
    GROUP BY photo_id
),

comments_cte AS (
    SELECT
        photo_id,
        COUNT(*) AS total_comments
    FROM comments
    GROUP BY photo_id
),

user_engagement AS (
    SELECT
        p.user_id,
        COUNT(DISTINCT p.id) AS total_posts,
        SUM(COALESCE(l.total_likes, 0)) AS total_likes,
        SUM(COALESCE(c.total_comments, 0)) AS total_comments
    FROM photos p
    LEFT JOIN likes_cte l
        ON p.id = l.photo_id
    LEFT JOIN comments_cte c
        ON p.id = c.photo_id
    GROUP BY p.user_id
),

influencer_data AS (
    SELECT
        u.id AS user_id,
        u.username,
        COUNT(DISTINCT f.follower_id) AS total_followers,
        ue.total_posts,
        ue.total_likes,
        ue.total_comments,
        ROUND(
            (ue.total_likes + ue.total_comments) /
            NULLIF(ue.total_posts, 0), 2
        ) AS avg_engagement
    FROM users u
    JOIN user_engagement ue
        ON u.id = ue.user_id
    LEFT JOIN follows f
        ON u.id = f.followee_id
    GROUP BY
        u.id,
        u.username,
        ue.total_posts,
        ue.total_likes,
        ue.total_comments
)
SELECT
    *,
    ROUND(
        avg_engagement / NULLIF(total_followers, 0) * 100, 2
    ) AS engagement_rate
FROM influencer_data
WHERE total_followers > 0
ORDER BY
    total_followers DESC,
    engagement_rate DESC;


-- S6.
-- Based on user behavior and engagement data, how would you segment the user
-- base for targeted marketing campaigns or personalized recommendations?
WITH user_posts AS (
    SELECT
        user_id,
        COUNT(*) AS total_posts
    FROM photos
    GROUP BY user_id
),

user_likes AS (
    SELECT
        user_id,
        COUNT(*) AS likes_given
    FROM likes
    GROUP BY user_id
),

user_comments AS (
    SELECT
        user_id,
        COUNT(*) AS comments_made
    FROM comments
    GROUP BY user_id
),

user_followers AS (
    SELECT
        followee_id AS user_id,
        COUNT(*) AS total_followers
    FROM follows
    GROUP BY followee_id
),

likes_received AS (
    SELECT
        p.user_id,
        COUNT(l.photo_id) AS total_likes_received
    FROM photos p
    LEFT JOIN likes l
        ON p.id = l.photo_id
    GROUP BY p.user_id
),

comments_received AS (
    SELECT
        p.user_id,
        COUNT(c.photo_id) AS total_comments_received
    FROM photos p
    LEFT JOIN comments c
        ON p.id = c.photo_id
    GROUP BY p.user_id
),

user_metrics AS (
    SELECT
        u.id AS user_id,
        u.username,
        COALESCE(p.total_posts, 0) AS total_posts,
        COALESCE(l.likes_given, 0) AS likes_given,
        COALESCE(c.comments_made, 0) AS comments_made,
        COALESCE(f.total_followers, 0) AS total_followers,
        COALESCE(lr.total_likes_received, 0) AS likes_received,
        COALESCE(cr.total_comments_received, 0) AS comments_received

    FROM users u

    LEFT JOIN user_posts p
        ON u.id = p.user_id

    LEFT JOIN user_likes l
        ON u.id = l.user_id

    LEFT JOIN user_comments c
        ON u.id = c.user_id

    LEFT JOIN user_followers f
        ON u.id = f.user_id

    LEFT JOIN likes_received lr
        ON u.id = lr.user_id

    LEFT JOIN comments_received cr
        ON u.id = cr.user_id
)

SELECT
    user_id,
    username,
    total_posts,
    likes_given,
    comments_made,
    total_followers,
    likes_received,
    comments_received,

    (likes_received + comments_received) AS total_engagement,

    CASE
        WHEN total_followers >= 100
             AND likes_received + comments_received >= 20
            THEN 'Influential Users'

        WHEN total_posts >= 5
             AND likes_received + comments_received >= 20
            THEN 'Highly Engaged Creators'

        WHEN total_posts >= 5
            THEN 'Content Creators'

        WHEN likes_given + comments_made >= 10
            THEN 'Active Interactors'

        WHEN total_posts + likes_given + comments_made = 0
            THEN 'Low Activity Users'

        ELSE 'Casual Users'
    END AS user_segment

FROM user_metrics
ORDER BY total_engagement DESC;


-- S7.
-- If data on ad campaigns (impressions, clicks, conversions) is available,
-- how would you measure their effectiveness and optimize future campaigns?
/*WITH campaign_funnel AS (
    SELECT
        e.campaign_id,

        SUM(CASE
            WHEN e.event_type = 'impression' THEN 1
            ELSE 0
        END) AS impressions,

        SUM(CASE
            WHEN e.event_type = 'click' THEN 1
            ELSE 0
        END) AS clicks,

        SUM(CASE
            WHEN e.event_type = 'conversion' THEN 1
            ELSE 0
        END) AS conversions

    FROM ad_events e
    GROUP BY e.campaign_id
)

SELECT
    c.id AS campaign_id,
    c.name AS campaign_name,

    COALESCE(cf.impressions, 0) AS impressions,
    COALESCE(cf.clicks, 0) AS clicks,
    COALESCE(cf.conversions, 0) AS conversions,

    ROUND(
        cf.clicks * 100.0 / NULLIF(cf.impressions, 0), 2
    ) AS CTR,

    ROUND(
        cf.conversions * 100.0 / NULLIF(cf.clicks, 0), 2
    ) AS conversion_rate,

    ROUND(
        cf.conversions * 100.0 / NULLIF(cf.impressions, 0), 2
    ) AS overall_conversion_rate

FROM ad_campaigns c

LEFT JOIN campaign_funnel cf
    ON c.id = cf.campaign_id

ORDER BY overall_conversion_rate DESC;*/


-- S8.
-- How can you use user activity data to identify potential brand ambassadors
-- or advocates who could help promote Instagram's initiatives or events?
SELECT *,
    total_likes + total_comments AS total_engagement,

    CASE
        WHEN total_followers >= 100
             AND total_likes + total_comments >= 20
            THEN 'Potential Brand Ambassador'
        WHEN total_likes + total_comments >= 20
            THEN 'Active Advocate'
        ELSE 'Regular User'
    END AS user_category

FROM (
    SELECT
        u.id AS user_id,
        u.username,

        (SELECT COUNT(*)
         FROM follows f
         WHERE f.followee_id = u.id) AS total_followers,

        (SELECT COUNT(*)
         FROM photos p
         WHERE p.user_id = u.id) AS total_posts,

        (SELECT COUNT(*)
         FROM likes l
         JOIN photos p ON p.id = l.photo_id
         WHERE p.user_id = u.id) AS total_likes,

        (SELECT COUNT(*)
         FROM comments c
         JOIN photos p ON p.id = c.photo_id
         WHERE p.user_id = u.id) AS total_comments

    FROM users u
) AS user_metrics

ORDER BY total_followers DESC, total_engagement DESC;


-- S9.
-- How would you approach this problem, if the objective and subjective
-- questions weren't given?

-- I do mention the query and the approach I used for the problem if the questions weren't mention in my DOC file.


-- S10.
-- Assuming there's a "User_Interactions" table tracking user engagements, how
-- can you update the "Engagement_Type" column to change all instances of
-- "Like" to "Heart" to align with Instagram's terminology?

/*UPDATE User_Interactions
SET Engagement_Type = 'Heart'
WHERE Engagement_Type = 'Like';*/

/* ===================================== END OF FILE ===================================== */
