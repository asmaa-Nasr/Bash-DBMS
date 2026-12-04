
#!/bin/bash


# Global Variables
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

DB_ROOT="$SCRIPT_DIR/databases"
readonly DB_ROOT

CURRENT_DB=""


# Load Files

source "$SCRIPT_DIR/lib/validation.sh"
source "$SCRIPT_DIR/lib/storage.sh"

source "$SCRIPT_DIR/operations/database.sh"
source "$SCRIPT_DIR/operations/table.sh"
source "$SCRIPT_DIR/operations/records.sh"

source "$SCRIPT_DIR/menus/menu.sh"


# Exit Function

exit_application() {
    echo "Goodbye!"
    exit 0
}


# Main Function

main() {
    main_menu_loop
}


main "$@"

