#!/bin/bash
# Main Menu
show_main_menu() {
    clear

    echo "           Bash DBMS - Main Menu"
    echo "--------------------------------------"
    echo "1) Create Database"
    echo "2) List Databases"
    echo "3) Connect to Database"
    echo "4) Drop Database"
    echo "5) Exit"
    echo "--------------------------------------"
    echo -n "Enter your choice: "
}


main_menu_loop() {
    local choice

    while true
    do
        show_main_menu
        read -r choice || exit_application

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
                if connect_database; then
                    database_menu_loop
                else
                    read -p "Press Enter to continue..."
                fi
                ;;

            4)
                drop_database
                read -p "Press Enter to continue..."
                ;;

            5)
                exit_application
                ;;

            *)
                echo "Invalid choice. Please try again."
                read -p "Press Enter to continue..."
                ;;
        esac
    done
}


# Database Menu
show_database_menu() {
    clear

    echo "           Bash DBMS - Database Menu"
    echo "--------------------------------------"
    echo "1) Create Table"
    echo "2) List Tables"
    echo "3) Drop Table"
    echo "4) Select Table"
    echo "5) Disconnect"
    echo "--------------------------------------"
    echo -n "Enter your choice: "
}


database_menu_loop() {
    local choice

    while true
    do
        show_database_menu
        read -r choice || exit_application

        case $choice in
            1)
                create_table
                read -p "Press Enter to continue..."
                ;;

            2)
                list_tables
                read -p "Press Enter to continue..."
                ;;

            3)
                drop_table
                read -p "Press Enter to continue..."
                ;;

            4)
                if select_table; then
                    table_menu_loop
                else
                    read -p "Press Enter to continue..."
                fi
                ;;

            5)
                disconnect_database
                return
                ;;

            *)
                echo "Invalid choice. Please try again."
                read -p "Press Enter to continue..."
                ;;
        esac
    done
}


# Table Menu
show_table_menu() {
    clear

    echo "           Bash DBMS - Table Menu"
    echo "--------------------------------------"
    echo "1) Insert Record"
    echo "2) Select Records"
    echo "3) Select Record"
    echo "4) Delete Record"
    echo "5) Update Record"
    echo "6) Back to Database Menu"
    echo "--------------------------------------"
    echo -n "Enter your choice: "
}


table_menu_loop() {
    local choice

    while true
    do
        show_table_menu
        read -r choice || exit_application

        case $choice in
            1)
                insert_record
                read -p "Press Enter to continue..."
                ;;

            2)
                select_records
                read -p "Press Enter to continue..."
                ;;
                
            3)
                select_record
                read -p "Press Enter to continue..."
                ;;

            4)
                delete_record
                read -p "Press Enter to continue..."
                ;;

            5)
                update_record
                read -p "Press Enter to continue..."
                ;;

            6)
                CURRENT_TABLE=""
                return
                ;;

            *)
                echo "Invalid choice. Please try again."
                read -p "Press Enter to continue..."
                ;;
        esac
    done
}
