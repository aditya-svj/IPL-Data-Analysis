USE ipl_analysis;

-- Table 1: Matches
CREATE TABLE IF NOT EXISTS matches (
    id INT PRIMARY KEY,
    season INT,
    city VARCHAR(100),
    date DATE,
    match_type VARCHAR(50),
    player_of_match VARCHAR(100),
    venue VARCHAR(150),
    team1 VARCHAR(100),
    team2 VARCHAR(100),
    toss_winner VARCHAR(100),
    toss_decision VARCHAR(10),
    winner VARCHAR(100),
    result VARCHAR(50),
    result_margin FLOAT,
    target_runs FLOAT,
    target_overs FLOAT,
    super_over VARCHAR(5),
    method VARCHAR(50),
    umpire1 VARCHAR(100),
    umpire2 VARCHAR(100)
);

-- Table 2: Deliveries
CREATE TABLE IF NOT EXISTS deliveries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT,
    inning INT,
    batting_team VARCHAR(100),
    bowling_team VARCHAR(100),
    over_num INT,
    ball INT,
    batter VARCHAR(100),
    bowler VARCHAR(100),
    non_striker VARCHAR(100),
    batsman_runs INT,
    extra_runs INT,
    total_runs INT,
    extras_type VARCHAR(50),
    is_wicket INT,
    player_dismissed VARCHAR(100),
    dismissal_kind VARCHAR(50),
    fielder VARCHAR(100),
    season INT,
    date DATE,
    venue VARCHAR(150),
    city VARCHAR(100)
);

-- Table 3: Batting Stats
CREATE TABLE IF NOT EXISTS batting_stats (
    batter VARCHAR(100) PRIMARY KEY,
    total_runs INT,
    balls_faced INT,
    dismissals INT,
    strike_rate FLOAT,
    batting_avg FLOAT
);

-- Table 4: Bowling Stats
CREATE TABLE IF NOT EXISTS bowling_stats (
    bowler VARCHAR(100) PRIMARY KEY,
    runs_conceded INT,
    balls_bowled INT,
    wickets INT,
    overs_bowled FLOAT,
    economy FLOAT
);

USE ipl_analysis;

SELECT 'matches' as table_name, COUNT(*) as total_rows FROM matches
UNION ALL
SELECT 'deliveries', COUNT(*) FROM deliveries
UNION ALL
SELECT 'batting_stats', COUNT(*) FROM batting_stats
UNION ALL
SELECT 'bowling_stats', COUNT(*) FROM bowling_stats;

USE ipl_analysis;

SELECT winner, COUNT(*) as wins
FROM matches
WHERE winner != 'No Result'
GROUP BY winner
ORDER BY wins DESC
LIMIT 10;

SELECT 
    toss_decision,
    COUNT(*) as total_matches,
    SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) as toss_winner_won,
    ROUND(SUM(CASE WHEN toss_winner = winner THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as win_percentage
FROM matches
WHERE winner != 'No Result'
GROUP BY toss_decision;

SELECT 
    batter,
    total_runs,
    balls_faced,
    strike_rate,
    batting_avg,
    dismissals
FROM batting_stats
ORDER BY total_runs DESC
LIMIT 10;

SELECT 
    bowler,
    wickets,
    overs_bowled,
    economy,
    runs_conceded
FROM bowling_stats
ORDER BY wickets DESC
LIMIT 10;

SELECT 
    season,
    COUNT(DISTINCT match_id) as matches_played,
    SUM(total_runs) as total_runs_scored,
    ROUND(SUM(total_runs) / COUNT(DISTINCT match_id), 0) as avg_runs_per_match
FROM deliveries
GROUP BY season
ORDER BY season;