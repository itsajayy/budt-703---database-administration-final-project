# WMATA(Washington Metropolitan Area Transit Authority) Crime Analysis


## Overview

This project analyzes crime incidents, customer injuries, employee injuries, and station-level safety trends across the Washington Metropolitan Area Transit Authority (WMATA) system. The goal was to organize WMATA public records into a structured database and use SQL-based analysis to identify recurring safety patterns across stations, rail lines, time periods, and offense categories.

The project was completed as the final project for **BUDT703: Database Management Systems**.

## Project Objective

The objective of this project was to generate data-driven insights that could help WMATA and the Metro Transit Police improve passenger and employee safety across the transit network.

The analysis focused on four main questions:

1. How do crime incidents vary by time of day and between peak and off-peak periods?
2. How did total crimes and injuries change from 2020 to 2022?
3. Which stations and rail lines experienced the highest number of incidents?
4. What offense categories occurred most frequently, and how did they change over time?

## Data Sources

The project used publicly available WMATA and DC Open Data sources:

* **WMATA Crime Statistics**

  * Monthly blotter PDFs containing daily incident reports
  * Used to build the Daily Incident table

* **WMATA Public Records Performance Records**

  * Customer and employee injury records
  * Used to analyze safety trends over time

* **DC Open Data Metro Stations Regional Dataset**

  * Station names and addresses
  * Used to create station and station-line tables

## Data Processing Workflow

The project required significant data extraction, cleaning, consolidation, and geospatial matching.

### 1. Data Extraction

Monthly WMATA crime blotter PDFs were downloaded from WMATA’s public crime statistics page using Python. The PDFs were then converted into CSV files using `tabula`.

### 2. Data Consolidation

The monthly CSV files were merged into one combined daily incident dataset. Customer injury, employee injury, station, station-line, offense, and incident-offense relationship tables were also created.

### 3. Data Cleaning

Because PDF-to-CSV conversion can produce inconsistent formatting, the incident data required substantial cleaning. The cleaning process included:

* Removing calculated or derived fields
* Adding primary keys
* Standardizing station and incident address fields
* Cleaning offense descriptions
* Creating generalized offense categories
* Handling records with multiple offenses
* Removing or correcting incomplete address values

### 4. Geocoding

Station addresses and incident locations were geocoded using Python and the Google Maps Geocoding API. Latitude and longitude coordinates were added to both station and incident records.

### 5. Nearest Station Matching

To match incidents to the nearest WMATA station, a KDTree nearest-neighbor approach was used. This improved efficiency compared to brute-force distance calculations across thousands of incidents and nearly 100 stations.

Incidents more than 0.5 km away from the nearest station were filtered out using a database view called `DailyIncidentNearStation`.

## Database Design

The final relational database included tables for:

* Daily incidents
* Stations
* Station lines
* Offenses
* Incident-offense relationships
* Customer injuries
* Employee injuries

The database structure allowed the team to answer station-level, line-level, time-based, and offense-category business questions using SQL queries.

## Business Questions Answered

The analysis answered the following business questions:

1. What is the share of total incidents across all station lines?
2. What are the top stations by number of incidents, and how do they differ by time period?
3. Do stations with more rail lines tend to have more incidents?
4. What are the top 10 most frequently occurring offense categories?
5. What is the total number of incidents?
6. What is the share of total incidents by time of day?
7. Which station had the most incidents?
8. Which rail line had the most incidents?
9. How did total crimes change over the months?
10. How did customer and employee injuries change over time?
11. How did the most frequent offense types change over the months?

## Key Findings

### Incident Concentration by Rail Line

Incidents were not evenly distributed across WMATA rail lines. The Green Line accounted for the largest share of incidents, with approximately 43% of reported incidents and 4,130 incidents from 2020 to 2022.

### Highest-Incident Stations

The station with the highest number of reported incidents was **Gallery Place–Chinatown**, with 581 incidents from 2020 to 2022.

Other high-incident stations included:

* Anacostia
* L’Enfant Plaza
* Hyattsville Crossing
* Silver Spring
* Addison Road–Seat Pleasant
* Minnesota Ave
* Pentagon City

### Time-of-Day Risk Patterns

Incidents were heavily concentrated outside the morning peak period.

System-wide incident distribution:

* Morning peak: approximately 11.7%
* Evening peak: approximately 40.3%
* Off-peak: approximately 48.0%

Although off-peak hours had the largest total share, evening peak hours had a higher incident rate per hour because the evening peak period is shorter.

### Multi-Line Stations Have Higher Incident Counts

Stations served by more rail lines generally had more incidents. Single-line stations averaged approximately 94 incidents, while five-line transfer stations averaged approximately 415 incidents.

This suggests that major transfer hubs should receive greater safety attention.

### Most Frequent Offense Categories

The most common offense categories were:

1. Violent Crimes
2. Fare Evasion
3. Theft / Property Crimes
4. Vandalism / Property Damage
5. Justice / Legal Obstruction
6. Alcohol Offenses
7. Sexual Offenses
8. Disorder / Public Disturbance
9. Drug Offenses
10. Burglary / Trespass

Violent Crimes, Fare Evasion, and Theft / Property Crimes accounted for a large share of reported incidents.

### Crime and Injury Trends Over Time

From 2020 to 2022, WMATA recorded **9,581 crime incidents**. Crime incidents declined sharply in early 2020, coinciding with the onset of COVID-19 and lower ridership. Incidents began trending upward again in 2022 as ridership recovered.

Customer injuries were consistently higher and more volatile than employee injuries. Employee injury levels remained comparatively lower and more stable.

## Recommendations

Based on the analysis, WMATA should consider the following actions:

### 1. Prioritize Safety Resources by Location

Safety resources should be concentrated on the Green Line and major transfer stations such as Gallery Place–Chinatown. These areas showed the highest concentration of reported incidents.

### 2. Increase Evening and Off-Peak Safety Coverage

Because most incidents occurred during evening peak and off-peak periods, WMATA should avoid uniform staffing across the day. Patrols, staff visibility, lighting, and CCTV monitoring should be strengthened during higher-risk time windows.

### 3. Target the Most Common Offense Types

WMATA should focus safety initiatives on the offense categories that contribute most to system-wide risk, especially:

* Violent Crimes
* Fare Evasion
* Theft / Property Crimes

### 4. Focus on Customer Safety

Since customer injuries were higher and more volatile than employee injuries, customer-facing safety improvements would likely have the largest overall impact.

## Tools & Technologies

* SQL
* Python
* Pandas
* Geopy
* Google Maps Geocoding API
* SciPy KDTree
* Tabula
* BeautifulSoup
* Excel
* Relational database design
* Data cleaning and transformation
* Geospatial matching
* Data visualization

## Project Structure

```text
WMATA-Crime-Analysis/
│
├── README.md
├── BUDT703_Project_Report.docx
├── data/
│   ├── raw/
│   │   ├── WMATA_crime_blotter_pdfs/
│   │   ├── WMATA_public_records.xlsx
│   │   └── metro_stations.csv
│   │
│   ├── processed/
│   │   ├── combined_blotter_main.csv
│   │   ├── daily_incidents_cleaned.csv
│   │   ├── stations_with_coordinates.csv
│   │   └── incidents_with_nearest_station.csv
│
├── scripts/
│   ├── download_wmata_pdfs.py
│   ├── convert_pdfs_to_csv.py
│   ├── combine_csvs.py
│   ├── geocode_locations.py
│   └── match_incidents_to_stations.py
│
├── sql/
│   ├── create_tables.sql
│   ├── create_views.sql
│   └── business_transactions.sql
│
└── visuals/
    └── charts/
```

## Limitations

One major limitation was the absence of station-level ridership data. Because the analysis used raw incident counts, high-traffic stations naturally appeared to have more incidents. Ridership-normalized incident rates would allow for fairer comparisons across stations.

Additional limitations included:

* Inconsistent PDF-to-CSV conversion quality
* Incomplete or inconsistent address fields
* Manual cleaning required for some incident locations
* Potential geocoding errors
* Incident matching based on nearest station rather than confirmed station-level reporting

## Future Improvements

Future versions of this project could include:

* Station-level ridership normalization
* Crime rate per 1,000 riders
* Interactive Tableau or Power BI dashboard
* Predictive modeling for incident risk
* Time-series forecasting of monthly incidents
* Spatial heat maps of high-risk areas
* Integration with police staffing or service frequency data
* Comparison before and after major WMATA safety policy changes

## Conclusion

This project shows that WMATA crime and safety incidents are concentrated by location, time period, and offense category. The Green Line, major transfer stations, evening peak hours, and off-peak periods represent the highest-priority areas for safety planning. By using a structured database, geocoding, and SQL analysis, the project provides actionable insights that can help WMATA better allocate safety resources and improve rider and employee safety.
