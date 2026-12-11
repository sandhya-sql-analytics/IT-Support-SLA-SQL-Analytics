# IT Application Support & SLA Operations Analytics (SQL Server)

## Project Overview
An end-to-end **SQL Server (T-SQL)** incident management and SLA analytics project modeled on L1/L2/L3 enterprise application support operations—measuring ticket turnaround times, client SLA breach rates, agent workload distribution, and cumulative ticket volume.

## Database Schema
* **`Agents`**: Support engineers across `L1`, `L2`, and `L3` tiers and `Morning`, `Afternoon`, and `Night` shifts.
* **`Clients`**: Enterprise client accounts (`Airtel Enterprise`, `HDFC FinServe`, `Apollo Health`) with contracted `SLALimitHours`.
* **`Tickets`**: Production incident logs with `DATETIME` timestamps (`CreatedAt`, `ResolvedAt`), priority/status `CHECK` constraints, and composite indexing (`IX_ticket_status_createdon`).

## SQL Techniques Demonstrated
* **SLA Turnaround Calculation (`DATEDIFF` + `CASE WHEN`)**: Computed exact resolution duration in hours and flagged tickets as `Within SLA` vs. `SLA Breached` against client contracts.
* **Client Breach Reporting (`SUM(CASE WHEN)`)**: Pivoted resolved, within-SLA, and breached ticket counts per client in a single summary query.
* **Capacity Utilization (`LEFT JOIN ... IS NULL`)**: Identified idle/unassigned engineers (`Arjun Reddy`) with zero ticket assignments.
* **Cumulative Trend Analysis (`SUM() OVER (ORDER BY ...)`)**: Tracked daily incoming tickets alongside a running cumulative ticket total.
* **BI & Reporting Layer**: Created `vw_TicketOperations` view and `sp_GetAgentPerformance` stored procedure to evaluate average resolution time by support tier.
