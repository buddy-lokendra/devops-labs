#!bin/bash
#=====================================================
# Script  : 01_hello.sh
# Purpose : Learn how to print text on the screen
# Author  : Lokendra Pandit
#=====================================================

# echo prints text on the screen
echo "Hello, World!"


# Print multiple lines
echo "My name is Lokendra"
echo "I am learning Shell Scripting"

# Print an empty line.
echo


# -e enables special characters like \n (new line) and \t (tab)
echo -e "Line 1\nLine 2\nLine 3"
echo -e "Name:\tLokendra"

# printf gives more control over the format
printf "%s is learning %s\n" "Lokendra" "DevOps"

# Built-in commands can be printed using $( )
echo "Today's date is: $(date '+%Y-%m-%d')"
echo "Current user  : $(whoami)"
echo "Current folder: $(pwd)"

