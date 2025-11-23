#!/bin/bash
APP_DIR="/var/www/laravel_app"
BRANCH="main"
DATE=$(date +"%Y-%m-%d %H:%M:%S")

echo "Starting deployment at $DATE"

cd $APP_DIR
echo "Pulling latest changes from $BRANCH branch ..."
git pull origin $BRANCH

echo "Installing dependencies and optimizing application ..."
composer install --no-dev

echo "Running database migrations"

php artisan migrate --force

echo "Clearing and caching configurations ..."
php artisan cache:clear
php artisan config:cache
php artisan route:cache
php artisan view:

echo "Deployment finished at $DATE" | tee -a deploy.log
