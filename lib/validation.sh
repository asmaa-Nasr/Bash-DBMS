is_valid_identifier(){ 
    [[ $1 =~ ^[a-zA-Z][a-zA-Z0-9_]{0,29}$ ]]
}
validate_name(){
#database,table,col
local type=$1
local name=$2
if [[ -z "$name" ]]
then
    echo "$type can't be empty" >&2
    return 1
fi
if ! is_valid_identifier "$name"
then
	echo "Invalid $type name" >&2
	return 1
fi
return 0
}
validate_datatype(){
local data_type=${1,,}
case "$data_type" in
int|string)
	return 0
	;;
*)
	echo "Invalid data type: $1" >&2
	return 1
	;;
esac
}
database_exists(){
local db_name=$1
if [[ -d "$DB_ROOT/$db_name" ]]
then
	return 0
else
	return 1
fi
}
table_exists(){
local db_name=$1
local table_name=$2
if [[ -d "$DB_ROOT/$db_name/$table_name" ]]
then
	return 0
else
	return 1
fi
}
validate_existing_table(){
local db_name=$1
local table_name=$2
if ! validate_name table "$table_name"
then
	return 1	
fi
if ! table_exists "$db_name" "$table_name"
then
	return 1
fi
return 0

}
validate_menu_choice(){
local choice=$1
local max_choices=$2

if [[ -z "$choice" ]]
then
	return 1
fi
if [[ ! "$choice" =~ ^[0-9]+$ ]]
then
	return 1
fi
if [[ "$choice" -lt 1 || "$choice" -gt "$max_choices" ]]
then
	return 1
fi	
return 0
}
validate_yes_no(){
case "$1" in
y|Y|n|N)
	return 0
	;;
*)
	return 1
	;;
esac
}
validate_value(){
local value=$1
local data_type=${2^^}

if [[ -z "$value" ]]
then
    return 0
fi
case "$data_type" in
INT)
	[[ "$value" =~ ^-?[0-9]+$ ]]
        ;;
STRING)
        return 0
        ;;
*)
        echo "Invalid data type: $data_type" >&2
        return 1
        ;;
esac
}
