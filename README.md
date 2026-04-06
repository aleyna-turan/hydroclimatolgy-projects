# Hydroclimatological Data Analysis

Four assignments from Hydroclimatological Data Analysis, working with climate and hydrological data for regions in Turkey and Chile. All analysis done in R with NetCDF data processing.

## Assignment 1 – Time Series & Spatial Mapping

Read observed and simulated river discharge from a text file and rainfall data from a NetCDF file. Plotted daily discharge time series comparing observed vs. simulated values, and created a spatial rainfall map for January 2020 using ggplot2.

**Tools:** R (ggplot2, ncdf4)

## Assignment 2 – Turkey Rainfall Analysis (1920–2024)

Processed over 100 years of gridded rainfall data for Turkey using CDO command-line tools to merge, crop, and aggregate NetCDF files. Computed annual totals and spatial means to identify the driest and wettest years. Created spatial maps comparing rainfall distribution across Turkey for both extremes.

**Tools:** R (ncdf4, fields, RColorBrewer), CDO, bash scripting

## Assignment 3 – Seasonal Trend Analysis (Alto Maipo Basin)

Analyzed seasonal trends in precipitation and temperature for the Alto Maipo basin in Chile (1980–2020). Applied the Mann-Kendall statistical test to detect significant trends in summer and winter conditions. Built a reusable plotting function that automatically interprets the trend results.

**Tools:** R (tidyverse, ncdf4, Kendall, gridExtra)

## Assignment 4 – Hydrological Modeling & Calibration

Ran the mHM (mesoscale Hydrologic Model) for the Alto Maipo basin, simulating 40 years of daily river discharge with a 20-year warm-up period. Configured the model from scratch, then calibrated it using the DDS optimization algorithm (200 iterations), improving Nash-Sutcliffe Efficiency from 0.38 to 0.57 at daily scale and from 0.49 to 0.71 at monthly scale. Analyzed seasonal discharge trends using Mann-Kendall tests to assess changes in summer and winter river flows.

**Tools:** R (ncdf4, tidyverse, lubridate, Kendall), mHM hydrological model

