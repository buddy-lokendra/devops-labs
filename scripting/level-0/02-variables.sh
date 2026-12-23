#!/bin/bash
#=====================================================
# Script  : 02_variables.sh
# Purpose : Learn how to create and use variables
# Author  : Lokendra Pandit
#=====================================================

# Variable banate waqt = ke aas-paas spaces nahi hote
name="Lokendra"
course="DevOps"
city="Delhi"

# Variable ki value print karne ke liye $ lagate hain
echo "Name: $name"
echo "Course: $course"
echo "City: $city"

# Curly braces se variable ka naam clear rehta hai
echo "Hello, ${name}!"

# Command ka output variable mein rakh sakte hain
current_user=$(whoami)
echo "Current user: $current_user"
