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
    local columns_count
    local column_name
    local data_type
    local choice
    local constraint
    local pk_count=0
    local i
    local duplicate
    local existing_column
    local not_null
    local unique

    local -a column_names=()
    local -a column_types=()
    local -a column_constraints=()

    # Table Name
    read -r -p "Enter table name: " table_name

    if ! validate_name table "$table_name"; then
        return 1
    fi

    if table_exists "$CURRENT_DB" "$table_name"; then
        echo "Error: Table '$table_name' already exists."
        return 1
    fi

    # Number of Columns
    while true; do
        read -r -p "Enter number of columns: " columns_count

        if [[ "$columns_count" =~ ^[1-9][0-9]*$ ]]; then
            break
        fi

        echo "Error: Please enter a valid positive number."
    done

    # Columns Definition
    for ((i = 1; i <= columns_count; i++)); do

        echo
        echo "--- Column $i ---"

        # Column Name
        while true; do
            read -r -p "Enter column name: " column_name

            if ! is_valid_identifier "$column_name"; then
                echo "Error: Invalid column name."
                continue
            fi

            duplicate=0

            for existing_column in "${column_names[@]}"; do
                if [[ "${existing_column,,}" == "${column_name,,}" ]]; then
                    duplicate=1
                    break
                fi
            done

            if [ "$duplicate" -eq 1 ]; then
                echo "Error: Column name already exists."
                continue
            fi

            break
        done

        # Data Type
        while true; do
            read -r -p "Enter data type (INT/STRING): " data_type

            data_type="${data_type,,}"

            if validate_datatype "$data_type"; then
                break
            fi

            echo "Error: Invalid data type."
        done

        # Primary Key
        constraint="NONE"

        if [ "$pk_count" -eq 0 ]; then
            while true; do
                read -r -p "Make '$column_name' a PRIMARY KEY? (y/n): " choice

                if validate_yes_no "$choice"; then
                    break
                fi

                echo "Error: Please enter y or n."
            done

            case "$choice" in
                y|Y)
                    constraint="PRIMARY_KEY"
                    pk_count=1
                    ;;
            esac
        fi

        # Additional Constraints
        if [ "$constraint" != "PRIMARY_KEY" ]; then

            while true; do
                read -r -p "Apply NOT NULL to '$column_name'? (y/n): " not_null

                if validate_yes_no "$not_null"; then
                    break
                fi

                echo "Error: Please enter y or n."
            done

            while true; do
                read -r -p "Apply UNIQUE to '$column_name'? (y/n): " unique

                if validate_yes_no "$unique"; then
                    break
                fi

                echo "Error: Please enter y or n."
            done

            constraint=""

            case "$not_null" in
                y|Y)
                    constraint="NOT_NULL"
                    ;;
            esac

            case "$unique" in
                y|Y)
                    if [ -n "$constraint" ]; then
                        constraint="$constraint,UNIQUE"
                    else
                        constraint="UNIQUE"
                    fi
                    ;;
            esac

            if [ -z "$constraint" ]; then
                constraint="NONE"
            fi
        fi

        column_names+=("$column_name")
        column_types+=("$data_type")
        column_constraints+=("$constraint")

    done

    # Require Primary Key
    if [ "$pk_count" -eq 0 ]; then
        echo "Error: Every table must have a Primary Key."
        echo "Table creation cancelled."
        return 1
    fi

    # Create Table Directory
    table_path=$(get_table_dir "$CURRENT_DB" "$table_name")

    if ! mkdir "$table_path"; then
        echo "Error: Failed to create table directory."
        return 2
    fi

    # Create Schema and Data Files
    if ! touch "$table_path/schema" "$table_path/data"; then
        echo "Error: Failed to create table files."
        rm -r -- "$table_path"
        return 2
    fi

    # Save Schema
    for ((i = 0; i < columns_count; i++)); do

        if ! printf '%s|%s|%s\n' \
            "${column_names[i]}" \
            "${column_types[i]}" \
            "${column_constraints[i]}" >> "$table_path/schema"; then

            echo "Error: Failed to save schema."
            rm -r -- "$table_path"
            return 2
        fi

    done

    # Display Created Table
    echo
    echo "Table '$table_name' created successfully."
    echo "----------------------------------------"
    echo "Column | Data Type | Constraints"
    echo "----------------------------------------"

    for ((i = 0; i < columns_count; i++)); do
        echo "${column_names[i]} | ${column_types[i]} | ${column_constraints[i]}"
    done

    echo "----------------------------------------"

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

    table_path=$(get_table_dir "$CURRENT_DB" "$table_name")

    # Confirmation
    while true; do
        read -r -p "Are you sure you want to delete table '$table_name'? (y/n): " confirm

        if validate_yes_no "$confirm"; then
            break
        fi

        echo "Error: Please enter y or n."
    done

    case "$confirm" in
        y|Y)
            if rm -r -- "$table_path"; then
                echo "Table '$table_name' deleted successfully."

                if [ "$CURRENT_TABLE" = "$table_name" ]; then
                    CURRENT_TABLE=""
                fi

                return 0
            else
                echo "Error: Failed to delete table."
                return 2
            fi
            ;;

        n|N)
            echo "Deletion cancelled."
            return 0
            ;;
    esac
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

