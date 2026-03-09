#!/bin/bash

FILE="students.txt"
LOGFILE="student_log.txt"
BACKUPFILE="students_backup.txt"

# ===== Colors =====
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# ===== Function: Log Action =====
log_action() {
    echo "$(date) - $1" >> "$LOGFILE"
}

# ===== Function: Validate Number =====
is_number() {
    [[ "$1" =~ ^[0-9]+$ ]]
}

# ==============================
# Function: Add Student
# ==============================
add_student() {

    echo "Enter Name:"
    read name

    # Roll validation
    while true
    do
        echo "Enter Roll Number (numbers only):"
        read roll
        if is_number "$roll"
        then
            break
        else
            echo -e "${RED}Invalid Roll Number! Numbers only.${NC}"
        fi
    done

    # Age validation
    while true
    do
        echo "Enter Age (numbers only):"
        read age
        if is_number "$age"
        then
            break
        else
            echo -e "${RED}Invalid Age! Numbers only.${NC}"
        fi
    done

    echo "Enter Class:"
    read class

    if grep -q "^$roll|" "$FILE" 2>/dev/null
    then
        echo -e "${RED}Error: Roll Number already exists!${NC}"
        log_action "Failed to add student (Duplicate Roll: $roll)"
    else
        echo "$roll|$name|$age|$class" >> "$FILE"
        echo -e "${GREEN}Student added successfully!${NC}"
        log_action "Added student Roll: $roll"
    fi
}

# ==============================
# Function: Search Student
# ==============================
search_student() {

    if [ ! -f "$FILE" ]; then
        echo -e "${RED}No records found.${NC}"
        return
    fi

    echo "Search By:"
    echo "1. Roll Number"
    echo "2. Name"
    echo "3. Class"
    read option

    case $option in
        1)
            echo "Enter Roll Number:"
            read roll
            result=$(grep "^$roll|" "$FILE")
            ;;
        2)
            echo "Enter Name:"
            read name
            result=$(grep -i "|$name|" "$FILE")
            ;;
        3)
            echo "Enter Class:"
            read class
            result=$(grep -i "|$class$" "$FILE")
            ;;
        *)
            echo -e "${RED}Invalid search option.${NC}"
            return
            ;;
    esac

    if [ -z "$result" ]
    then
        echo -e "${RED}No record found.${NC}"
    else
        echo -e "${BLUE}Record Found:${NC}"
        echo "--------------------------------"
        echo "$result" | while IFS="|" read roll name age class
        do
            echo "Roll : $roll"
            echo "Name : $name"
            echo "Age  : $age"
            echo "Class: $class"
            echo "--------------------------------"
        done
    fi
}

# ==============================
# Function: View All Students
# ==============================
view_students() {

    if [ ! -s "$FILE" ]
    then
        echo -e "${RED}No records found.${NC}"
    else
        echo -e "${BLUE}All Students:${NC}"
        echo "--------------------------------"
        while IFS="|" read roll name age class
        do
            echo "Roll : $roll"
            echo "Name : $name"
            echo "Age  : $age"
            echo "Class: $class"
            echo "--------------------------------"
        done < "$FILE"
    fi
}

# ==============================
# Function: Remove Student
# ==============================
remove_student() {

    if [ ! -f "$FILE" ]; then
        echo -e "${RED}No records available.${NC}"
        return
    fi

    echo "Enter Roll Number to Remove:"
    read roll

    if ! grep -q "^$roll|" "$FILE"
    then
        echo -e "${RED}Roll Number not found.${NC}"
        return
    fi

    echo -e "${YELLOW}Are you sure you want to delete Roll $roll? (yes/no)${NC}"
    read confirm

    if [ "$confirm" = "yes" ]
    then
        cp "$FILE" "$BACKUPFILE"
        grep -v "^$roll|" "$FILE" > temp.txt
        mv temp.txt "$FILE"
        echo -e "${GREEN}Student removed successfully!${NC}"
        log_action "Removed student Roll: $roll (Backup created)"
    else
        echo -e "${BLUE}Deletion cancelled.${NC}"
    fi
}

# ==============================
# Main Menu Loop
# ==============================
while true
do
    echo ""
    echo -e "${YELLOW}==============================${NC}"
    echo -e "${YELLOW}  STUDENT MANAGEMENT SYSTEM   ${NC}"
    echo -e "${YELLOW}==============================${NC}"
    echo "1. Add Student"
    echo "2. Search Student"
    echo "3. View All Students"
    echo "4. Remove Student"
    echo "5. Exit"
    echo "=============================="
    echo -n "Enter your choice: "
    read choice

    case $choice in
        1) add_student ;;
        2) search_student ;;
        3) view_students ;;
        4) remove_student ;;
        5)
            echo -e "${GREEN}Exiting program...${NC}"
            break
            ;;
        *)
            echo -e "${RED}Invalid option. Please try again.${NC}"
            ;;
    esac
done
