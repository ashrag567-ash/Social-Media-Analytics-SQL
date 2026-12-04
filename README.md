# Social Media Analytics Using SQL

**SQL | MySQL | Data Analytics | Business Insights**

## 📌 Project Overview

This project focuses on analysing social media user data to understand user behaviour, engagement patterns, content performance, and follower relationships.

Taking the role of a Data Analyst working with a marketing team at Meta, the objective was to analyse Instagram user data and develop data-driven recommendations to improve user engagement, retention, and acquisition.

The analysis was performed using SQL (MySQL), covering both technical queries and business-oriented questions.

## 🎯 Business Objectives

- Understand user activity and engagement levels.
- Identify inactive users and opportunities for re-engagement.
- Analyse hashtag performance and content popularity.
- Identify valuable users and potential influencers.
- Understand follower and following relationships.
- Develop recommendations for targeted marketing campaigns.

## 🗄️ Database Schema

The project uses seven relational tables:

| Table | Description |
|---|---|
| `users` | Stores user information |
| `photos` | Contains user-uploaded posts |
| `likes` | Records user likes on posts |
| `comments` | Stores comments on posts |
| `follows` | Tracks follower relationships |
| `tags` | Contains available hashtags |
| `photo_tags` | Connects photos with hashtags |

**Database relationships:**
- One user can upload multiple photos.
- One photo can receive multiple likes and comments.
- Users can follow other users.
- Photos and tags have a many-to-many relationship through `photo_tags`.

## 🛠️ Technical Skills Used

- SQL Joins (INNER JOIN, LEFT JOIN, SELF JOIN)
- Aggregate Functions (COUNT, SUM, AVG)
- GROUP BY and HAVING
- Subqueries and Correlated Subqueries
- Common Table Expressions (CTEs)
- Window Functions (RANK, PARTITION BY)
- CASE Statements
- EXISTS and NOT EXISTS
- Date and Time Functions
- Data Cleaning and Validation

## 📊 Key Analysis Areas

1. **User Engagement Analysis** – Analysed user activity, posts, likes, and comments.
2. **Content Performance** – Examined post engagement and average likes.
3. **Hashtag Analysis** – Identified popular hashtags and their engagement.
4. **Influencer Analysis** – Evaluated users based on followers and engagement.
5. **User Retention** – Identified inactive users and users who never liked a post.
6. **Marketing Insights** – Developed recommendations for user segmentation and targeted campaigns.

## 📈 Key Findings

The analysis revealed several useful insights:

- 43% of users were creators with three or more posts.
- 13% of users were fully inactive.
- 23 users had never liked a post.
- The hashtag `#dreamy` recorded an average of 35.75 likes.
- The average number of tags per photo was 2.6368.

These findings helped identify opportunities to improve engagement, retain inactive users, and promote high-performing content.

## 💡 Business Recommendations

- Reward highly engaged users through recognition and exclusive features.
- Re-engage inactive users through personalised notifications.
- Use high-performing hashtags to guide content and advertising strategies.
- Collaborate with creators who demonstrate strong follower counts and engagement.
- Segment users based on their activity and engagement patterns.
- Track campaign performance using metrics such as CTR, conversion rate, and CPA when campaign data is available.

## ⚠️ Project Limitations

- Demographic information such as age, location, and gender was unavailable.
- The database contained photo data but no separate video or reel information.
- Advertising metrics such as impressions, clicks, and conversions were unavailable.
- Engagement analysis was limited to the available likes and comments data.

## 🚀 Future Improvements

- Build an interactive dashboard using Power BI or Tableau.
- Incorporate demographic and content-type information.
- Include advertising campaign performance data.
- Extend the analysis using a larger dataset.

## 👨‍💻 Author

**Md Ashraf**

Aspiring Data Analyst | SQL | Excel | Data Analytics

This project demonstrates my ability to use SQL to analyse relational data, solve business problems, and translate findings into actionable recommendations.

**Project:** Social Media Analytics Using SQL

