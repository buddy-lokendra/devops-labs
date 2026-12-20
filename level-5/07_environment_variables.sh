#!/bin/bash
#=====================================================
# Script  : 07_environment_variables.sh
# Purpose : Share environment variables with child processes
# Author  : Lokendra Pandit
#=====================================================

APP_NAME="MyApp"
export APP_ENV="development"

echo "===== Current Script ====="
echo "App Name: $APP_NAME"
echo "App Env : $APP_ENV"

echo
echo "===== Child Bash ====="

bash -c '
    echo "App Name: ${APP_NAME:-unset}"
    echo "App Env : ${APP_ENV:-unset}"
'
