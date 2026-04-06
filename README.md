# SQL Database Programming Project: ITI & Company_SD

## 📖 Project Overview
This project demonstrates advanced T-SQL implementation across two specialized databases. It focuses on automating business logic and maintaining data integrity through custom-built database objects.

1.  **ITI DB:** Focused on Educational and Departmental management.
2.  **Company_SD DB:** Focused on Corporate Project and Employee tracking.

---

## ⚡ Technical Implementations

### 1. User-Defined Functions (UDFs)
* **Scalar Functions:** Logic for date extraction, sequence generation, and sophisticated NULL handling/validation.
* **Table-Valued Functions (TVF):** Efficient retrieval of Manager details, Student/Department mapping, and dynamic name formatting.

### 2. Stored Procedures
* **Data Aggregation:** `get_students_number` for real-time department statistics.
* **Operational Logic:** `check_employees` and `updated_employee` for managing project staffing.
* **Audited Updates:** `UpdateProjectBudget` which synchronizes data changes with historical audit logs.

### 3. Database Triggers (Automation & Security)
* **Validation Triggers:** `PreventInsert` and `NoMarchInsertion` for enforcing strict business rules and temporal constraints.
* **Audit Triggers:** `InsertStudentTable` and `DeleteStudentTable` for tracking DML operations in the `StudentAudit` system.

---

## 📂 Project Structure
* `Functions.sql` – Logic for data calculation and retrieval.
* `StoredProcedures.sql` – Business rules and workflow automation.
* `Triggers.sql` – Security constraints and audit trail automation.

---

## 🚀 Deployment Guide
1.  Open **SQL Server Management Studio (SSMS)**.
2.  Create the `ITI` and `Company_SD` databases.
3.  Execute the scripts in the following sequence:
    1.  `Functions.sql`
    2.  `StoredProcedures.sql`
    3.  `Triggers.sql`
4.  Run the provided `EXEC` commands to verify the logic.

---

## 🛠️ Requirements
* **SQL Server 2012** or higher.
* Sample schemas for **Student**, **Department**, **Employee**, and **Project** tables.

---

## 💡 Implementation Notes
* **Robustness:** Includes comprehensive validation to ensure zero-conflict execution.
* **Audit-Ready:** Triggers are pre-configured to log all sensitive changes without manual intervention.
* **Best Practices:** Clean naming conventions and avoidance of reserved keywords.

---

## ✅ Author
**Martina Soliman**
*Data Engineer*