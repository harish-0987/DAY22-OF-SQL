# 📘 Day 22 of SQL: Fourth & Fifth Normal Forms (4NF & 5NF)

Welcome to **Day 22 of SQL**! 🚀

While most day-to-day relational database systems stop at **3NF or BCNF**, advanced database theory defines **Fourth Normal Form (4NF)** and **Fifth Normal Form (5NF / Project-Join Normal Form)** to eliminate subtle, complex forms of data redundancy caused by **Multi-Valued Dependencies** and **Join Dependencies**.

---

## 📑 Table of Contents
1. [Beyond BCNF: Why Higher Normal Forms Exist](#1-beyond-bcnf-why-higher-normal-forms-exist)
2. [Fourth Normal Form (4NF)](#2-fourth-normal-form-4nf)
   - [What is a Multi-Valued Dependency (MVD)?](#what-is-a-multi-valued-dependency-mvd)
   - [The Cartesian Explosion Anomaly](#the-cartesian-explosion-anomaly)
   - [The 4NF Rule & Decomposition](#the-4nf-rule--decomposition)
3. [Fifth Normal Form (5NF / Project-Join Normal Form)](#3-fifth-normal-form-5nf--project-join-normal-form)
   - [What is a Join Dependency (JD)?](#what-is-a-join-dependency-jd)
   - [Lossless Decomposition & Spurious Tuples](#lossless-decomposition--spurious-tuples)
   - [The 3-Way Ternary Cyclic Relationship](#the-3-way-ternary-cyclic-relationship)
   - [The 5NF Rule & Decomposition](#the-5nf-rule--decomposition)
4. [Master Normalization Progression Matrix (1NF through 5NF)](#4-master-normalization-progression-matrix-1nf-through-5nf)
5. [Industry Practicality: When Should You Stop Normalizing?](#5-industry-practicality-when-should-you-stop-normalizing)
6. [Hands-on SQL Practice Queries](#6-hands-on-sql-practice-queries)
7. [Summary Cheat Sheet](#7-summary-cheat-sheet)

---

## 1. Beyond BCNF: Why Higher Normal Forms Exist

- **1NF, 2NF, 3NF, and BCNF** all deal with **Functional Dependencies** (where one attribute determines a single value of another attribute: $X \longrightarrow Y$).
- **4NF** deals with **Multi-Valued Dependencies** (where one attribute determines a *set* of independent values: $X \twoheadrightarrow Y$).
- **5NF** deals with **Join Dependencies** (where a table can only be losslessly decomposed into three or more sub-tables).

---

## 2. Fourth Normal Form (4NF)

A relation is in **Fourth Normal Form (4NF)** if and only if:
1. It is already in **Boyce-Codd Normal Form (BCNF)**.
2. It has **NO non-trivial Multi-Valued Dependencies (MVD)**.

### What is a Multi-Valued Dependency (MVD)?
An MVD occurs when the presence of one attribute value determines a **set of independent values** of another attribute, independent of a third attribute:
$$A \twoheadrightarrow B \quad \text{and} \quad A \twoheadrightarrow C$$

### The Cartesian Explosion Anomaly
Suppose a student has multiple independent **programming skills** AND plays multiple independent **sports**:

```
❌ Violates 4NF (Cartesian Product inside a table):
+------------+--------+----------+
| student_id | skill  | sport    |
+------------+--------+----------+
| 101        | Python | Cricket  |
| 101        | Python | Football |
| 101        | SQL    | Cricket  |
| 101        | SQL    | Football |
+------------+--------+----------+
Candidate Key: (student_id, skill, sport) - In BCNF, but deeply redundant!
```

> **Why this is catastrophic**: If Harish learns a 3rd skill (Java), you cannot just add 1 row — you must insert **2 new rows** (one for Cricket, one for Football)! For $M$ skills and $N$ sports, you store $M \times N$ rows.

### The 4NF Decomposition Solution
Separate the independent multi-valued attributes into their own dedicated binary tables:

```
Table 1: student_skills_4nf (student_id, skill)  --> 3 rows
Table 2: student_sports_4nf (student_id, sport)  --> 2 rows
Total rows stored: 3 + 2 = 5 rows (instead of 6)!
```

---

## 3. Fifth Normal Form (5NF / Project-Join Normal Form)

A relation is in **Fifth Normal Form (5NF / PJNF)** if and only if:
1. It is already in **Fourth Normal Form (4NF)**.
2. It has **NO Join Dependency** that is not implied by candidate keys.

### What is a Join Dependency (JD)?
A table $R$ satisfies a Join Dependency $\bowtie [R_1, R_2, \dots, R_n]$ if it can be decomposed into $n$ tables and reconstructed using a natural `JOIN` without producing any **spurious (false/phantom) rows**.

### The 3-Way Ternary Cyclic Relationship
Consider a system tracking:
- **Consultants** who advise **Clients**
- **Clients** who execute **Projects**
- **Consultants** who possess skills for **Projects**

```
             Consultant
             ▲        ▲
            /          \
           ▼            ▼
        Client ◄──────► Project
```

If the relationship is cyclic (a consultant works on a project for a client if and only if the consultant knows the client, the client uses the project, and the consultant knows the project), storing all three in one table is redundant!

### The 5NF Decomposition
Decompose into **three 2-way tables**:
1. `Consultant_Client (consultant, client)`
2. `Client_Project (client, project)`
3. `Consultant_Project (consultant, project)`

Rejoining all three with an `INNER JOIN` perfectly re-creates the original table with zero data corruption!

---

## 4. Master Normalization Progression Matrix (1NF through 5NF)

| Normal Form | Foundational Requirement | What it Eliminates |
| :--- | :--- | :--- |
| **1NF** | Atomic values & unique primary key | Multi-valued comma lists & repeating groups |
| **2NF** | 1NF + No Partial Dependencies | Partial dependencies on composite keys |
| **3NF** | 2NF + No Transitive Dependencies | Non-key to non-key dependencies ($X \to Y \to Z$) |
| **BCNF** | Every determinant $X$ must be a Super Key | Anomalies from overlapping candidate keys |
| **4NF** | BCNF + No Multi-Valued Dependencies | Cartesian explosion of independent sets |
| **5NF** | 4NF + No Join Dependencies | Spurious rows in cyclic $N$-way relationships |

---

## 5. Industry Practicality: When Should You Stop Normalizing?

In 99% of production database architectures:
- **3NF / BCNF** is the industry standard **"Sweet Spot"** for transactional databases (OLTP).
- Normalizing to 4NF and 5NF is mathematically pure, but can result in an explosion of tables and expensive multi-way `JOIN` operations that degrade performance.
- In **OLAP / Data Warehousing** (Snowflake, BigQuery), databases are intentionally **denormalized** (star schema / snowflake schema) for ultra-fast analytics!

---

## 6. Hands-on SQL Practice Queries

The companion file [day22_4nf_5nf.sql](day22_4nf_5nf.sql) demonstrates:
1. Converting an unnormalized Cartesian table into two independent **4NF tables**.
2. Decomposing a 3-way cyclic relationship into three **5NF tables**.
3. Verifying lossless reconstruction using a 3-way `INNER JOIN`.

```sql
-- Reassembling 5NF tables with a 3-way Natural Join:
SELECT 
    cc.consultant_name,
    cp.project_name,
    cc.client_name
FROM consultant_client_5nf cc
INNER JOIN client_project_5nf clp ON cc.client_name = clp.client_name
INNER JOIN consultant_project_5nf cp ON cc.consultant_name = cp.consultant_name 
                                    AND clp.project_name = cp.project_name;
```

---

## 7. Summary Cheat Sheet

```
+-------------------------------------------------------------------------------+
| Normalization Rule of Thumb                                                   |
+-------------------------------------------------------------------------------+
| 1NF  | Single value per cell (Atomic)                                         |
| 2NF  | Entire key (No partial key dependencies)                               |
| 3NF  | Nothing but the key (No transitive dependencies)                       |
| BCNF | Determinant is always a Super Key (No prime attribute excuses)         |
| 4NF  | Separate independent multi-valued facts into separate tables           |
| 5NF  | Decompose cyclic ternary joins losslessly                              |
+-------------------------------------------------------------------------------+
```

---

⭐ **Stay tuned for Day 23!** Keep practicing and writing queries.
