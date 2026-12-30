# Olist Brazilian E-Commerce Analytics (ELT Pipeline & Power BI Dashboard)

An end-to-end e-commerce data analysis project built on the **Olist Brazilian E-Commerce** dataset. This project demonstrates a full **ELT pipeline**—ingesting raw CSV data into MySQL with Python, transforming and modeling a star schema in SQL, and visualizing key business insights in an interactive Power BI dashboard.

---

## Links & Resources
* **Dataset:** [Olist Brazilian E-Commerce Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
* **Interactive Dashboard (`.pbix`):** [Download Power BI Dashboard (Google Drive)](https://drive.google.com/drive/folders/1-nqCucLHyFL6-V_wpOMfNFzfCUrtCQ_R?usp=drive_link) *(Hosted externally due to GitHub's 25 MB web upload limit)*

---

## Dashboard Preview
![Olist E-Commerce Dashboard](images/dashboard_overview.png)

---

## Tech Stack
* **Data Ingestion:** Python (`pandas`, `SQLAlchemy`, `PyMySQL`)
* **Data Storage & Transformation:** MySQL (`olist_analysis`) — star schema modeling, data cleaning, and analytical SQL queries
* **Visualization & BI:** Power BI Desktop, DAX
* **Version Control:** Git & GitHub

---

## Architecture (ELT Pipeline)
1. **Extract:** Downloaded raw relational CSV files from the [Kaggle Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. **Load:** Used Python to ingest the raw CSV files directly into a MySQL database (`olist_analysis`).
3. **Transform:** Cleaned timestamps, engineered `fct_orders`, and built a star schema connecting `fct_orders`, `order_items`, `products`, `product_category_name_translation`, and `order_reviews`.
4. **Visualize:** Connected Power BI to MySQL, created reusable DAX measures (`_Measures` table)
---

## Repository Structure
```text
olist-ecommerce-analytics/
├── sql/
│   ├── analysis.sql
│   ├── cleaning.sql
│   └── fct_orders.sql
├── images/
│   └── dashboard_overview.png
├── load_raw.py
└── README.md
```

---

## Key Metrics (DAX Measures)
* **Total Orders:** `DISTINCTCOUNT(fct_orders[order_id])`
* **Total Revenue:** `SUM(fct_orders[total_order_value])`
* **Avg Order Value:** `DIVIDE([Total Revenue], [Total Orders], 0)`
* **Avg Review Score:** `AVERAGE(order_reviews[review_score])`
* **On-Time %:** Percentage of delivered orders arriving on or before the estimated delivery date.

---

## Key Findings
* **Late deliveries heavily impact customer satisfaction:** Orders delivered past their estimated date receive significantly lower review scores compared to on-time or early deliveries.
* **Strong seasonal growth:** Order volume and revenue show clear upward momentum across 2017–2018, with a sharp peak during the November 2017 Black Friday period. *(Note: Late-2018 records drop off due to the dataset's collection cutoff.)*
* **Geographic concentration:** Revenue is heavily concentrated in top states—led by **São Paulo (SP)**—while transit delays vary noticeably across regions.
* **Top-performing categories:** A core set of product categories (`health_beauty`, `watches_gifts`, `bed_bath_table`, `sports_leisure`, `computers_accessories`) drives a large share of marketplace revenue through both high-volume staples and higher-ticket items.

---

## Business Recommendations
1. **Prioritize logistics accuracy in high-delay states:** Adjust estimated delivery windows or partner with alternative carriers in states experiencing the highest late-delivery rates to protect review scores.
2. **Prepare inventory and fulfillment ahead of Q4 peaks:** Use November 2017 demand patterns to plan carrier capacity ahead of major seasonal promotions.
3. **Double down on top revenue categories:** Focus retention campaigns and faster shipping SLAs on high-revenue, high-volume product categories.

---

## How to Run Locally
1. Download the raw CSV files from the [Kaggle Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
2. Load the CSV files into your local MySQL server under the `olist_analysis` database.
3. Run the SQL scripts in `sql/` in order (`cleaning.sql` → `fct_orders.sql` → `analysis.sql`).
4. Download the `.pbix` file from the [Google Drive folder](https://drive.google.com/drive/folders/1-nqCucLHyFL6-V_wpOMfNFzfCUrtCQ_R?usp=drive_link), open it in **Power BI Desktop**, and update the data source settings to point to your local MySQL server.

---

*Built as a portfolio project showcasing ELT data engineering, SQL modeling, DAX analytics, and executive dashboard design.*
