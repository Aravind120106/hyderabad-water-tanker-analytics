**Hyderabad Urban Water Intelligence**

An interactive Power BI dashboard analysing water tanker demand across Hyderabad, built from HMWSSB data, with SQL and DAX.

![Dashboard overview](dashboard_overview.png)

**About the project**

This project turns the published HMWSSB tanker booking data into a dashboard that shows where demand is concentrated, which sections are busiest, and how demand changes between periods.

**Data**

- Source: HMWSSB water supply through tankers
- Periods: Nov 2022, Jan 2023, Nov 2023 (three periods only)
- 516 records, 25 divisions, 189 sections
- Fields: year, month, division, section, number of bookings, delivered
- Hyderabad_Tanker_Master.csv is the three monthly files combined

**Tools**

Power BI, DAX, SQL

**Dashboard features**

- Year, Month and Division slicers
- 6 KPI cards: Total Bookings, Total Delivered, Pending Bookings, Avg Bookings per Section, Total Divisions, Total Sections
- Division-wise Bookings
- Top 10 Sections by Bookings
- Seasonal Demand by Period
- Demand Intensity (average bookings per section, top 10 divisions)

**Key findings**

- 106,453 bookings in total, 106,444 delivered, 9 pending
- Division 15 accounts for 35% of all bookings; the top 3 divisions (15, 6, 9) account for 65.5%
- The top 10 sections account for 53.8% of bookings; MADHAPUR is highest with 11,736
- Jan 2023 (43,707) was 38.7% higher than Nov 2022 (31,511); Nov 2023 (31,235) was 0.9% below Nov 2022
- Division 15 averages about 3,389 bookings per section

**Limitations**

- Only three periods are available, so the findings are seasonal snapshots, not a yearly trend
- The data has bookings and deliveries only, and fulfilment is close to 100%, so the analysis focuses on demand patterns

**Files**

- Hyderabad_Urban_Water_Intelligence.pbix: Power BI dashboard
- Hyderabad_Water_Analysis.sql: SQL model and analysis queries
- Hyderabad_Tanker_Master.csv and the three monthly CSV files: data
- dashboard_overview.png: dashboard screenshot

**Author**

Aravind | https://github.com/Aravind120106
