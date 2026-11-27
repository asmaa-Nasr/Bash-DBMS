# Bash DBMS

## Project Overview

Bash DBMS is a simple Database Management System developed using Bash Shell Scripting on Red Hat Enterprise Linux.

The project provides a command-line interface that allows users to create and manage databases, tables, and records with data validation and primary key constraints.

## Features

### Database Operations

- Create Database
- List Databases
- Connect to Database
- Drop Database

### Table Operations

- Create Table
- List Tables
- Drop Table

### Record Operations

- Insert Records
- Select Records
- Delete Records
- Update Records

### Additional Features

- Data type validation
- Primary key constraints
- Persistent data storage
- Formatted query results

## Project Architecture

```text
Bash-DBMS/
│
├── main.sh
│
├── lib/
│   ├── utils.sh
│   ├── validation.sh
│   └── display.sh
│
├── operations/
│   ├── database.sh
│   ├── table.sh
│   └── records.sh
│
├── databases/
│   └── .gitkeep
│
├── README.md
└── .gitignore
```

### Directory Description

- **main.sh:** The main entry point of the application. Handles the main menu and navigation.
- **lib/:** Contains shared helper functions.
  - `utils.sh`: General utility functions.
  - `validation.sh`: Input and data validation functions.
  - `display.sh`: Functions responsible for displaying menus and formatted output.
- **operations/:** Contains the main DBMS operations.
  - `database.sh`: Database creation, listing, connection, and deletion.
  - `table.sh`: Table creation, listing, and deletion.
  - `records.sh`: Record insertion, selection, deletion, and updating.
- **databases/:** Stores the databases created by the application.
  - Each database is represented by a directory.
  - Each table is represented by a directory containing:
    - `schema`: Stores table metadata, column names, data types, and primary key information.
    - `data`: Stores table records.

## Technologies Used

- Bash Shell Scripting
- Red Hat Enterprise Linux
- Git
- GitHub

## Team Members

- Asmaa Nasr
- Hana Ahmed

## How to Run

Instructions will be added after implementing the project.

## Future Improvements

- Add a graphical user interface (GUI) as a bonus feature.
