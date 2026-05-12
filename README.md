# 🇮🇳 India POI Intelligence

**SQL-based analysis of 400,000+ real-world Points of Interest across India using OpenStreetMap data.**

---

## 📌 About the Project

This project analyses **Points of Interest (POIs)** across India — including amenities, leisure spots, and buildings — using **MySQL** for structured querying and **Python** for data preprocessing.

The goal is to answer real business questions about India's infrastructure using SQL concepts like `GROUP BY`, `JOINs`, `CASE WHEN`, window functions, and subqueries.

---

## 📊 Dataset

| Detail | Description |
|--------|------------|
| **Source** | [Kaggle — Buildings & Amenities All Around India](https://www.kaggle.com/datasets/jyotsnasweedle/buildings-amenities-all-over-india) |
| **Original Data** | OpenStreetMap (via Geofabrik) |
| **Files** | `amenity.csv`, `leisure.csv`, `building.csv` |
| **Total POIs** | ~400,000+ (after sampling buildings to 100K) |

> **Note:** Raw CSV files are not included in this repository due to size constraints. Download them from the Kaggle link above and place them in the `Dataset/` folder.

---

## 🛠️ Tools Used

| Tool | Purpose |
|------|---------|
| **Python 3** | Data preprocessing and loading |
| **Pandas** | Data cleaning, exploration, transformation |
| **MySQL** | Database and SQL queries |
| **MySQL Workbench** | Running and testing queries |
| **Jupyter Notebook** | Documenting the preprocessing workflow |

---

## 🗄️ Database Schema

Database: `poi_intelligence`

```
┌─────────────────────┐     ┌─────────────────────┐     ┌─────────────────────┐
│      amenity         │     │      leisure         │     │      building        │
├─────────────────────┤     ├─────────────────────┤     ├─────────────────────┤
│ node_id    BIGINT PK│     │ node_id    BIGINT PK│     │ node_id    BIGINT PK│
│ name       VARCHAR  │     │ name       VARCHAR  │     │ name       VARCHAR  │
│ amenity_type VARCHAR│     │ leisure_type VARCHAR│     │ building_type VARCHAR│
│ longitude  DECIMAL  │     │ longitude  DECIMAL  │     │ longitude  DECIMAL  │
│ latitude   DECIMAL  │     │ latitude   DECIMAL  │     │ latitude   DECIMAL  │
└─────────────────────┘     └─────────────────────┘     └─────────────────────┘
```

---

## ❓ Business Questions Answered

| # | Question | SQL Concepts |
|---|----------|-------------|
| Q1 | What are the top 10 most common amenity types across India? | `GROUP BY`, `COUNT`, `ORDER BY`, `LIMIT` |
| Q2 | What percentage of total POIs does each amenity category represent? | `GROUP BY`, `COUNT`, derived column |
| Q3 | How does healthcare infrastructure compare to food infrastructure? | `CASE WHEN`, conditional aggregation |
| Q4 | What are the top 5 leisure categories across India? | `GROUP BY`, `COUNT`, `LIMIT` |
| Q5 | Which POI types appear in both amenity and leisure tables? | `INNER JOIN` |
| Q6 | Rank all amenity types by count using window functions | `RANK()`, `OVER()` |
| Q7 | What is the running total of POIs ordered by category frequency? | `SUM() OVER()`, cumulative window |
| Q8 | Find amenity types that have above-average POI count | Subquery, `HAVING` |
| Q9 | Categorize all amenities into broader groups (Healthcare, Education, etc.) | `CASE WHEN`, `GROUP BY` |
| Q10 | Combined total POI count across all 3 tables by type | `UNION ALL`, `GROUP BY` |

---

## 📈 Key Insights

- 🏥 **Hospital is the #1 amenity type** across India with **54,091 POIs** — far ahead of places of worship (32,213) and restaurants (27,403).
- ⚕️ **Healthcare dominates Food infrastructure 2.4:1** — 89,189 healthcare POIs vs 36,937 food POIs, showing India's strong medical footprint in OSM data.
- 🏛️ **Top 5 amenities** — Hospital, Place of Worship, Restaurant, Clinic, Bank — together account for the majority of all POIs.
- 🌳 **Parks lead leisure** categories, followed by pitches and playgrounds.
- 💰 **Finance sector** (banks + ATMs + post offices) has **31,166 POIs**, ranking 4th across all sectors.
- 📊 **Sector-wise breakdown**: Healthcare (89K) > Other (56K) > Food (37K) > Finance (31K) > Education (19K) > Transport (11K).
- 🔁 **Overlapping POI types** exist between amenity and leisure tables, revealing tagging inconsistencies in OSM data.
- 📈 The **above-average amenity types** are dominated by healthcare and religious infrastructure, confirming India's infrastructure priorities.

---

## 📊 Query Results (Sample Data)

*Instead of image screenshots, here are the actual data results from our top queries (full raw output is available in `outputs/query_results.txt`):*

### Q1: Top 10 Amenity Types
| Amenity Type | Total Count |
|--------------|-------------|
| hospital | 54,091 |
| place_of_worship | 32,213 |
| restaurant | 27,403 |
| clinic | 21,366 |
| bank | 17,810 |
| atm | 11,164 |
| school | 9,609 |
| college | 7,233 |
| fuel | 6,817 |
| dentist | 5,328 |

### Q3: Healthcare vs Food Infrastructure
| Sector | Total POIs |
|--------|------------|
| Healthcare | 89,189 |
| Food | 36,937 |

### Q9: Sector-wise Breakdown
| Sector | Total POIs |
|--------|------------|
| Healthcare | 89,189 |
| Other | 56,283 |
| Food | 36,937 |
| Finance | 31,166 |
| Education | 18,579 |
| Transport | 10,969 |

---

## 📂 Project Structure

```
india-poi-intelligence/
│
├── Dataset/                          # Raw + cleaned CSVs (not in repo)
│   ├── amenity.csv                   # Download from Kaggle
│   ├── leisure.csv
│   ├── building.csv
│   ├── amenity_clean.csv             # Generated by preprocessing
│   ├── leisure_clean.csv
│   └── building_clean.csv
│
├── sql/
│   ├── 01_create_database.sql        # Create the MySQL database
│   ├── 02_create_tables.sql          # Create all 3 tables
│   └── 03_analysis_queries.sql       # All 10 analysis queries
│
├── preprocessing/
│   ├── data_preprocessing.ipynb      # Data cleaning notebook
│   └── load_data.py                  # Load cleaned CSVs into MySQL
│
├── outputs/                          # Screenshots of query results
│
├── .gitignore
└── README.md
```

---

## 🚀 How to Run

### Step 1: Download the Dataset
Download the 3 CSV files from [Kaggle](https://www.kaggle.com/datasets/jyotsnasweedle/buildings-amenities-all-over-india) and place them in the `Dataset/` folder.

### Step 2: Preprocess the Data
Open and run `preprocessing/data_preprocessing.ipynb` in Jupyter Notebook. This will:
- Load and explore all 3 datasets
- Sample building.csv to 100,000 rows
- Clean, transform, and export cleaned CSVs

### Step 3: Set Up MySQL
Run the following SQL files in **MySQL Workbench** (in order):
1. `sql/01_create_database.sql` — creates the database
2. `sql/02_create_tables.sql` — creates the 3 tables

### Step 4: Load Data into MySQL
```bash
# Install the MySQL connector (if not already installed)
pip install mysql-connector-python

# Update the password in load_data.py, then run:
cd preprocessing
python load_data.py
```

### Step 5: Run Analysis Queries
Open `sql/03_analysis_queries.sql` in MySQL Workbench and run each query to see the results.

---

## 👩‍💻 Author

**Khushi Bhagat**

---

## 📄 License

This project is for educational and portfolio purposes only.  
The dataset is sourced from OpenStreetMap and is available under the [Open Database License (ODbL)](https://www.openstreetmap.org/copyright).
