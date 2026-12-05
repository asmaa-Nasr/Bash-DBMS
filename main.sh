
#!/bin/bash

# ==========================================
# Global Variables
# ==========================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

DB_ROOT="$SCRIPT_DIR/databases"
readonly DB_ROOT

CURRENT_DB=""
CURRENT_TABLE=""

# Create databases directory if it does not exist
mkdir -p "$DB_ROOT"


# ==========================================
# Load Libraries
# ==========================================

source "$SCRIPT_DIR/lib/validation.sh"
source "$SCRIPT_DIR/lib/storage.sh"


# ==========================================
# Load Operations
# ==========================================

source "$SCRIPT_DIR/operations/database.sh"
source "$SCRIPT_DIR/operations/table.sh"
source "$SCRIPT_DIR/operations/records.sh"


# ==========================================
# Load Interfaces
# ==========================================

source "$SCRIPT_DIR/menus/menu.sh"
source "$SCRIPT_DIR/gui/gui.sh"


# ==========================================
# Exit Function
# ==========================================

exit_application() {
    echo "Goodbye!"
    exit 0
}


# ==========================================
# Main Function
# ==========================================

main() {

    local interface
    local status

    # Check if GUI can be started
    if ! command -v zenity >/dev/null 2>&1 ||
       [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then

        echo "GUI is not available."
        echo "Starting Command Line Interface (CLI)..."
        main_menu_loop
        return
    fi

    # Choose Interface
    interface=$(zenity --list \
        --title="Bash DBMS" \
        --text="Welcome to Bash DBMS!\n\nChoose your interface:" \
        --column="Interface" \
        "GUI" \
        "CLI" \
        --width=500 \
        --height=350)

    status=$?

    # Handle window cancellation
    if [[ "$status" -ne 0 ]]; then
        exit_application
    fi

    # Run Selected Interface
    case "$interface" in

        GUI)
            gui_main
            ;;

        CLI)
            main_menu_loop
            ;;

        *)
            exit_application
            ;;

    esac
}


# ==========================================
# Run Application
# ==========================================

main "$@"

