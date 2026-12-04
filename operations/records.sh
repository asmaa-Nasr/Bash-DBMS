insert_record() {
local table_path
table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")
local column_count
column_count=$(get_column_count "$table_path")
local record=""
local column_name
local column_type
local constraints
local value
local existing_record
local existing_value
local column_number=1

while [[ $column_number -le $column_count ]]
do
	column_name=$(get_column_name "$table_path" "$column_number")
	column_type=$(get_column_type "$table_path" "$column_number")
	constraints=$(get_column_constraints "$table_path" "$column_number")

        read -r -p "Enter $column_name: " value || return 1
	if [[ "$value" == *"|"* ]]
	then
    		echo "Values cannot contain |"
    		return 1
	fi
	if [[ -z "$value" && ( "$constraints" == *"NOT_NULL"* || "$constraints" == *"PRIMARY_KEY"* ) ]]
	then
    		echo "$column_name cannot be empty."
    		return 1
	fi
	if ! validate_value "$value" "$column_type"
	then
    		echo "Invalid value for $column_name. Expected $column_type."
    		return 1
	fi
	if [[ "$constraints" == *"UNIQUE"* || "$constraints" == *"PRIMARY_KEY"* ]]
	then
    		if [[ -n "$value" ]]
    		then
        		while IFS= read -r existing_record
        		do
            			existing_value=$(echo "$existing_record" | cut -d'|' -f"$column_number")

            			if [[ "$value" == "$existing_value" ]]
            			then
                			echo "$column_name must be unique. Value already exists."
                			return 1
            			fi
        		done < "$table_path/data"
    		fi
	fi
	if [[ $column_number -eq 1 ]]
	then
    		record="$value"
	else
    		record="$record|$value"
	fi

        column_number=$((column_number + 1))
done
append_record "$table_path" "$record"
echo "Record inserted successfully."
}
select_records() {
local table_path
table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")
local column_count
column_count=$(get_column_count "$table_path")

local column_number=1
local column_name
local header=""
while [[ $column_number -le $column_count ]]
do
    column_name=$(get_column_name "$table_path" "$column_number")

    if [[ -z "$header" ]]
    then
        header="$column_name"
    else
        header="$header | $column_name"
    fi

    column_number=$((column_number + 1))
done

echo "$header"
if [[ ! -s "$table_path/data" ]]
then
    echo "No records found."
    return 0
fi

read_data "$table_path"
}
select_record() {
local table_path
table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

local pk_position
pk_position=$(get_pk_position "$table_path")

if [[ $? -ne 0 ]]
then
    echo "No primary key defined for this table."
    return 1
fi
local pk_name
pk_name=$(get_pk_name "$table_path")

local pk_value
read -r -p "Enter $pk_name: " pk_value || return 1
local record
record=$(get_record_by_pk "$table_path" "$pk_value")

if [[ $? -ne 0 ]]
then
    echo "No record found with $pk_name: $pk_value"
    return 1
fi
local column_count
column_count=$(get_column_count "$table_path")

local column_number=1
local column_name
local header=""

while [[ $column_number -le $column_count ]]
do
    column_name=$(get_column_name "$table_path" "$column_number")

    if [[ -z "$header" ]]
    then
        header="$column_name"
    else
        header="$header | $column_name"
    fi

    column_number=$((column_number + 1))
done

echo "$header"
echo "$record"
}
delete_record() {
local table_path
table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")
local pk_position
local pk_value
local record
pk_position=$(get_pk_position "$table_path")

if [[ $? -ne 0 ]]
then
    echo "No primary key defined for this table."
    return 1
fi
read -r -p "Enter the Primary Key value to delete: " pk_value || return 1
local new_data=""
local found=false

while IFS= read -r record
do
	local existing_value
	existing_value=$(echo "$record" | cut -d'|' -f"$pk_position")
	if [[ "$existing_value" == "$pk_value" ]]
	then
    		found=true
	fi
	if [[ "$existing_value" != "$pk_value" ]]
	then
    		if [[ -z "$new_data" ]]
    		then
        		new_data="$record"
    		else
        		new_data="$new_data"$'\n'"$record"
    		fi
	fi
done < "$table_path/data"
if [[ "$found" == false ]]
then
    echo "No record found with Primary Key: $pk_value"
    return 1
fi
local confirmation
read -r -p "Are you sure you want to delete this record? (y/n): " confirmation || return 1

if ! validate_yes_no "$confirmation"
then
    echo "Invalid choice. Deletion cancelled."
    return 1
fi

if [[ "$confirmation" == "n" || "$confirmation" == "N" ]]
then
    echo "Deletion cancelled."
    return 0
fi
if ! replace_data "$table_path" "$new_data"
then
    echo "Failed to delete record."
    return 1
fi

echo "Record deleted successfully."
}
update_record() {
local table_path
table_path=$(get_table_dir "$CURRENT_DB" "$CURRENT_TABLE")

local pk_position
pk_position=$(get_pk_position "$table_path")

if [[ $? -ne 0 ]]
then
    echo "No primary key defined for this table."
    return 1
fi
local pk_name
pk_name=$(get_pk_name "$table_path")

local pk_value
read -r -p "Enter $pk_name of the record to update: " pk_value || return 1
local old_record
old_record=$(get_record_by_pk "$table_path" "$pk_value")

if [[ $? -ne 0 ]]
then
    echo "No record found with $pk_name: $pk_value"
    return 1
fi
local column_name
read -r -p "Enter the column name to update: " column_name || return 1

if ! is_valid_identifier "$column_name"
then
    echo "Invalid column name."
    return 1
fi

local column_index
column_index=$(get_column_index "$table_path" "$column_name")

if [[ $? -ne 0 ]]
then
    echo "Column not found: $column_name"
    return 1
fi
local column_type
column_type=$(get_column_type "$table_path" "$column_index")

local constraints
constraints=$(get_column_constraints "$table_path" "$column_index")
local new_value
read -r -p "Enter the new value for $column_name: " new_value || return 1

if [[ "$new_value" == *"|"* ]]
then
    echo "Values cannot contain |"
    return 1
fi

if [[ -z "$new_value" && ( "$constraints" == *"NOT_NULL"* || "$constraints" == *"PRIMARY_KEY"* ) ]]
then
    echo "$column_name cannot be empty."
    return 1
fi

if ! validate_value "$new_value" "$column_type"
then
    echo "Invalid value for $column_name. Expected $column_type."
    return 1
fi
if [[ "$constraints" == *"UNIQUE"* || "$constraints" == *"PRIMARY_KEY"* ]]
then
    if [[ -n "$new_value" ]]
    then
        local existing_record
        local existing_value
        local existing_pk

        while IFS= read -r existing_record
        do
            existing_value=$(echo "$existing_record" | cut -d'|' -f"$column_index")
            existing_pk=$(echo "$existing_record" | cut -d'|' -f"$pk_position")

            if [[ "$existing_pk" != "$pk_value" && "$existing_value" == "$new_value" ]]
            then
                echo "$column_name must be unique. Value already exists."
                return 1
            fi
        done < "$table_path/data"
    fi
fi
local column_count
column_count=$(get_column_count "$table_path")

local updated_record=""
local column_number=1
local value

while [[ $column_number -le $column_count ]]
do
    if [[ $column_number -eq $column_index ]]
    then
        value="$new_value"
    else
        value=$(echo "$old_record" | cut -d'|' -f"$column_number")
    fi

    if [[ $column_number -eq 1 ]]
    then
    	updated_record="$value"
    else
    	updated_record="$updated_record|$value"
    fi

    column_number=$((column_number + 1))
done
local new_data=""
local record

while IFS= read -r record
do
    if [[ "$(echo "$record" | cut -d'|' -f"$pk_position")" == "$pk_value" ]]
    then
        record="$updated_record"
    fi

    if [[ -z "$new_data" ]]
    then
        new_data="$record"
    else
        new_data="$new_data"$'\n'"$record"
    fi
done < "$table_path/data"
local confirmation
read -r -p "Are you sure you want to update this record? (y/n): " confirmation || return 1

if ! validate_yes_no "$confirmation"
then
    echo "Invalid choice. Update cancelled."
    return 1
fi

if [[ "$confirmation" == "n" || "$confirmation" == "N" ]]
then
    echo "Update cancelled."
    return 0
fi

if ! replace_data "$table_path" "$new_data"
then
    echo "Failed to update record."
    return 1
fi

echo "Record updated successfully."
}
