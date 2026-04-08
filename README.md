# 🏏 IPL Data Analysis Project (2008–2024)

![IPL Banner](screenshots/page1_tournament_overview.png)

## 📌 Project Overview
An end-to-end data analytics project built on real IPL cricket data spanning 17 seasons (2008–2024). This project covers the complete data analytics pipeline — from raw data collection to an interactive Power BI dashboard — using Python, MySQL, and Power BI.

## 🎯 Objectives
- Clean and transform 2,60,920 ball-by-ball IPL deliveries using Python
- Engineer batting and bowling statistics (strike rate, economy, average)
- Store structured data in MySQL with analytical views
- Build a Linear Regression-based auction value predictor
- Create a 4-page interactive Power BI dashboard

## 🛠️ Tech Stack
| Tool | Purpose |
|------|---------|
| Python (pandas, numpy) | Data cleaning and feature engineering |
| scikit-learn | Auction value prediction model |
| MySQL | Data storage and analytical queries |
| Power BI | Interactive dashboard |
| SQLAlchemy | Python to MySQL data loading |

## 📁 Project Structure
IPL-Data-Analysis/
├── data/                          # Raw and cleaned datasets
│   ├── matches.csv
│   ├── deliveries.csv
│   └── cleaned/                   # Processed files
├── notebooks/
│   └── ipl_analysis.ipynb    # Complete analysis — cleaning, EDA, auction predictor
├── sql/
│   └── ipl_queries.sql            # All SQL queries and views
└── screenshots/                   # Dashboard screenshots

## 📊 Dashboard Pages

### Page 1 — Tournament Overview
![Tournament Overview](screenshots/page1_tournament_overview.png)
- 6 KPI cards covering total matches, runs, wickets, seasons
- IPL Champions by Season table
- Run scoring trend across all seasons
- Most successful teams, venues, and Player of Match leaders

### Page 2 — Batting Analysis
![Batting Analysis](screenshots/page2_batting_analysis.png)
- Top run scorers of all time
- Powerplay specialists and six-hitting kings
- Strike Rate vs Batting Average scatter plot
- Orange Cap winners by season

### Page 3 — Bowling Analysis
![Bowling Analysis](screenshots/page3_bowling_analysis.png)
- All-time leading wicket takers
- Economy rate of elite bowlers
- Death over specialists
- Wicket distribution by type
- Purple Cap winners by season

### Page 4 — Auction Predictor
![Auction Predictor](screenshots/page4_auction_predictor.png)
- ML-predicted auction values for 224 batters and 236 bowlers
- Best value for money players
- Team squad value comparison
- Player search with individual stat cards

## 🔍 Key Insights
- **Mumbai Indians** are the most successful team with 144 wins
- Teams choosing to **field first** after winning the toss win **53.86%** of matches
- **V Kohli** leads all-time run scorers with 8,014 career IPL runs
- **YS Chahal** leads wicket takers with 205 career wickets
- Average runs per match grew from **309 (2008) to 366 (2024)**
- **62%** of IPL wickets are caught dismissals
- **SP Narine** is predicted as the most valuable bowler at ₹17.42 Cr

## 🚀 How to Run This Project

### Prerequisites
```bash
pip install pandas numpy scikit-learn sqlalchemy mysql-connector-python jupyter
```

### Steps
1. Clone this repository
```bash
git clone https://github.com/aditya-svj/IPL-Data-Analysis.git
```
2. Open `notebooks/phase2_cleaning.ipynb` and run all cells
3. Set up MySQL database:
```sql
CREATE DATABASE ipl_analysis;
```
4. Update MySQL credentials in the notebook and run phase2 to load data
5. Run SQL queries from `sql/ipl_queries.sql` in MySQL Workbench
6. Open `notebooks/phase4_auction_predictor.ipynb` and run all cells
7. Connect Power BI to MySQL and open the dashboard

## 📈 Dataset
- **Source:** Kaggle — IPL Complete Dataset (2008–2024)
- **matches.csv:** 1,095 rows, 20 columns
- **deliveries.csv:** 2,60,920 rows, 17 columns

## 🤝 Connect
- GitHub: [@aditya-svj](https://github.com/aditya-svj)