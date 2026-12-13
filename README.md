# LETHAL GUARDS
### Modern Private Security Management System

**Student Name:** ISHIMWE NKAKA Arnauld  
**Student ID:** 20251IMA125  
**Institution:** Adventist University of Central Africa (AUCA)  
**Project:** LETHAL GUARDS    
**Group:** Friday D

---

# 1. Project Overview

LETHAL GUARDS is a modern private security management system designed to improve the administration, coordination, and monitoring of security operations.

The system provides a centralized database for managing security personnel, client information, protected locations, guard assignments, patrol schedules, attendance, security incidents, and operational reports.

The project applies database management concepts using Oracle Database, SQL, and PL/SQL to create an organized and reliable information management system.

The main goal is to improve operational efficiency, accountability, data integrity, and security management through database-driven processes.

# 2. Problem Statement

Traditional security management operations can involve difficulties in coordinating security personnel, assigning guards to client locations, monitoring attendance, maintaining patrol schedules, and documenting security incidents.

When information is managed through disconnected or manual processes, organizations may experience data duplication, delayed reporting, poor communication, and difficulties tracking security operations.

LETHAL GUARDS addresses these challenges by providing a centralized database solution that organizes security information and supports more efficient operational management.

# 3. Project Objectives

## 3.1 Main Objective

To design and implement a database-driven security management system that improves the management and monitoring of private security operations.

## 3.2 Specific Objectives

1. Manage security guard registration and personnel information.
2. Maintain client records and protected locations.
3. Organize security guard deployment and assignments.
4. Manage guard shifts, attendance, and patrol schedules.
5. Record and monitor security incidents.
6. Maintain information about security equipment.
7. Generate operational reports using database queries.
8. Apply database security, validation, and auditing mechanisms.
9. Implement PL/SQL procedures, functions, packages, and triggers to enforce business rules.

# 4. Business Process

The primary business process is Security Guard Deployment and Assignment Management.

The process follows these activities:

1. A client submits a request for security services.
2. The customer service officer registers the client and security requirements.
3. The operations manager reviews the request.
4. Available security guards are identified.
5. Guard qualifications and availability are checked.
6. Suitable guards are selected and approved.
7. The deployment is recorded in the database.
8. The security supervisor monitors the assignment.
9. Relevant operational information is maintained for reporting and future reference.

This process aims to improve accountability and ensure that security personnel are properly assigned to client locations.

# 5. Data Source

# DATA SOURCE
## LETHAL GUARDS – Modern Security Management System

### 1. Introduction

The LETHAL GUARDS project uses security-industry information and structured sample records to support the design, development, testing, and implementation of its database management system.

The data focuses on private security company operations, including security personnel, client information, guard assignments, attendance, security incidents, and equipment management.

### 2. Sources of Information

The project uses the following sources:

**A. Rwanda National Police (RNP)**

Provides information about private security operations in Rwanda, including security personnel training, professional standards, company supervision, and industry regulations.

Website: https://www.police.gov.rw/

**B. Rwanda Private Security Services Law No. 16bis/2020**

Provides the legal framework governing private security service providers in Rwanda.

Source: Official Gazette of the Republic of Rwanda, 19 October 2020.

Website: https://www.mininter.gov.rw/

**C. International Labour Organization (ILO)**

Provides research and statistical information about the private security workforce, employment conditions, and industry development.

Website: https://www.ilo.org/

**D. Mercenomics Security Datasets**

Provides publicly available information about private security companies and security personnel in different countries.

Website: https://mercenomics.org/data/

### 3. Data Categories

The LETHAL GUARDS database is designed to manage the following information:

- Security guard records.
- Client registration records.
- Security deployment information.
- Attendance and shift records.
- Security incident reports.
- Security equipment records.
- Patrol schedules.

### 4. Data Preparation

The collected information is reviewed and organized before being used in the database.

The preparation process includes:
- Identifying missing information.
- Removing duplicate records.
- Standardizing data formats.
- Organizing information into related tables.
- Applying primary and foreign key relationships.
- Validating records before insertion.

### 5. Data Usage

The prepared data is used to populate and test the Oracle Database.

It supports SQL queries, PL/SQL procedures, database triggers, analytical reports, and the LETHAL GUARDS management dashboard.

**Important:** Any sample guard, client, attendance, or incident records created specifically for testing are synthetic records and do not represent actual employees, clients, or security incidents.

# 6. Database Design

The system is implemented using Oracle Database.

The database design organizes information into related tables to reduce redundancy, maintain consistency, and support efficient data retrieval.

The database documentation includes:

- Entity Relationship Diagram (ERD).
- Database normalization.
- Table structures.
- Primary and foreign keys.
- Constraints.
- Data dictionary.

**Database documentation:**

- ERD: `docs/design/erd.png`
- Data Dictionary: `docs/design/data_dictionary.md`
- Normalization: `docs/design/normalization.md`

# 7. Database Implementation

The project uses SQL and PL/SQL to implement its database operations.

The implementation covers:

### SQL Operations
- Database creation and configuration.
- Table creation.
- Data insertion and modification.
- Data retrieval.
- Joins and analytical queries.
- Constraints and relationships.

### PL/SQL Components

The project documentation covers:

- Stored Procedures.
- Functions.
- Packages.
- Cursors.
- Exception Handling.
- Database Triggers.
- Audit Logging.

These components support business operations and enforce database rules.

**Note:** The actual implemented procedures, functions, packages, and triggers are documented in the corresponding project folders.

# 8. Database Security

Security is an important component of the LETHAL GUARDS database system.

The project applies database security concepts to protect information and control database operations.

Security measures include:

- Database user management.
- Privilege management.
- Access restrictions.
- Data validation.
- Database triggers.
- Audit logging.
- Protection of sensitive connection credentials.

The system is designed to ensure that database operations follow the defined business rules.

# 9. Innovation
# INNOVATION PROPOSAL
## LETHAL GUARDS SMART SECURITY MANAGEMENT & MONITORING SYSTEM

### 1. Introduction

LETHAL GUARDS Smart Security Management & Monitoring System is an innovative digital solution designed to modernize the management of private security operations. The innovation introduces an interactive dashboard that connects directly to the company's Oracle Database, allowing authorized personnel to manage, monitor and analyze security operations from one centralized platform.

Unlike traditional security management methods that depend heavily on manual recordkeeping, this system provides a more organized, efficient and technology-driven approach to managing security personnel, clients, deployments and security incidents.

### 2. Main Innovation

The main innovation is the development of an interactive security management dashboard using Oracle Application Express (APEX), connected directly to the LETHAL GUARDS Oracle database.

The dashboard will provide the following functionalities:

**A. Smart Guard Management**

Authorized administrators can register security guards, update their personal information, monitor their availability and manage their employment records.

**B. Automated Guard Deployment**

The system allows administrators to assign security guards to specific client locations. It helps identify available personnel and maintain organized deployment records.

**C. Security Incident Reporting**

Security supervisors can record incidents occurring at protected locations. Incident information is stored in the Oracle database, allowing management to review and monitor reported cases.

**D. Attendance and Shift Monitoring**

The system maintains guard attendance records and shift information, helping supervisors monitor personnel availability and attendance performance.

**E. Management Analytics Dashboard**

The dashboard presents important operational information, including:
- Total registered security guards.
- Active clients.
- Current security assignments.
- Attendance statistics.
- Reported security incidents.
- Available security personnel.

### 3. Technologies Used

The innovation will use the following technologies:

- **Oracle Database:** Stores and manages the company's operational information.
- **Oracle APEX:** Provides the interactive user interface.
- **SQL:** Retrieves, inserts and updates database records.
- **PL/SQL:** Implements business rules and database operations.
- **Oracle Database Triggers:** Enforce important business rules and maintain audit records.

### 4. How the Innovation Works

The system follows a simple process:

1. An authorized administrator logs into the dashboard.
2. The administrator registers guards and clients.
3. Security assignments are created and managed.
4. Supervisors record attendance and security incidents.
5. Information is stored directly in the Oracle database.
6. The dashboard retrieves the information and presents operational statistics and reports.

All operations must use the actual Oracle PDB and its existing database tables.

### 5. Expected Benefits

The innovation is expected to provide several benefits:

- Improves the management of security personnel.
- Reduces dependence on manual recordkeeping.
- Improves monitoring of security assignments.
- Makes incident documentation more organized.
- Provides faster access to operational information.
- Supports better management decisions through database analytics.
- Improves accountability through database auditing.

### 6. Conclusion

LETHAL GUARDS Smart Security Management & Monitoring System represents an important step toward modernizing private security operations through database technology.

By integrating Oracle Database with an interactive management dashboard, the innovation transforms the company's database from a simple information storage platform into an operational management tool.

The solution demonstrates how SQL, PL/SQL and Oracle APEX can work together to improve efficiency, accountability and decision-making within a modern private security company.



# 10. Data Pipeline

The project follows a structured data pipeline that explains how information moves from its original source to the final results.

The pipeline includes:

1. Data Source – Collection of original security-related data.
2. Data Quality and Design – Inspection, cleaning, normalization, and database design.
3. Database Setup – Creation and configuration of the Oracle PDB.
4. Data Cleaning and Loading – Preparing and inserting records into database tables.
5. Business Logic – Implementation of SQL queries and PL/SQL components.
6. Security and Auditing – Application of database rules and monitoring.
7. Innovation – Connecting the database to the interactive tool.
8. Final Results – Displaying operational information and reports.

**Pipeline Diagram:** `docs/design/LETHAL_GUARDS_Data_Pipeline.png`

# 11. Challenges and Future Improvements

## Challenges

The project may involve challenges such as:

- Designing an appropriate relational database structure.
- Identifying and correcting data quality problems.
- Maintaining relationships between database tables.
- Implementing PL/SQL business rules.
- Managing database privileges and security.
- Connecting an external application to Oracle Database.

The final report should describe the actual challenges encountered and how they were resolved.

## Future Improvements

Possible future improvements include:

- Real-time guard deployment monitoring.
- Mobile access for security supervisors.
- Automated incident notifications.
- Advanced security analytics.
- Improved reporting and visualization.
- Integration with GPS-based patrol monitoring.

# 12. How to Run the Project

The following is the intended setup sequence. Update the script names to match the actual files in the repository.

### Requirements

- Oracle Database.
- Oracle SQL Developer.
- An Oracle PDB.
- Access to the project SQL scripts.
- The selected innovation tool, if applicable.

.

# 13. Repository Structure

The repository is organized according to the seven project phases.

```text
Arnauld_20251IMA125_LethalGuards/
│
├── README.md
│
├── data/
│   ├── raw/
│   └── dataset_card.md
│
├── docs/
│   ├── research/
│   ├── proposal/
│   ├── business_process/
│   ├── design/
│   │   ├── normalization.md
│   │   ├── erd.png
│   │   └── data_dictionary.md
│   ├── pipeline/
│   │   └── data_pipeline.png
│   ├── presentation/
│   │   └── final_presentation.pptx
│   └── phase6_report.pdf
│
├── database/
│   └── setup/
│
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
│
├── queries/
│
├── tests/
│
├── trace/
│
├── innovation/
│   └── README.md
│
└── screenshots/
```

# 14. Conclusion

LETHAL GUARDS demonstrates the application of database management concepts to a practical private security management environment.

By combining Oracle Database, SQL, and PL/SQL, the project aims to establish a structured system for managing security personnel, client information, deployments, attendance, patrols, and incidents.

The project demonstrates how database technologies can support operational efficiency, data integrity, accountability, and informed decision-making in a modern security company.
## References

ASIS International. (2022). *Management system for quality of private security company operations: Requirements with guidance (PSC.1-2022).* https://www.asisonline.org/security-news/standards-guidelines/management-system-for-quality-private-security-company-operations/

International Code of Conduct Association. (2024). *International code of conduct for private security service providers.* https://icoca.ch/the-code/

International Labour Organization. (2022). *Statistical profile: Private security services sector.* International Labour Organization. https://www.ilo.org/publications/private-security-services-sector

Ministry of Justice, Republic of Rwanda. (2020). *Law No. 16bis/2020 of 07/09/2020 governing private security services.* Official Gazette of the Republic of Rwanda.

Oracle Corporation. (n.d.). *Oracle Database documentation.* https://docs.oracle.com/en/database/

Oracle Corporation. (n.d.). *Oracle APEX documentation.* https://docs.oracle.com/en/database/oracle/apex/

Rwanda National Police. (2024). *RNP, Ministry of Labour to enforce labour law in private security service providers.* https://police.gov.rw/

Rwanda National Police. (2025). *Private security companies guided on decent work and service standards.* https://police.gov.rw/

Rwanda National Police. (n.d.). *From gatekeepers to professionals: How Rwanda National Police is shaping private security service.* https://police.gov.rw/
---

**Developed by:** ISHIMWE NKAKA Arnauld  
**Student ID:** 20251IMA125  
**Institution:** Adventist University of Central Africa (AUCA)  
**Project Name:** LETHAL GUARDS
