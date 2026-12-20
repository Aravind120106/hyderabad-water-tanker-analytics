**Hyderabad Urban Water Intelligence**

An interactive Power BI dashboard analysing water tanker demand across Hyderabad, built from HMWSSB data, with a SQL star-schema model and DAX measures.

![Dashboard overview](dashboard_overview.png)

**1. Project overview**

Hyderabad residents book water tankers through HMWSSB (Hyderabad Metropolitan Water Supply and Sewerage Board). This project turns the published tanker booking data into a dashboard that shows where demand is concentrated, which sections are busiest, and how demand changes between periods.

**2. Business questions answered**

1. How many tanker bookings were made, and how many were delivered?
2. Which divisions and sections generate the most demand?
3. How concentrated is demand in a few divisions?
4. How does demand change between periods?
5. Which divisions have the highest demand per section?

**3. Dataset**

- Source: HMWSSB water supply through tankers (published monthly data)
- Periods: Nov 2022, Jan 2023, Nov 2023 (three periods only)
- Records: 516 rows
- Coverage: 25 divisions and 189 sections
- Fields: year, month, division, section, number of bookings, delivered
- Hyderabad_Tanker_Master.csv is the three monthly files combined (verified row by row)

**4. Tools and skills**

- Power BI Desktop: data modelling, visuals, slicers, interactivity
- DAX: KPI and analysis measures
- SQL: star schema, analytical views, window functions, data-quality checks
- Data modelling: fact and dimension tables with one-to-many relationships

**5. Data model (star schema)**

- fact_tanker_bookings: bookings and delivered per period, division and section
- dim_period: year, month, period label
- dim_division: division id and name
- dim_section: section id, name and parent division
- dim_status: helper table (Delivered / Pending)

**6. Key DAX measures**

- Total Bookings and Total Delivered: sums of bookings and delivered
- Pending Bookings: Total Bookings minus Total Delivered
- Avg Bookings per Section: Total Bookings divided by Total Sections
- Total Divisions and Total Sections: distinct counts
- Division Share %: a division's share of all bookings (shown on hover)
- Delivery Rate and Pending %: fulfilment ratios

**7. Dashboard features**

- Year, Month and Division slicers; the visuals respond to them
- 6 KPI cards: Total Bookings, Total Delivered, Pending Bookings, Avg Bookings per Section, Total Divisions, Total Sections
- Division-wise Bookings, with share % on hover
- Top 10 Sections by Bookings
- Seasonal Demand by Period: shows every available period, not affected by the Year and Month slicers
- Demand Intensity: average bookings per section for the top 10 divisions

**8. Key findings**

- 106,453 bookings in total, 106,444 delivered, 9 pending
- Division 15 accounts for 35% of all bookings; the top 3 divisions (15, 6, 9) account for 65.5%
- The top 10 sections account for 53.8% of bookings; MADHAPUR is highest with 11,736
- Jan 2023 (43,707) was 38.7% higher than Nov 2022 (31,511); Nov 2023 (31,235) was 0.9% below Nov 2022
- Division 15 averages about 3,389 bookings per section, far above most divisions
- Same-section comparison (Nov 2022 vs Nov 2023): MADHAPUR fell from 3,444 to 2,592, while MANIKONDA (DIV 18) rose from 524 to 1,226

**9. SQL analysis**

Hyderabad_Water_Analysis.sql includes:

- Staging table and star-schema build
- Views: division_tanker_performance, section_tanker_performance, monthly_tanker_trend
- Queries: ranked divisions, top 10 sections, trend, share of total (window function), cumulative concentration, demand per section, same-section period comparison
- Data-quality checks: delivered never exceeds bookings, and no duplicate section-period rows

**10. How to use**

1. Download Hyderabad_Urban_Water_Intelligence.pbix and open it in Power BI Desktop.
2. Use the Year, Month and Division slicers to filter.
3. Click any bar to cross-filter the other visuals; click it again to clear.
4. To rebuild the SQL model, load Hyderabad_Tanker_Master.csv into stg_tanker_master and run Hyderabad_Water_Analysis.sql in order.

**11. Limitations**

- Only three periods are available, so the findings are seasonal snapshots, not a yearly trend
- The data records bookings and deliveries only. Fulfilment is close to 100%, so it cannot show delays, cancellations or service quality, and the analysis focuses on demand patterns
- Section names are used as published (for example "KONDAPUR (DIV 15)")
- Divisions 11, 17 and 26 to 32 do not appear in the source data

**12. Possible next steps**

- Add more months to show a full-year trend
- Add population or area data per section to measure demand per resident
- Add booking time or delivery time data to analyse service performance

**13. Repository files**

- Hyderabad_Urban_Water_Intelligence.pbix: Power BI dashboard
- Hyderabad_Water_Analysis.sql: SQL model and analysis queries
- Hyderabad_Tanker_Master.csv and the three monthly CSV files: data
- dashboard_overview.png: dashboard screenshot
- .gitignore: keeps Power BI local cache files out of the repository

**14. Data source and credit**

Data published by HMWSSB. Please credit the original source and follow its terms of use.

**15. Author**

Aravind | https://github.com/Aravind120106
