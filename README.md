# Online Mentor Connect and Career Guidance System

MySQL 8.0 project scripts extracted and organized from the supplied DBMS Phase 2/3/4 submissions.

## Files
- `01_schema.sql` — Phase 3 relational schema (CREATE DATABASE and 13 tables).
- `02_sample_data_and_queries.sql` — fictional sample records and three JOIN queries from Phase 3.
- `03_phase4_programs.sql` — two cursor procedures, two operational procedures, two functions, and two triggers from Phase 4.

## Run order
1. Open MySQL Workbench and run `01_schema.sql`.
2. Run `02_sample_data_and_queries.sql` once on the fresh database.
3. Run `03_phase4_programs.sql` to create the stored programs.

The Phase 3 sample data is fictional demonstration data. Do not rerun the insert script without resetting the database because the primary-key values are fixed. The Phase 4 report's sample feedback IDs 9002/9003/9004 and request ID 5002 may already exist if you run the demonstrations; choose unused IDs. The two feedback insert examples are included in the Phase 4 report, so execute them individually only when appropriate.

Some business rules described in the reports (such as preventing overlapping sessions and ensuring request/session participant IDs match) require application-level validation or additional triggers; they are not all enforced by the basic table schema.
