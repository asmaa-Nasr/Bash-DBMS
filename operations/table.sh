#!/bin/bash

# Create Table
create_table() {
    echo " Create Table "
    if [ -z "$CURRENT_DB" ]; then
        echo "Error: You are not connected to any database."
        return 1
    fi

    local table_name
    local table_path

    read -r -p "Enter table name: " table_name

    if ! validate_name table "$table_name"; then
        return 1
    fi

    if table_exists "$CURRENT_DB" "$table_name"; then
        echo "Error: Table '$table_name' already exists."
        return 1
    fi

    table_path="$DB_ROOT/$CURRENT_DB/$table_name"

    if ! mkdir "$table_path"; then
        echo "Error: Failed to create table."
        return 2
    fi

    if ! touch "$table_path/schema" "$table_path/data"; then
        echo "Error: Failed to create table files."
        return 2
    fi

    echo "Table '$table_name' created successfully."
    return 0
}




# List Tables
list_tables() {
    echo " List of Tables "

    if [ -z "$CURRENT_DB" ]; then
        echo "Error: You are not connected to any database."
        return 1
    fi

    local db_path="$DB_ROOT/$CURRENT_DB"
    local found=0

    for table in "$db_path"/*; do
        if [ -d "$table" ]; then
            echo "- $(basename "$table")"
            found=1
        fi
    done

    if [ "$found" -eq 0 ]; then
        echo "No tables found."
    fi
}


# Drop Table
drop_table() {
    echo " Drop Table "

    if [ -z "$CURRENT_DB" ]; then
        echo "Error: You are not connected to any database."
        return 1
    fi

    local table_name
    local confirm
    local table_path

    read -r -p "Enter table name: " table_name

    if ! validate_name table "$table_name"; then
        return 1
    fi

    if ! table_exists "$CURRENT_DB" "$table_name"; then
        echo "Error: Table '$table_name' does not exist."
        return 1
    fi

    table_path="$DB_ROOT/$CURRENT_DB/$table_name"

    read -r -p "Are you sure you want to delete table '$table_name'? (y/n): " confirm

    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
        if rm -r -- "$table_path"; then
            echo "Table '$table_name' deleted successfully."
            return 0
        else
            echo "Error: Failed to delete table."
            return 2
        fi
    else
        echo "Deletion cancelled."
        return 0
    fi
}




# Select Table (Connect to Table)
select_table() {
    echo " Select Table "

    if [ -z "$CURRENT_DB" ]; then
        echo "Error: You are not connected to any database."
        return 1
    fi

    local table_name
    read -r -p "Enter table name: " table_name

    if ! validate_name table "$table_name"; then
        return 1
    fi

    if ! table_exists "$CURRENT_DB" "$table_name"; then
        echo "Error: Table '$table_name' does not exist."
        return 1
    fi

    CURRENT_TABLE="$table_name"
    echo "Selected table '$CURRENT_TABLE'."
    return 0
}

