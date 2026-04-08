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

USE ipl_analysis;
SELECT 'batting_auction' as table_name, COUNT(*) as total_rows FROM batting_auction
UNION ALL
SELECT 'bowling_auction', COUNT(*) as total_rows FROM bowling_auction;

USE ipl_analysis;

CREATE OR REPLACE VIEW powerplay_stats AS
SELECT 
    batter,
    COUNT(*) as balls_faced,
    SUM(batsman_runs) as runs,
    ROUND(SUM(batsman_runs)*100.0/COUNT(*),2) as powerplay_sr
FROM deliveries
WHERE `over` BETWEEN 1 AND 6
GROUP BY batter
HAVING balls_faced >= 50
ORDER BY powerplay_sr DESC;

CREATE OR REPLACE VIEW death_over_bowlers AS
SELECT 
    bowler,
    COUNT(*) as balls_bowled,
    SUM(total_runs) as runs_conceded,
    SUM(is_wicket) as wickets,
    ROUND(SUM(total_runs)*6.0/COUNT(*),2) as death_economy
FROM deliveries
WHERE `over` BETWEEN 17 AND 20
GROUP BY bowler
HAVING balls_bowled >= 60
ORDER BY death_economy ASC;

SELECT 'All views created!' as status;

USE ipl_analysis;

-- Orange Cap: Top scorer per season
CREATE OR REPLACE VIEW orange_cap AS
SELECT season, batter, total_runs
FROM (
    SELECT 
        d.season,
        d.batter,
        SUM(d.batsman_runs) as total_runs,
        ROW_NUMBER() OVER (PARTITION BY d.season ORDER BY SUM(d.batsman_runs) DESC) as rn
    FROM deliveries d
    GROUP BY d.season, d.batter
) ranked
WHERE rn = 1;

-- Purple Cap: Top wicket taker per season
CREATE OR REPLACE VIEW purple_cap AS
SELECT season, bowler, total_wickets
FROM (
    SELECT 
        d.season,
        d.bowler,
        COUNT(*) as total_wickets,
        ROW_NUMBER() OVER (PARTITION BY d.season ORDER BY COUNT(*) DESC) as rn
    FROM deliveries d
    WHERE d.dismissal_kind NOT IN ('none', 'run out', 'retired hurt')
    GROUP BY d.season, d.bowler
) ranked
WHERE rn = 1;

SELECT 'Cap views created!' as status;

USE ipl_analysis;

CREATE OR REPLACE VIEW season_champions AS
SELECT 
    season,
    winner as champion
FROM matches
WHERE match_type = 'Final'
AND winner != 'No Result';

USE ipl_analysis;

SELECT season, winner
FROM matches
WHERE match_type = 'Final'
AND winner != 'No Result'
ORDER BY season;

USE ipl_analysis;

CREATE OR REPLACE VIEW boundary_stats AS
SELECT 
    batter,
    SUM(CASE WHEN batsman_runs = 6 THEN 1 ELSE 0 END) as sixes,
    SUM(CASE WHEN batsman_runs = 4 THEN 1 ELSE 0 END) as fours,
    SUM(CASE WHEN batsman_runs IN (4,6) THEN 1 ELSE 0 END) as total_boundaries
FROM deliveries
GROUP BY batter
ORDER BY sixes DESC;

CREATE OR REPLACE VIEW wicket_types AS
SELECT 
    dismissal_kind,
    COUNT(*) as total_wickets
FROM deliveries
WHERE dismissal_kind != 'none'
GROUP BY dismissal_kind
ORDER BY total_wickets DESC;

CREATE OR REPLACE VIEW season_top_scorer AS
SELECT 
    season,
    batter,
    SUM(batsman_runs) as runs
FROM deliveries
GROUP BY season, batter
ORDER BY season, runs DESC;

CREATE OR REPLACE VIEW team_squad_value AS
SELECT 
    m.team1 as team,
    COUNT(DISTINCT b.batter) as players_valued,
    ROUND(AVG(b.auction_value_cr), 2) as avg_player_value,
    ROUND(SUM(b.auction_value_cr), 2) as total_squad_value
FROM batting_auction b
JOIN deliveries d ON b.batter = d.batter
JOIN matches m ON d.match_id = m.id
GROUP BY m.team1
ORDER BY total_squad_value DESC;

CREATE OR REPLACE VIEW value_for_money AS
SELECT 
    b.batter,
    b.total_runs,
    b.strike_rate,
    b.batting_avg,
    b.auction_value_cr,
    ROUND(b.total_runs / b.auction_value_cr, 2) as runs_per_crore
FROM batting_auction b
WHERE b.auction_value_cr > 0
ORDER BY runs_per_crore DESC;

CREATE OR REPLACE VIEW best_bowling_match AS
SELECT 
    d.match_id,
    d.season,
    d.bowler,
    COUNT(*) as wickets_in_match,
    SUM(d.total_runs) as runs_given
FROM deliveries d
WHERE d.dismissal_kind NOT IN ('none', 'run out', 'retired hurt')
GROUP BY d.match_id, d.season, d.bowler
ORDER BY wickets_in_match DESC;

CREATE OR REPLACE VIEW bowling_stats_clean AS
SELECT * FROM bowling_stats
WHERE overs_bowled >= 10
AND economy > 0;

CREATE OR REPLACE VIEW bowling_averages AS
SELECT 
    bowler,
    wickets,
    runs_conceded,
    overs_bowled,
    economy,
    ROUND(runs_conceded / NULLIF(wickets, 0), 2) as bowling_avg
FROM bowling_stats
WHERE overs_bowled >= 20
AND wickets > 0;

USE ipl_analysis;

CREATE OR REPLACE VIEW best_bowling_match AS
SELECT 
    d.bowler,
    d.season,
    SUM(CASE WHEN d.dismissal_kind NOT IN 
        ('none','run out','retired hurt') 
        THEN 1 ELSE 0 END) as wickets_in_match,
    SUM(d.total_runs) as runs_given,
    d.match_id
FROM deliveries d
GROUP BY d.match_id, d.bowler, d.season
HAVING wickets_in_match >= 3
AND runs_given > 0
ORDER BY wickets_in_match DESC, runs_given ASC;

CREATE OR REPLACE VIEW bowling_stats_clean AS
SELECT * FROM bowling_stats
WHERE overs_bowled >= 30
AND economy > 0
AND wickets >= 20;

CREATE OR REPLACE VIEW bowling_averages AS
SELECT 
    bowler,
    wickets,
    runs_conceded,
    overs_bowled,
    economy,
    ROUND(runs_conceded / NULLIF(wickets, 0), 2) as bowling_avg
FROM bowling_stats
WHERE overs_bowled >= 50
AND wickets >= 20
AND economy > 0
AND economy < 15;

CREATE OR REPLACE VIEW team_squad_value AS
SELECT 
    d.batting_team as team,
    COUNT(DISTINCT b.batter) as players_valued,
    ROUND(AVG(b.auction_value_cr), 2) as avg_player_value,
    ROUND(SUM(b.auction_value_cr), 2) as total_squad_value
FROM batting_auction b
JOIN deliveries d ON b.batter = d.batter
GROUP BY d.batting_team
ORDER BY total_squad_value DESC;