#!/bin/bash
mongoimport --db brewledger --collection menu_catalog \
  --jsonArray --file /seed/brewledger_mongodb_catalog.json
