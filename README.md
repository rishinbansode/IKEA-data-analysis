# IKEA Customer Retention Analysis — RFM Segmentation & Churn

![SQL](https://img.shields.io/badge/SQL-PostgreSQL-336791?logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-Pandas-3776AB?logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811?logo=powerbi&logoColor=black)
![Google Colab](https://img.shields.io/badge/Google%20Colab-Notebook-F9AB00?logo=googlecolab&logoColor=white)

An end-to-end customer analytics project that segments **5,881 customers** by
purchasing behaviour (RFM analysis), flags customers who have churned, and
presents the results in an IKEA-themed Power BI dashboard — so a retail
business can see **who its best customers are, who is about to leave, and where
retention effort will pay off most**.

> **About the data:** the dashboard is IKEA-themed, but the underlying
> transactions come from the public
> [Online Retail II dataset](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
> (UCI Machine Learning Repository) — two years of real transactions from a
> UK-based online retailer. It is not IKEA's internal data. Prices are in GBP (£).

---

## Key findings

| Metric | Value |
|---|---|
| Transaction lines analysed | 1,067,371 raw → 1,033,036 after removing 34,335 duplicates |
| Analysis period | 1 Dec 2009 – 9 Dec 2011 (snapshot date: 10 Dec 2011) |
| Customers segmented | **5,881** |
| Orders (unique invoices) | 36,975 |
| Total revenue | **£17,374,804** |
| Average customer value | £2,954 (median £866 — a small group spends far more than the rest) |
| Repeat customers | 72.4% bought more than once (average 6.3 orders per customer) |
| **Churn rate** | **50.9%** — 2,991 of 5,881 customers had not bought in over 90 days |
| **Champions** | **1,291 customers (22.0%) generate £11.84M — 68.1% of all revenue** |
| **At Risk** | **1,992 customers (33.9%) — the largest segment, and 100% of them are churned** |
| Top market | United Kingdom = 82.8% of revenue, across 41 countries |

**The headline story:** revenue is heavily concentrated. Roughly one customer
in five (Champions) produces more than two-thirds of revenue, while one in
three customers (At Risk) has already stopped buying. Protecting Champions and
winning back At Risk customers matters far more than chasing new ones.

![Share of customers vs share of revenue by segment](images/segment_share.png)

![Churn rate by segment](images/churn_by_segment.png)

---

## Business problem

A retailer that treats every customer the same wastes marketing spend on
people who will never return and under-serves the customers who fund the
business. This project answers three questions:

1. **Who are our best customers?** (recent, frequent, high-spending)
2. **Who have we already lost or are about to lose?**
3. **Where should retention campaigns focus first?**

## Dataset

- **Source:** Online Retail II, UCI Machine Learning Repository
  (Chen, D. (2012), DOI: 10.24432/C5CG6D, CC BY 4.0)
- **Size:** 1,067,371 invoice lines in two yearly sheets
  (525,461 + 541,910), 8 columns: Invoice, StockCode, Description, Quantity,
  InvoiceDate, Price, Customer ID, Country
- **Known data issues handled:** 34,335 exact duplicate rows; 235,151 rows
  (22.8%) with no Customer ID; cancelled/returned lines with Quantity ≤ 0

## Methodology

```mermaid
flowchart LR
    A[Raw data<br/>1,067,371 rows] --> B[SQL cleaning<br/>IKEA.sql]
    B --> C[Python RFM + churn<br/>IKEA_RFM.ipynb]
    C --> D[Excel dashboard data]
    D --> E[Power BI dashboard<br/>rfm.pbix]
```

### 1. SQL — data cleaning (`IKEA.sql`, PostgreSQL)
- Combined the two yearly tables with `UNION ALL` into `retail_combined`
- Parsed invoice dates with `TO_TIMESTAMP(..., 'DD-MM-YYYY HH24:MI')`
- Checked for missing `customer_id`, negative/zero `quantity`, and duplicates
- Built `retail_cleaned` by de-duplicating with
  `ROW_NUMBER() OVER (PARTITION BY ...)` and keeping `row_no = 1`

### 2. Python — RFM segmentation & churn (`IKEA_RFM.ipynb`, Pandas, Google Colab)
- Kept only rows with a Customer ID and Quantity > 0 → 779,495 lines,
  5,881 customers
- `Revenue = Quantity × Price` for every line
- Per customer, against the snapshot date **10 Dec 2011**:
  - **Recency** = days since last purchase
  - **Frequency** = number of unique invoices
  - **Monetary** = total spend
- Scored each customer 1–5 on R, F and M using quintiles (`pd.qcut`;
  Recency reversed so recent buyers score 5)
- Assigned segments from the scores (rules below)
- **Churn rule: a customer is churned if Recency > 90 days**
  (no purchase in the last 90 days before the snapshot)
- Merged segment + churn flags back onto every transaction line and exported
  `IKEA_Dashboard_Data.xlsx` for Power BI

### Segment definitions

| Segment | Rule (R / F / M scores) | Meaning |
|---|---|---|
| Champions | R ≥ 4, F ≥ 4, M ≥ 4 | Bought recently, often, and spend the most |
| Loyal | R ≥ 3, F ≥ 3 | Regular buyers worth keeping happy |
| New | R ≤ 4, F ≤ 2 | Recent but infrequent — need a second purchase |
| At Risk | R ≤ 2, F ≤ 3 | Used to buy, have gone quiet |
| Lost | Everyone else | Low recency with higher past frequency/spend |

### 3. Power BI — dashboard (`rfm.pbix`)
Two IKEA-themed pages (custom theme in `IKEA Project Theme.json`):
- **Overview** — KPI cards for Total Revenue, Total Customers, Average
  Customer Value and Churn %, with revenue by segment, country and month
- **RFM page** — customers and average R / F / M scores by segment, with
  churn split, so each segment's behaviour can be compared at a glance

## Results by segment

| Segment | Customers | Share of customers | Revenue (£) | Share of revenue | Avg orders | Avg spend (£) | Avg days since last order | Churned |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Champions | 1,291 | 22.0% | 11,836,648 | **68.1%** | 17.1 | 9,169 | 19 | 0.0% |
| Loyal | 1,416 | 24.1% | 2,701,267 | 15.6% | 5.4 | 1,908 | 71 | 31.5% |
| New | 658 | 11.2% | 337,253 | 1.9% | 1.4 | 513 | 78 | 30.4% |
| At Risk | 1,992 | **33.9%** | 1,148,067 | 6.6% | 1.7 | 576 | 443 | **100%** |
| Lost | 524 | 8.9% | 1,351,569 | 7.8% | 5.6 | 2,579 | 235 | 67.4% |
| **Total** | **5,881** | 100% | **17,374,804** | 100% | 6.3 | 2,954 | — | **50.9%** |

### What the business should do with this

- **Protect Champions first.** 22% of customers drive 68% of revenue and none
  have churned — loyalty rewards and early access cost little against £9,169
  average spend.
- **Run a win-back campaign on At Risk.** It is the biggest segment (1,992
  customers) but averages only £576 lifetime spend and 443 days since the last
  order — cheap, targeted offers only; most will not return.
- **Convert New customers to a second order.** 658 recent buyers with just
  1.4 orders each are the cheapest growth available.
- **Watch Loyal churn.** 31.5% of Loyal customers are already past the 90-day
  line — this is where tomorrow's At Risk segment comes from.

## Repository structure

```
IKEA-data-analysis/
├── IKEA.sql                  # PostgreSQL cleaning: union, checks, de-duplication
├── IKEA_RFM.ipynb            # Python (Pandas): RFM scores, segments, churn, export
├── rfm.pbix                  # Power BI dashboard (Overview + RFM pages)
├── IKEA Project Theme.json   # Custom IKEA-style Power BI theme
├── images/                   # Charts used in this README
└── README.md
```

## How to run

1. Download **Online Retail II** from the
   [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii)
   and save the two sheets as CSV files.
2. **SQL (optional):** load the sheets as `raw_online_retail_page1` and
   `raw_online_retail_page2` in PostgreSQL, then run `IKEA.sql`.
3. **Python:** open `IKEA_RFM.ipynb` in Google Colab, upload the two CSVs,
   and run all cells. It produces `IKEA_Dashboard_Data.xlsx`.
4. **Power BI:** open `rfm.pbix` in Power BI Desktop and refresh it against
   the exported Excel file.

## Limitations

- The 90-day churn rule is a simple inactivity threshold, not a predictive
  model — some "churned" customers may still return.
- 22.8% of transaction lines have no Customer ID and cannot be segmented, so
  customer-level revenue (£17.37M) understates total store revenue.
- RFM quintile scores are relative to this customer base; the same behaviour
  could score differently in another business.
- Data ends in December 2011, so findings describe that period, not today's
  market.

## Future improvements

- Cohort retention curves by first-purchase month
- A churn prediction model (e.g. logistic regression) on top of RFM features
- Product-level analysis: which categories Champions buy vs At Risk customers
- Automated monthly refresh of segments and churn flags

---

**Author:** Rishi Bansode — BSc IT student, SIES College, Nerul
[GitHub](https://github.com/rishinbansode) ·
[LinkedIn](https://www.linkedin.com/in/rishi-bansode-03b515392/)
