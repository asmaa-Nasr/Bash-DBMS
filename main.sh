
#!/bin/bash

# Global Variables

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

DB_ROOT="$SCRIPT_DIR/databases"
readonly DB_ROOT

CURRENT_DB=""

# Load Files

source "$SCRIPT_DIR/lib/validation.sh"
source "$SCRIPT_DIR/operations/database.sh"


# Main Menu Function

show_main_menu() {
    clear
    echo "           Bash DBMS - Main Menu"
    echo "1) Create Database"
    echo "2) List Databases"
    echo "3) Connect to Database"
    echo "4) Drop Database"

    if [ -n "$CURRENT_DB" ]; then
        echo "5) Disconnect Database"
        echo "6) Exit"
    else
        echo "5) Exit"
    fi

    echo -n "Enter your choice: "
}


# Main Menu Loop

main_menu_loop() {
    while true
    do
        show_main_menu
        read -r choice

        case $choice in
            1)
                create_database
                read -p "Press Enter to continue..."
                ;;

            2)
                list_databases
                read -p "Press Enter to continue..."
                ;;

            3)
                connect_database
                read -p "Press Enter to continue..."
                ;;

            4)
                drop_database
                read -p "Press Enter to continue..."
                ;;

            5)
                if [ -n "$CURRENT_DB" ]; then
                    disconnect_database
                else
                    exit_application
                fi
                read -p "Press Enter to continue..."
                ;;

            6)
                if [ -n "$CURRENT_DB" ]; then
                    exit_application
                else
                    echo "Invalid choice. Please try again."
                    read -p "Press Enter to continue..."
                fi
                ;;

            *)
                echo "Invalid choice. Please try again."
                read -p "Press Enter to continue..."
                ;;
        esac
    done
}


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

