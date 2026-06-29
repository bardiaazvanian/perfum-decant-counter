<div align="center">

# 🧪 Decant Pricing Automation System

**A powerful SQL-based system for automating the pricing of perfume decants in point-of-sale software.**

This project leverages database triggers and functions to transform the complex, time-consuming process of calculating decant prices into an instantaneous, error-free, and fully automated background process within your accounting system.

[![T-SQL](https://img.shields.io/badge/Language-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://learn.microsoft.com/en-us/sql/t-sql/)
[![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/en-us/sql-server)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)

</div>

---

## 🎯 Project Objective & Business Value

In perfume retail, managing decant pricing is one of the most challenging aspects of inventory and pricing management. This automation system was designed with a continuous business optimization approach:

| Pillar | Impact |
|---|---|
| **Human Error Elimination** | Completely removes the risk of miscalculation or missed price updates across dozens of decants whenever a parent fragrance price changes |
| **Time Savings** | A process that previously consumed hours of staff time now executes in fractions of a second, entirely in the background |
| **Business Agility** | Automation enables the business to react faster to market changes and keep pricing perpetually up to date |
| **Margin Protection** | Automatically applies pre-defined profit multipliers for different volumes, guaranteeing store margins under any conditions |

---

## ⚙️ System Workflow

The system operates entirely on **database events** and requires no manual intervention from users.

- **⚡ Change Detection** — As soon as the price of a parent fragrance is updated in the sales system, the database trigger fires automatically.
- **🔍 Smart Data Extraction** — The system automatically extracts and processes the parent fragrance's volume from its product name.
- **🔗 Related Decant Discovery** — Using a shared identifier (a `Description` field containing the parent product code), all related decants are located.
- **📊 Calculation & Rounding** — The new price is calculated based on volume proportion and rounded to the nearest defined increment (e.g., 50,000 Tomans).
- **💾 Automatic Application** — New prices are immediately written to all related decants and reflected live in the sales system.

---

## 🛠️ Tech Stack

| Layer | Technology | Purpose |
|---|---|---|
| **Language** | T-SQL | Scalar functions, string processing, and conditional business logic |
| **Database** | Microsoft SQL Server | Core execution engine for queries, triggers, and data storage (compatible with financial/POS software) |

---

## 📁 Project Structure

```
decant-pricing-automation/
├── Database/
│   ├── Functions/
│   │   ├── fn_GetVolumeFromTitle.sql   # String processing function to extract volume from product name
│   │   └── fn_roundTo50k.sql           # Math function for rounding prices to nearest increment
│   └── Triggers/
│       └── trg_UpdateDecantPrices.sql  # Main trigger that monitors and applies price changes
└── README.md                           # Project documentation
```

**Module Responsibilities:**

- **`Functions/`** — Standalone scalar functions for extracting numeric values from product name strings and performing rounding calculations.
- **`Triggers/`** — Database listeners that monitor the `ItemSalePrice` table for changes and initiate the full update cascade.

---

## 🚀 Installation & Usage

Follow these steps to deploy the system on your target database.

### Step 1 — Deploy the Functions

Execute the function scripts first in your database management environment (e.g., SSMS) to register the core calculation logic:

```sql
-- Execute these scripts in your target database, in order:
1. fn_GetVolumeFromTitle.sql
2. fn_roundTo50k.sql
```

### Step 2 — Activate the Trigger

Then execute the trigger creation script on your target database:

```sql
-- Execute the trigger creation script:
3. trg_UpdateDecantPrices.sql
```

> **⚠️ Security Note:** It is strongly recommended to test the trigger on a **staging database** with a few sample products before deploying to your production environment.

---

<div align="center">

Developed with 💡 for intelligent retail process optimization and smart inventory management.

</div>
