#!/bin/bash

## Assignment 02 - Turkey rainfall analysis
## ZVX114Z Hydroclimatological Data Analysis

## Step 1: Merge pre1950 and v31 files
cdo mergetime \
  data/rr_ens_mean_0.25deg_reg_pre1950.nc \
  data/rr_ens_mean_0.25deg_reg_v31.0e.nc \
  data/rr_merged.nc

## Step 2: Crop to Turkey (lon 26-45, lat 36-42)
cdo -b 32 sellonlatbox,26,45,36,42 \
  data/rr_merged.nc \
  data/rr_turkey.nc

## Step 3: Annual total rainfall (daily -> yearly sum)
cdo yearsum \
  data/rr_turkey.nc \
  data/rr_turkey_yearsum.nc

## Step 4: Spatial field mean (map -> one value per year)
cdo fldmean \
  data/rr_turkey_yearsum.nc \
  data/rr_turkey_fldmean.nc

echo "All done!"
