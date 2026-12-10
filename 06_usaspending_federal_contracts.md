# 06. Who Gets Federal Contracts (USAspending)

| | |
|---|---|
| Domain | Government spending, procurement |
| APIs | 1 provider, 2 endpoints (USAspending: award search and agency list) |
| Key needed | No |
| Checked live | 2026-11-30 |

## Your client

The sales team at a consulting firm that wants to win work from one federal agency. Before they bid, they want to know who the agency already buys from, what it buys, and where the money goes.

## Background

USAspending.gov is the official record of what the U.S. government spends. Each award is a contract, grant or loan given by an agency to a company or organization. A contract record says who got it, how much it is worth, what kind of work it covers, and where the work happens.

## The API

| | |
|---|---|
| Base URL | `https://api.usaspending.gov/api/v2` |
| Docs | <https://api.usaspending.gov/docs/endpoints> |
| Sign-in | None |
| Format | JSON |
| How you ask | The search endpoint is a POST: you send your filters as a JSON body, not in the URL. |
| Paging | `limit` (max 100; 101 returns an error) and `page`. `page_metadata.hasNext` tells you when to stop. |
| History | Searches reach back to 2007-10-01. |

Endpoint 1: search awards (POST)

```
POST https://api.usaspending.gov/api/v2/search/spending_by_award/
```

```json
{"filters": {"award_type_codes": ["A", "B", "C", "D"],
             "time_period": [{"start_date": "2024-10-01", "end_date": "2025-09-30"}],
             "agencies": [{"type": "awarding", "tier": "toptier", "name": "Department of the Treasury"}]},
 "fields": ["Award ID", "Recipient Name", "Start Date", "End Date", "Award Amount", "Total Outlays",
            "Awarding Agency", "Awarding Sub Agency", "Contract Award Type", "recipient_id",
            "Place of Performance State Code", "Place of Performance Zip5", "NAICS", "PSC",
            "Description", "Last Modified Date"],
 "page": 1, "limit": 100, "sort": "Award Amount", "order": "desc"}
```

Codes A, B, C and D are the four kinds of contract. Send the same `filters` to `/search/spending_by_award_count/` first to learn how many awards match.

Endpoint 2: the list of agencies (GET)

```
https://api.usaspending.gov/api/v2/references/toptier_agencies/
```

Worth knowing: money by date. The award search gives each contract's lifetime total. If you need the dollars that moved in a particular month or year, the same filters work on `/search/spending_by_transaction/` (also a POST), with fields such as `Award ID`, `Recipient Name`, `Action Date` and `Transaction Amount`. The fiscal year 2025 Treasury filter returns 19,462 transactions.

What one raw record looks like (endpoint 1):

```json
{"internal_id": 279026174, "Award ID": "2032H521F00043",
 "Recipient Name": "DELOITTE CONSULTING LLP",
 "Start Date": "2020-12-01", "End Date": "2025-01-15", "Award Amount": 383773457.14,
 "Awarding Agency": "Department of the Treasury", "Awarding Sub Agency": "Internal Revenue Service",
 "Contract Award Type": "DELIVERY ORDER", "Place of Performance State Code": "VA",
 "NAICS": {"code": "541512", "description": "COMPUTER SYSTEMS DESIGN SERVICES"},
 "PSC": {"code": "R425", "description": "SUPPORT- PROFESSIONAL: ENGINEERING/TECHNICAL"},
 "Description": "CADE 2 LTIS3 COVID-19",
 "generated_internal_id": "CONT_AWD_2032H521F00043_2050_47QTCK18D0029_4732"}
```

## Suggested scope

One agency's contracts for 2 or 3 fiscal years. A search for the Department of the Treasury in fiscal year 2025 matches 12,217 contracts (123 pages). Smaller choices: the Securities and Exchange Commission (about 1,500 over three years) or the Consumer Financial Protection Bureau (about 1,000).

## Business questions

| # | Question | What has to happen first |
|---|---|---|
| 1 | Who are the top 20 recipients of the agency's contract dollars, each fiscal year? | Standardize recipient names (or use the recipient ID). Lifetime award totals cannot be split by year, so use transaction amounts by action date, or remove repeated contracts and report the whole period. |
| 2 | How is spending split across the bureaus inside the agency, and how has that shifted? | Clean sub-agency names, sum by bureau and year (the same caution about lifetime totals applies), compute shares. |
| 3 | What kinds of work does the agency buy most? | Pull the code and description out of the nested fields into lookup tables, sum by category. |
| 4 | Which states receive the most contract dollars? | Handle missing and foreign places of performance, sum by state. |
| 5 | How concentrated is the spending? What share goes to the top 10 vendors versus everyone else? | One row per recipient per year, ranked, with zero-dollar awards treated deliberately. |
| 6 | How long do contracts run, by contract type, and which are the longest-running? | Real dates, end minus start, checks for missing or reversed dates. |
| 7 | How much of each contract's value has actually been paid out so far, by contract type? | Divide outlays by award amount, handle nulls and zero-dollar awards. |
| 8 | How many vendors won their first contract with the agency each year? | Find each recipient's earliest award across the whole pull. |
| 9 | How many contracts does the agency start in each of your client's fiscal quarters, and how much bigger is the quarter that contains the government's September year-end rush? | Look up each contract's start date in the business calendar API to find its fiscal quarter. The government's year ends on September 30 and your client's on June 30, so the two sets of quarters do not line up. Count each contract once (see question 1). |
