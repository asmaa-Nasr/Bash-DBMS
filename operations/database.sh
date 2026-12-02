#!/bin/bash

# Create Database
create_database() {
    echo " Create Database "
    local db_name
    read -p "Enter database name: " db_name
    
    # Validate database name
    if ! validate_name database "$db_name"; then
        return 1
    fi

    # Check if database already exists
    if database_exists "$db_name"; then
        echo "Error: Database '$db_name' already exists."
        return 1
    fi

    # Create database
    if mkdir "$DB_ROOT/$db_name"; then
        echo "Database '$db_name' created successfully."
    else
        echo "Error: Failed to create database."
        return 2
    fi
}

# List Databases
list_databases() {
    echo "List of Databases"
    local found=0

    if [ ! -d "$DB_ROOT" ]; then
        echo "No databases found."
        return 0
    fi

    for db in "$DB_ROOT"/*; do
        if [ -d "$db" ]; then
            echo "- $(basename "$db")"
            found=1
        fi
    done

    if [ "$found" -eq 0 ]; then
        echo "No databases found."
    fi
}


# Connect to Database
connect_database() {
    echo "Connect to Database"

    local db_name
    read -r -p "Enter database name: " db_name

    if ! validate_name database "$db_name"; then
        return 1
    fi

    if ! database_exists "$db_name"; then
        echo "Error: Database '$db_name' does not exist."
        return 1
    fi

    CURRENT_DB="$db_name"
    echo "Connected to database '$CURRENT_DB'."

    return 0
}


# Drop Database
drop_database() {
    echo "Drop Database"

    local db_name
    local confirm

    read -r -p "Enter database name: " db_name

    if ! validate_name database "$db_name"; then
        return 1
    fi

    if ! database_exists "$db_name"; then
        echo "Error: Database '$db_name' does not exist."
        return 1
    fi

    read -r -p "Are you sure you want to delete '$db_name'? (y/n): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then

        if rm -r -- "$DB_ROOT/$db_name"; then
            echo "Database '$db_name' deleted successfully."

            if [ "$CURRENT_DB" = "$db_name" ]; then
                CURRENT_DB=""
            fi

            return 0
        else
            echo "Error: Failed to delete database."
            return 2
        fi

    else
        echo "Deletion cancelled."
        return 0
    fi
}


# Disconnect Database
disconnect_database() {
    if [ -z "$CURRENT_DB" ]; then
        echo "You are not connected to any database."
        return 1
    fi

    echo "Disconnected from '$CURRENT_DB'."
    CURRENT_DB=""

    return 0
}
