#!/bin/bash
set -euo pipefail

#Loads the notes data and drops the old data to avoid duplicates
mongoimport --db clinic --collection notes --type csv --headerline --drop --file /tmp/notes.csv

#Loads the prescription data and drops the old data to avoid duplicates
mongoimport --db clinic --collection prescriptions --type csv --headerline --drop --file /tmp/prescriptions.csv
