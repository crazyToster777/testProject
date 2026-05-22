#!/bin/sh
set -e

echo "Running database migrations..."
node scripts/migrate.mjs

echo "Starting server..."
exec node_modules/.bin/react-router-serve ./build/server/index.js