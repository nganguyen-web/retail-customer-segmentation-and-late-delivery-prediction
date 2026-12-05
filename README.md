# Retail Customer Segmentation & Late-Shipment Risk Prediction
An end-to-end retail data analytics project combining **SQLite** and **Python** to identify high-value customer tiers (K-Means Clustering) and uncover key operational drivers of delivery delays (Logistic Regression &amp; Decision Tree).

---

## 1. Business Problem
Retail businesses face two core challenges in maximizing profitability and customer satisfaction:
1. **Customer Retention & Targeting:** Treating all customers uniformly wastes marketing spend. How can we group customers based on purchasing frequency, volume, and spend to tailor retention strategies?
2. **Fulfillment Reliability:** **22.58%** of delivered orders in the dataset experienced late shipping. Which operational, inventory, or seasonal factors drive these delays, and how can we proactively flag at-risk orders?

---

## 2. Dataset & Tech Stack
* **Database:** A relational SQLite database containing **17,000 initial retail orders** across three tables (customers, orders, order_items). After filtering for delivered orders, **13,500 orders** and **1,869 active customers** were retained for analysis.
* **Data Extraction & Feature Engineering:** SQL (CTEs, aggregations, date/time features).
* **Machine Learning & Analytics (Python):** `pandas`, `numpy`, `scikit-learn` (StandardScaler, K-Means, Logistic Regression, Decision Tree), `matplotlib`.

---

## 3. Key Findings & Results

### Part A: Customer Segmentation (K-Means Clustering)
* Evaluated k = 2 to 5 clusters using **Silhouette Score**; k = 2 achieved the highest separation (**0.7009**).
* Identified a strong positive correlation (**r = 0.8381**) between order frequency and total spend.

| Segment | Customer Count | Avg. Orders | Avg. Units Purchased | Avg. Total Spend |
| :--- | :---: | :---: | :---: | :---: |
| **Cluster 0: Standard Buyers** | 1,502 (80.4%) | 5.45 | 47.19 | \$29,041.35 |
| **Cluster 1: High-Value VIPs** | 367 (19.6%) | 14.49 | 396.78 | \$249,187.76 |

> **Insight:** **High-value customers** account for **only 19.6%** of the customer base but contribute **approximately 67.7% of total spending**, with an **average spend 8.58 times higher** than that of standard buyers. This concentration highlights the importance of targeted retention and differentiated customer engagement strategies.

---

### Part B: Late-Shipment Prediction (Classification)
* Used a **chronological 75/25 train-test split** (10,125 train / 3,375 test orders) to prevent data leakage.
* Compared **Majority-Class Baseline**, **Logistic Regression**, and **Constrained Decision Tree (`max_depth=5`)**:

| Model | Accuracy | Precision | Recall | F1-Score |
| :--- | :---: | :---: | :---: | :---: |
| Majority-Class Baseline | 78.28% | 0.0000 | 0.0000 | 0.0000 |
| Logistic Regression | **78.40%** | **0.5097** | 0.1432 | 0.2236 |
| Decision Tree (`max_depth=5`) | 77.54% | 0.4595 | **0.1937** | **0.2726** |

* **Key Predictors and Operational Risk Factors of Late Shipping:**
  1. **Warehouse Load Index (`warehouse_load_index`):** The strongest predictor across both models (Decision Tree feature importance: **50.6%**; Logistic Regression coef: **+0.715**).
  2. **Inventory Risk Flag (`inventory_risk_flag`):** Orders flagged with inventory risk are substantially more likely to ship late (Decision Tree importance: **35.4%**).
  3. **Peak Seasonality & Fulfillment Center:** Late rates spike in **November (31.57%)** and **December (28.84%)**, with the **Albany** center showing the highest delay rate (**25.47%**).
 
* **Model Evaluation & Limitations**
  * Although **Logistic Regression** achieved the **highest accuracy (78.40%)**, its improvement over the **majority-class baseline** was **marginal (+0.12 percentage points).**
  * The **Decision Tree** achieved **higher recall (19.37%)** and **F1-score (0.2726)**, making it **comparatively more suitable** for identifying **at-risk orders** when missed late shipments are costly.
  * However, both models demonstrated **limited sensitivity to late shipments**, highlighting the challenges of **class imbalance.** Their current performance supports exploratory risk analysis rather than immediate production deployment.
  * **Future improvements** could include **class weighting, decision threshold optimization, additional operational features, and time-series cross-validation.**

---

## 4. Business Recommendations
1. **VIP Loyalty & Retention Program:** Dedicate account management and exclusive perks to **Cluster 1 (367 VIPs)** to protect core revenue, while using targeted cross-sell campaigns to move high-frequency Cluster 0 buyers upward.
2. **Dynamic Warehouse Capacity Scaling:** Implement automated alerts when `warehouse_load_index` crosses critical thresholds and pre-allocate temporary staffing in **November–December**, prioritizing the **Albany** fulfillment center.
3. **Proactive Inventory Risk Buffering:** Trigger earlier stock replenishment or set realistic delivery expectations at checkout when `inventory_risk_flag = 1`.

| Business Strategy |	Evaluation Metrics |
| :--- | :---: |
| **VIP Loyalty & Retention** |	Customer retention rate, repeat purchase rate, revenue per customer |
| **Warehouse Capacity Scaling** | Late-shipment rate, on-time delivery rate, fulfillment time |
| **Inventory Risk Buffering** | Stockout rate, inventory-related delays, order fulfillment rate |
| **Predictive Risk Alerts** | Recall, precision, F1-score, cost of missed delays |

---

## 5. Repository Structure & Reproduction
```text
├── notebooks/
│   └── retail_analytics.ipynb
├── sql/
│   └── retail_analytics_queries.sql
├── data/
│   └── retail_analytics.db
└── README.md
```

### How to Run
1. Clone this repository or open the `.ipynb` file in **Google Colab** / **Jupyter Notebook**.
2. Ensure the SQLite database (`.db`) and SQL query file (`.sql`) are in the same working directory.
3. Run all cells (`Runtime -> Run all`) to reproduce the SQL queries, K-Means clustering, and classification models.
