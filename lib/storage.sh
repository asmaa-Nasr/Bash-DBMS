read_schema(){
local table_path=$1

cat "$table_path/schema"
}
read_data(){
local table_path=$1
cat "$table_path/data"
}
append_record(){
local table_path=$1
local record=$2

echo "$record" >> "$table_path/data"
}
replace_data(){
local table_path=$1
local new_data=$2

if [[ -n "$new_data" ]]
then
    printf '%s\n' "$new_data" > "$table_path/data.tmp" || return 1
else
    : > "$table_path/data.tmp" || return 1
fi

mv "$table_path/data.tmp" "$table_path/data" || return 1

return 0
}
get_column_count(){
local table_path=$1

wc -l < "$table_path/schema"
}
get_column_name(){
local table_path=$1
local column_number=$2

sed -n "${column_number}p" "$table_path/schema" | cut -d'|' -f1
}
get_column_type(){
local table_path=$1
local column_number=$2
sed -n "${column_number}p" "$table_path/schema" | cut -d'|' -f2
}
get_db_path(){
local db_name=$1
echo "$DB_ROOT/$db_name"
}

get_table_dir(){
local db_name=$1
local table_name=$2
echo "$DB_ROOT/$db_name/$table_name"
}

get_schema_path(){
local table_path=$1
echo "$table_path/schema"
}

get_data_path(){
local table_path=$1
echo "$table_path/data"
}
get_pk_position(){
local table_path=$1
local pk_position

pk_position=$(sed 's/[[:space:]]*$//' "$table_path/schema" | grep -n '|PRIMARY_KEY$' | cut -d':' -f1)

    if [[ -z "$pk_position" ]]
    then
        return 1
    fi

    echo "$pk_position"
    return 0

}
get_pk_name(){
local table_path=$1
local pk_position

pk_position=$(get_pk_position "$table_path") || return 1
get_column_name "$table_path" "$pk_position"
}
get_column_constraints(){
local table_path=$1
local column_number=$2

sed -n "${column_number}p" "$table_path/schema" | cut -d'|' -f3
}
get_column_index(){
local table_path=$1
local column_name=$2
local column_index

column_index=$(grep -n "^$column_name|" "$table_path/schema" | cut -d':' -f1)
if [[ -z "$column_index" ]]
    then
        return 1
fi
echo "$column_index"
return 0
}
get_record_by_pk(){
local table_path=$1
local pk_value=$2
local pk_position
local record

pk_position=$(get_pk_position "$table_path") || return 1

while IFS= read -r record
do
	if [[ "$(echo "$record" | cut -d'|' -f"$pk_position")" == "$pk_value" ]]
        then
		echo "$record"
           	return 0
        fi
done < "$table_path/data"
return 1
}
