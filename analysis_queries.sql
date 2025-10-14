-- ANALYTICAL QUERIES FOR RESUME
-- Demonstrate proficiency with advanced SQL features (CTEs, Window Functions, Complex Joins).

-- 1. COMPLEX AGGREGATION & CTE: Calculate total listening hours per Premium user.
-- Use a CTE to convert seconds to hours, then join with the Users table for filtering.
WITH UserListeningDuration AS (
    SELECT
        user_id,
        SUM(stream_duration_seconds) AS total_seconds
    FROM Streams
    GROUP BY user_id
)
SELECT
    U.username,
    (ULD.total_seconds / 3600.0) AS total_listening_hours,
    U.subscription_type
FROM Users U
JOIN UserListeningDuration ULD ON U.user_id = ULD.user_id
WHERE U.subscription_type = 'Premium'
ORDER BY total_listening_hours DESC;

---
-- 2. WINDOW FUNCTION: Rank Artists by Total Streams within their Country.
-- This query helps identify top regional talent by popularity.
SELECT
    A.name AS artist_name,
    A.country,
    COUNT(S.stream_id) AS total_streams,
    RANK() OVER (PARTITION BY A.country ORDER BY COUNT(S.stream_id) DESC) AS rank_in_country
FROM Streams S
JOIN Tracks T ON S.track_id = T.track_id
JOIN Albums AL ON T.album_id = AL.album_id
JOIN Artists A ON AL.artist_id = A.artist_id
GROUP BY A.artist_id, A.name, A.country
ORDER BY A.country, total_streams DESC;

---
-- 3. INTERACTION ANALYSIS (LEFT JOIN / NOT IN): Identify Top Tracks Added to Playlists but NOT Streamed.
-- This is a key metric for evaluating the effectiveness of a recommendation or curation engine.
SELECT
    T.title AS track_title,
    A.name AS artist_name,
    COUNT(PT.playlist_track_id) AS times_added_to_playlist
FROM PlaylistTracks PT
JOIN Tracks T ON PT.track_id = T.track_id
JOIN Albums AL ON T.album_id = AL.album_id
JOIN Artists A ON AL.artist_id = A.artist_id
WHERE T.track_id NOT IN (
    SELECT DISTINCT track_id FROM Streams
)
GROUP BY T.track_id, T.title, A.name
ORDER BY times_added_to_playlist DESC
LIMIT 5;

---
-- 4. TIME SERIES ANALYSIS & DATE FUNCTIONS: Calculate Month-over-Month (MoM) New User Registration Growth.
-- Uses `DATE_TRUNC` and window functions (`LAG`) for comparison over time.
WITH MonthlyRegistrations AS (
    SELECT
        DATE_TRUNC('month', registration_date)::DATE AS registration_month,
        COUNT(user_id) AS new_users_count
    FROM Users
    GROUP BY 1
),
MoMAnalysis AS (
    SELECT
        registration_month,
        new_users_count,
        LAG(new_users_count, 1, 0) OVER (ORDER BY registration_month) AS previous_month_count
    FROM MonthlyRegistrations
)
SELECT
    registration_month,
    new_users_count,
    previous_month_count,
    CASE
        WHEN previous_month_count = 0 THEN 'N/A (First Month)'
        ELSE ROUND(CAST( (new_users_count - previous_month_count) AS NUMERIC) / previous_month_count * 100, 2) || '%'
    END AS mom_growth_rate
FROM MoMAnalysis
ORDER BY registration_month;

---
-- 5. KPI REPORTING: Aggregate core streaming KPIs for Dashboard Visualization.
-- Focuses on metrics important for subscription conversion and content health.
SELECT
    U.subscription_type,
    COUNT(DISTINCT S.user_id) AS active_users,
    COUNT(S.stream_id) AS total_streams,
    SUM(S.stream_duration_seconds) / 3600.0 AS total_listening_hours,
    ROUND(AVG(S.stream_duration_seconds), 2) AS avg_stream_duration_seconds
FROM Streams S
JOIN Users U ON S.user_id = U.user_id
GROUP BY U.subscription_type
ORDER BY total_listening_hours DESC;

---
-- 6. HYPOTHETICAL A/B TEST: Compare Average Track Duration by User Cohort
-- Measures if newer users (post-launch date) engage differently with content length.
WITH UserCohorts AS (
    SELECT
        user_id,
        CASE
            WHEN registration_date < '2024-03-01' THEN 'Early Adopters'
            ELSE 'Post-Launch Users'
        END AS user_cohort
    FROM Users
)
SELECT
    UC.user_cohort,
    ROUND(AVG(T.duration_seconds), 2) AS avg_track_duration_listened,
    ROUND(AVG(S.stream_duration_seconds), 2) AS avg_actual_stream_duration
FROM Streams S
JOIN UserCohorts UC ON S.user_id = UC.user_id
JOIN Tracks T ON S.track_id = T.track_id
GROUP BY UC.user_cohort;
