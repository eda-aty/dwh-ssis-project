# E-Commerce Data Warehouse & ETL Project

## 1. Project Overview

This project aims to build an end-to-end Data Warehouse solution using an e-commerce dataset.

The main objective is to understand the ETL (Extract, Transform, Load) process, design a dimensional data model, and transfer source data into a structured Data Warehouse environment.

## 2. Technologies

- PostgreSQL
- SQL Server Developer Edition
- SQL Server Integration Services (SSIS)
- SQL Server Management Studio (SSMS)
- Visual Studio
- Git & GitHub

## 3. Source Data

The project uses four source tables stored in PostgreSQL:

| Table | Description |
|---|---|
| users | Customer information |
| products | Product information |
| orders | Order details |
| order_items | Order line items, prices and quantities |

The source tables have been exported as CSV files for the ETL process.

## 4. Project Architecture

PostgreSQL Source Tables → CSV Files → SSIS (ETL) → SQL Server Data Warehouse

## 5. Planned Data Warehouse Model

The planned dimensional model includes:

- **FactSales:** Sales transactions and measures
- **DimCustomer:** Customer attributes
- **DimProduct:** Product attributes
- **DimDate:** Date dimension

## 6. Project Roadmap

- [x] PostgreSQL environment setup
- [x] Source tables exploration
- [x] SQL exercises: SELECT, WHERE, GROUP BY, HAVING and JOIN
- [x] Primary and foreign key validation
- [x] Export source tables to CSV
- [ ] SQL Server Developer Edition setup
- [ ] SSMS and SSIS installation
- [ ] Data Warehouse dimensional modeling
- [ ] SSIS ETL package development
- [ ] Data quality and validation checks

## 7. Repository Structure

```text
dwh-ssis-project/
├── data/              # Source CSV files (excluded from Git)
├── docs/              # Project documentation
├── sql/               # SQL exercises and scripts
├── ssis/              # SSIS project files
├── .gitignore
└── README.md
```

## 8. Project Status

Currently, the PostgreSQL source environment has been prepared, SQL exercises have been completed, and the four source tables have been exported to CSV.

The next phase focuses on SQL Server setup and the development of the ETL pipeline.