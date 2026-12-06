#!/bin/bash

# GUI Configuration
GUI_WIDTH=600
GUI_HEIGHT=400
GUI_INPUT=""


# GUI Helper Functions
gui_info() {

    zenity --info \
        --title="Bash DBMS" \
        --text="$1" \
        --width=450 \
        --height=160
}


gui_error() {

    zenity --error \
        --title="Bash DBMS - Error" \
        --text="$1" \
        --width=450 \
        --height=160
}


gui_confirm() {

    zenity --question \
        --title="Bash DBMS - Confirmation" \
        --text="$1" \
        --width=450 \
        --height=160
}


gui_get_input() {

    GUI_INPUT=$(zenity --entry \
        --title="Bash DBMS" \
        --text="$1" \
        --width="$GUI_WIDTH")

    return $?
}


gui_show_output() {

    local output_file=$1
    local title=$2

    zenity --text-info \
        --title="$title" \
        --filename="$output_file" \
        --width="$GUI_WIDTH" \
        --height="$GUI_HEIGHT"
}



# Show Created Table
gui_show_created_table() {

    local table_name=$1
    local schema_file
    local column_name
    local data_type
    local constraints

    local -a table_rows=()

    schema_file="$(get_table_dir "$CURRENT_DB" "$table_name")/schema"

    if [[ ! -f "$schema_file" ]]; then
        gui_error "Table created, but its schema could not be displayed."
        return 1
    fi

    # Read schema and prepare rows
    while IFS='|' read -r column_name data_type constraints; do

        [[ -z "$column_name" ]] && continue

        table_rows+=("$column_name" "$data_type" "$constraints")

    done < "$schema_file"

    # Display table information
    zenity --list \
        --title="Bash DBMS - Table Created" \
        --text="Table '$table_name' created successfully!" \
        --column="Column Name" \
        --column="Data Type" \
        --column="Constraints" \
        "${table_rows[@]}" \
        --width=650 \
        --height=350
}


# Run Operation With Inputs
gui_run_operation() {

    local operation=$1
    shift

    local input=""
    local output_file
    local status
    local table_name=""

    # Save table name before shifting inputs
    if [[ "$operation" == "create_table" ]]; then
        table_name=$1
    fi

    output_file=$(mktemp) || return 1

    printf -v input '%s\n' "$@"

    "$operation" <<< "$input" > "$output_file" 2>&1
    status=$?

    if [[ "$status" -eq 0 ]]; then

        if [[ "$operation" == "create_table" ]]; then
            gui_show_created_table "$table_name"
        else
            gui_info "$(cat "$output_file")"
        fi

    else

        gui_error "$(cat "$output_file")"

    fi

    rm -f "$output_file"

    return "$status"
}


# Run Operation Without Inputs

gui_run_simple() {

    local operation=$1
    local output_file
    local status

    output_file=$(mktemp) || return 1

    "$operation" > "$output_file" 2>&1
    status=$?

    if [[ "$status" -eq 0 ]]; then

        case "$operation" in

            list_databases|list_tables)
                gui_show_output "$output_file" "Bash DBMS - $operation"
                ;;

            *)
                gui_info "$(cat "$output_file")"
                ;;

        esac

    else

        gui_error "$(cat "$output_file")"

    fi

    rm -f "$output_file"

    return "$status"
}


# Main Menu
gui_main_menu() {

    local choice
    local db_name

    while true; do

        choice=$(zenity --list \
            --title="Bash DBMS" \
            --text="Welcome to Bash DBMS!\nChoose an operation:" \
            --column="Main Menu" \
            "Create Database" \
            "List Databases" \
            "Connect to Database" \
            "Drop Database" \
            "Exit" \
            --width="$GUI_WIDTH" \
            --height="$GUI_HEIGHT")

        if [[ $? -ne 0 ]]; then
            return
        fi

        case "$choice" in

            "Create Database")

                while true; do

                    if ! gui_get_input "Enter database name:"; then
                        break
                    fi

                    db_name="$GUI_INPUT"

                    if ! validate_name database "$db_name"; then
                        gui_error "Invalid database name. Use a valid identifier and try again."
                        continue
                    fi

                    if database_exists "$db_name"; then
                        gui_error "Database '$db_name' already exists."
                        continue
                    fi

                    gui_run_operation create_database "$db_name"
                    break

                done

                ;;

            "List Databases")

                gui_run_simple list_databases

                ;;

            "Connect to Database")

                while true; do

                    if ! gui_get_input "Enter database name:"; then
                        break
                    fi

                    db_name="$GUI_INPUT"

                    if ! validate_name database "$db_name"; then
                        gui_error "Invalid database name. Please try again."
                        continue
                    fi

                    if ! database_exists "$db_name"; then
                        gui_error "Database '$db_name' does not exist."
                        continue
                    fi

                    if gui_run_operation connect_database "$db_name"; then
                        gui_database_menu
                    fi

                    break

                done

                ;;

            "Drop Database")

                while true; do

                    if ! gui_get_input "Enter database name:"; then
                        break
                    fi

                    db_name="$GUI_INPUT"

                    if ! validate_name database "$db_name"; then
                        gui_error "Invalid database name. Please try again."
                        continue
                    fi

                    if ! database_exists "$db_name"; then
                        gui_error "Database '$db_name' does not exist."
                        continue
                    fi

                    if gui_confirm "Are you sure you want to delete database '$db_name'?"; then
                        gui_run_operation drop_database "$db_name" "y"
                    fi

                    break

                done

                ;;

            "Exit")

                if gui_confirm "Are you sure you want to exit?"; then
                    exit_application
                fi

                ;;

        esac

    done
}

# Database Menu
gui_database_menu() {

    local choice
    local table_name

    while true; do

        choice=$(zenity --list \
            --title="Bash DBMS - Database" \
            --text="Connected Database: $CURRENT_DB\nChoose an operation:" \
            --column="Database Menu" \
            "Create Table" \
            "List Tables" \
            "Drop Table" \
            "Select Table" \
            "Disconnect" \
            --width="$GUI_WIDTH" \
            --height="$GUI_HEIGHT")

        if [[ $? -ne 0 ]]; then

            disconnect_database >/dev/null 2>&1
            CURRENT_DB=""
            CURRENT_TABLE=""

            return

        fi

        case "$choice" in

            "Create Table")

                gui_create_table

                ;;

            "List Tables")

                gui_run_simple list_tables

                ;;

            "Drop Table")

                while true; do

                    if ! gui_get_input "Enter table name:"; then
                        break
                    fi

                    table_name="$GUI_INPUT"

                    if ! validate_name table "$table_name"; then
                        gui_error "Invalid table name. Please try again."
                        continue
                    fi

                    if ! table_exists "$CURRENT_DB" "$table_name"; then
                        gui_error "Table '$table_name' does not exist."
                        continue
                    fi

                    if gui_confirm "Are you sure you want to delete table '$table_name'?"; then
                        gui_run_operation drop_table "$table_name" "y"
                    fi

                    break

                done

                ;;

            "Select Table")

                while true; do

                    if ! gui_get_input "Enter table name:"; then
                        break
                    fi

                    table_name="$GUI_INPUT"

                    if ! validate_name table "$table_name"; then
                        gui_error "Invalid table name. Please try again."
                        continue
                    fi

                    if ! table_exists "$CURRENT_DB" "$table_name"; then
                        gui_error "Table '$table_name' does not exist."
                        continue
                    fi

                    if gui_run_operation select_table "$table_name"; then
                        gui_table_menu
                    fi

                    break

                done

                ;;

            "Disconnect")

                disconnect_database
                CURRENT_TABLE=""

                gui_info "Disconnected successfully."

                return

                ;;

        esac

        if [[ -z "$CURRENT_DB" ]]; then
            return
        fi

    done
}



# Create Table Through GUI
gui_create_table() {

    local table_name
    local columns_count
    local column_name
    local data_type
    local pk_count=0
    local current_is_pk
    local i
    local existing_column
    local duplicate

    local -a answers=()
    local -a column_names=()

    # Table Name
    while true; do

        if ! gui_get_input "Enter table name:"; then
            return
        fi

        table_name="$GUI_INPUT"

        if ! validate_name table "$table_name"; then
            gui_error "Invalid table name. Please try again."
            continue
        fi

        if table_exists "$CURRENT_DB" "$table_name"; then
            gui_error "Table '$table_name' already exists."
            continue
        fi

        break

    done

    answers+=("$table_name")

    # Number of Columns
    while true; do

        if ! gui_get_input "Enter number of columns:"; then
            return
        fi

        columns_count="$GUI_INPUT"

        if [[ ! "$columns_count" =~ ^[1-9][0-9]*$ ]]; then
            gui_error "Please enter a valid positive number."
            continue
        fi

        break

    done

    answers+=("$columns_count")

    # Collect Columns and Constraints
    for ((i = 1; i <= columns_count; i++)); do

        current_is_pk=0

        # Column Name
        while true; do

            if ! gui_get_input "Enter name for column $i:"; then
                return
            fi

            column_name="$GUI_INPUT"

            if ! is_valid_identifier "$column_name"; then
                gui_error "Invalid column name. Please try again."
                continue
            fi

            duplicate=0

            for existing_column in "${column_names[@]}"; do

                if [[ "${existing_column,,}" == "${column_name,,}" ]]; then
                    duplicate=1
                    break
                fi

            done

            if [[ "$duplicate" -eq 1 ]]; then
                gui_error "Column '$column_name' already exists."
                continue
            fi

            break

        done

        column_names+=("$column_name")
        answers+=("$column_name")

        # Data Type
        while true; do

            if ! gui_get_input "Enter data type for '$column_name' (INT/STRING):"; then
                return
            fi

            data_type="${GUI_INPUT,,}"

            if ! validate_datatype "$data_type"; then
                gui_error "Invalid data type. Enter INT or STRING."
                continue
            fi

            break

        done

        answers+=("$data_type")

        # Primary Key
        if [[ "$pk_count" -eq 0 ]]; then

            if [[ "$i" -eq "$columns_count" ]]; then

                if ! gui_confirm "A Primary Key is required. Make '$column_name' the Primary Key?"; then
                    gui_error "Table creation cancelled. Every table must have a Primary Key."
                    return
                fi

                answers+=("y")
                pk_count=1
                current_is_pk=1

            else

                if gui_confirm "Make '$column_name' a PRIMARY KEY?"; then
                    answers+=("y")
                    pk_count=1
                    current_is_pk=1
                else
                    answers+=("n")
                fi

            fi

        fi

        # Additional Constraints
        # A Primary Key does not receive NOT NULL / UNIQUE questions.
        # Every non-primary-key column does.

        if [[ "$current_is_pk" -eq 0 ]]; then

            if gui_confirm "Apply NOT NULL to '$column_name'?"; then
                answers+=("y")
            else
                answers+=("n")
            fi

            if gui_confirm "Apply UNIQUE to '$column_name'?"; then
                answers+=("y")
            else
                answers+=("n")
            fi

        fi

    done

    # Execute Create Table
    gui_run_operation create_table "${answers[@]}"
}



# ==========================================
# Table Menu
# ==========================================

gui_table_menu() {

    local choice

    while true; do

        choice=$(zenity --list \
            --title="Bash DBMS - Table" \
            --text="Database: $CURRENT_DB\nSelected Table: $CURRENT_TABLE\nChoose an operation:" \
            --column="Table Menu" \
            "Insert Record" \
            "Select Records" \
            "Select Record" \
            "Delete Record" \
            "Update Record" \
            "Back to Database Menu" \
            --width="$GUI_WIDTH" \
            --height="$GUI_HEIGHT")

        if [[ $? -ne 0 ]]; then
            CURRENT_TABLE=""
            return
        fi

        
        case "$choice" in

            "Insert Record")
                gui_insert_record
                ;;

            "Select Records")
                gui_select_records
                ;;

            "Select Record")
                gui_select_record
                ;;

            "Delete Record")
                gui_delete_record
                ;;

            "Update Record")
                gui_update_record
                ;;

            "Back to Database Menu")
                CURRENT_TABLE=""
                return
                ;;

        esac


    done
}

gui_insert_record() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local column_count
    column_count=$(get_column_count "$table_path")

    local column_number=1
    local column_name
    local value
    local -a values=()

    while [[ $column_number -le $column_count ]]
    do
        column_name=$(get_column_name "$table_path" "$column_number")

        if ! gui_get_input "Enter value for $column_name:"
        then
            return 0
        fi

        values+=("$GUI_INPUT")

        column_number=$((column_number + 1))
    done

    gui_run_operation insert_record "${values[@]}"
}

gui_delete_record() {

    local pk_value
    local confirmation

    if ! gui_get_input "Enter the Primary Key value to delete:"
    then
        return 0
    fi

    pk_value=$GUI_INPUT

    if ! gui_confirm "Are you sure you want to delete the record with Primary Key: $pk_value?"
    then
        return 0
    fi

    confirmation="y"

    gui_run_operation delete_record "$pk_value" "$confirmation"
}

gui_update_record() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local pk_name
    pk_name=$(get_pk_name "$table_path")

    local pk_value
    local column_name
    local new_value
    local confirmation

    if ! gui_get_input "Enter $pk_name of the record to update:"
    then
        return 0
    fi

    pk_value=$GUI_INPUT

    local -a columns=()
    local column_count
    local column_number=1
    local column

    column_count=$(get_column_count "$table_path")

    while [[ $column_number -le $column_count ]]
    do
        column=$(get_column_name "$table_path" "$column_number")
        columns+=("$column")
        column_number=$((column_number + 1))
    done

    column_name=$(zenity --list \
        --title="Update Record" \
        --text="Choose the column to update:" \
        --column="Column Name" \
        "${columns[@]}" \
        --width="$GUI_WIDTH" \
        --height="$GUI_HEIGHT") || return 0

    if ! gui_get_input "Enter the new value for $column_name:"
    then
        return 0
    fi

    new_value=$GUI_INPUT

    if ! gui_confirm "Are you sure you want to update $column_name for record $pk_value?"
    then
        return 0
    fi

    confirmation="y"

    gui_run_operation update_record \
        "$pk_value" "$column_name" "$new_value" "$confirmation"
}

gui_select_records() {

    local output_file
    local status

    output_file=$(mktemp) || return 1

    select_records > "$output_file" 2>&1
    status=$?

    if [[ "$status" -eq 0 ]]; then
        gui_show_output "$output_file" "Bash DBMS - Records"
    else
        gui_error "$(cat "$output_file")"
    fi

    rm -f "$output_file"

    return "$status"
}

# ==========================================
# Insert Record
# ==========================================

gui_insert_record() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local column_count
    column_count=$(get_column_count "$table_path")

    local column_number=1
    local column_name
    local column_type
    local constraints
    local value
    local existing_record
    local existing_value
    local duplicate

    local -a values=()

    while [[ $column_number -le $column_count ]]
    do
        column_name=$(get_column_name "$table_path" "$column_number")
        column_type=$(get_column_type "$table_path" "$column_number")
        constraints=$(get_column_constraints "$table_path" "$column_number")

        while true
        do
            if ! gui_get_input "Enter value for $column_name:"
            then
                return 0
            fi

            value="$GUI_INPUT"

            # Check pipe delimiter
            if [[ "$value" == *"|"* ]]
            then
                gui_error "Values cannot contain |"
                continue
            fi

            # Check NOT NULL and PRIMARY KEY
            if [[ -z "$value" && ( "$constraints" == *"NOT_NULL"* || "$constraints" == *"PRIMARY_KEY"* ) ]]
            then
                gui_error "$column_name cannot be empty."
                continue
            fi

            # Check data type
            if ! validate_value "$value" "$column_type"
            then
                gui_error "Invalid value for $column_name. Expected $column_type."
                continue
            fi

            # Check UNIQUE and PRIMARY KEY
            duplicate=0

            if [[ "$constraints" == *"UNIQUE"* || "$constraints" == *"PRIMARY_KEY"* ]]
            then
                if [[ -n "$value" && -f "$table_path/data" ]]
                then
                    while IFS= read -r existing_record
                    do
                        existing_value=$(echo "$existing_record" | cut -d'|' -f"$column_number")

                        if [[ "$value" == "$existing_value" ]]
                        then
                            duplicate=1
                            break
                        fi
                    done < "$table_path/data"
                fi
            fi

            if [[ "$duplicate" -eq 1 ]]
            then
                gui_error "$column_name must be unique. Value already exists."
                continue
            fi

            break
        done

        values+=("$value")
        column_number=$((column_number + 1))
    done

    gui_run_operation insert_record "${values[@]}"
}


# ==========================================
# Select One Record
# ==========================================

gui_select_record() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local pk_name
    pk_name=$(get_pk_name "$table_path")

    if [[ $? -ne 0 || -z "$pk_name" ]]
    then
        gui_error "Could not get the Primary Key column."
        return 1
    fi

    local pk_value

    if ! gui_get_input "Enter $pk_name to search:"
    then
        return 0
    fi

    pk_value="$GUI_INPUT"

    gui_run_operation select_record "$pk_value"
}


# ==========================================
# Delete Record
# ==========================================

gui_delete_record() {

    local pk_value
    local confirmation

    if ! gui_get_input "Enter the Primary Key value to delete:"
    then
        return 0
    fi

    pk_value=$GUI_INPUT

    if ! gui_confirm "Are you sure you want to delete the record with Primary Key: $pk_value?"
    then
        return 0
    fi

    confirmation="y"

    gui_run_operation delete_record "$pk_value" "$confirmation"
}


# ==========================================
# Update Record
# ==========================================

gui_update_record() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local pk_name
    pk_name=$(get_pk_name "$table_path")

    if [[ $? -ne 0 || -z "$pk_name" ]]
    then
        gui_error "Could not get the Primary Key column."
        return 1
    fi

    local pk_value
    local column_name
    local new_value
    local confirmation

    if ! gui_get_input "Enter $pk_name of the record to update:"
    then
        return 0
    fi

    pk_value=$GUI_INPUT

    local -a columns=()
    local column_count
    local column_number=1
    local column

    column_count=$(get_column_count "$table_path")

    while [[ $column_number -le $column_count ]]
    do
        column=$(get_column_name "$table_path" "$column_number")
        columns+=("$column")
        column_number=$((column_number + 1))
    done

    column_name=$(zenity --list \
        --title="Update Record" \
        --text="Choose the column to update:" \
        --column="Column Name" \
        "${columns[@]}" \
        --width="$GUI_WIDTH" \
        --height="$GUI_HEIGHT") || return 0

    if ! gui_get_input "Enter the new value for $column_name:"
    then
        return 0
    fi

    new_value=$GUI_INPUT

    if ! gui_confirm "Are you sure you want to update $column_name for record $pk_value?"
    then
        return 0
    fi

    confirmation="y"

    gui_run_operation update_record \
        "$pk_value" "$column_name" "$new_value" "$confirmation"
}


# ==========================================
# Select All Records
# ==========================================

gui_select_records() {

    local table_path
    table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

    local schema_file="$table_path/schema"
    local data_file="$table_path/data"

    local column_name
    local data_type
    local constraints
    local record
    local field

    local -a columns=()
    local -a rows=()
    local -a fields=()
    local -a zenity_args=()

    # Read column names from schema
    while IFS='|' read -r column_name data_type constraints
    do
        [[ -z "$column_name" ]] && continue
        columns+=("$column_name")
    done < "$schema_file"

    # Check if table has records
    if [[ ! -s "$data_file" ]]
    then
        gui_info "No records found in this table."
        return 0
    fi

    # Read records
    while IFS= read -r record
    do
        [[ -z "$record" ]] && continue

        IFS='|' read -r -a fields <<< "$record"

        for field in "${fields[@]}"
        do
            rows+=("$field")
        done

    done < "$data_file"

    # Prepare Zenity columns
    zenity_args=(
        --list
        --title="Bash DBMS - Records"
        --text="Records in table: $CURRENT_TABLE"
        --width=750
        --height=450
    )

    for column_name in "${columns[@]}"
    do
        zenity_args+=(--column="$column_name")
    done

    # Display records
    zenity "${zenity_args[@]}" "${rows[@]}"
}


# GUI Entry Point
gui_main() {

    if ! command -v zenity >/dev/null 2>&1; then
        echo "Error: Zenity is not installed."
        return 1
    fi

    gui_main_menu
}

