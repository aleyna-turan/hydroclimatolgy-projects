# ============================================
# ZVX114Z - Assignment 01
# Author: Aleyna Turan
# Date: February 2026
# ============================================

# --- Loading libraries ---
# ggplot2 → for making plots
# ncdf4   → for reading netCDF files

library(ggplot2)
library(ncdf4)

# --- Reading data ---

ts_data <- read.table("data/file.txt", header = TRUE)

head(ts_data)      
str(ts_data)      

# --- Building a date column ---

ts_data$date <- as.Date(
  paste(ts_data$Year, ts_data$Mon, ts_data$Day, sep = "-"),
  format = "%Y-%m-%d"
)

# --- Checking it eorked ---
head(ts_data$date)
class(ts_data$date) 

# --- Ploting the time series ---

# --- Plotting the time series ---
# We need BOTH Qobs and Qsim on the same plot

p_ts <- ggplot(ts_data, aes(x = date)) +
  # Observed discharge - solid line
  geom_line(aes(y = Qobs_0000000398, colour = "Observed"), 
            linewidth = 0.6) +
  # Simulated discharge - dashed line  
  geom_line(aes(y = Qsim_0000000398, colour = "Simulated"), 
            linewidth = 0.6, linetype = "dashed") +
  # Manual colours for the legend
  scale_colour_manual(
    name   = "",
    values = c("Observed" = "pink", "Simulated" = "steelblue")
  ) +
  labs(
    title = "Daily Discharge – Station 0000000398",
    x     = "Date",
    y     = "Q [m3/s]"
  ) +
  theme_bw() +
  theme(
    legend.position = "right",
    panel.background = element_rect(fill = "gray94"),
    plot.background = element_rect(fill = "white")
  )

print(p_ts)
# --- Saving the plot as PDF ---

pdf("timeseries_plot.pdf", width = 10, height = 6)
print(p_ts)
dev.off() 


# --- Reading the data from netCDF ---

nc <- nc_open("data/array.nc")

# --- Exploring the file so we can have a better understanding ---

print(nc)

# --- Extracting longitude, latitude and rainfall ---

lon  <- ncvar_get(nc, "longitude")   # 40 longitude values
lat  <- ncvar_get(nc, "latitude")    # 32 latitude values
rr   <- ncvar_get(nc, "rr")          # rainfall array: 40 x 32 x 12


dim(rr)        # should show 40 32 12
range(lon)     # longitude range
range(lat)     # latitude range
# --- Extracting just the first time step (January 2020) ---
# rr has 3 dimensions: longitude, latitude, time
# We want all longitudes, all latitudes, but only time step 1

rr_t1 <- rr[, , 1]

# --- Checking ---
dim(rr_t1)       # should now be 40 32 (just lon x lat, no time)
range(rr_t1, na.rm = TRUE)   # what is the rainfall range in mm? 13.1-196.9

# --- Expanding lon and lat into a full grid ---
# expand.grid() creates every combination of lon and lat

map_df <- expand.grid(lon = lon, lat = lat)

# --- Adding the rainfall values ---
# as.vector() flattens the 2D matrix into a single column
# it goes column by column, matching the order of expand.grid()

map_df$rr <- as.vector(rr_t1)

# --- Checkşng ---
head(map_df)    # should show lon, lat, rr columns
dim(map_df)     # should be 1280 rows (40 x 32) and 3 columns

# --- Plotting spatial map ---

p_map <- ggplot(map_df, aes(x = lon, y = lat, fill = rr)) +
  geom_tile() +
  # colour scale from blue (dry) to red (wet), matching the sample figure
  # Replace the scale_fill_gradientn in your spatial map with:
  scale_fill_gradientn(
    colours  = c("#543005","#8c510a","#bf812d", "#dfc27d", "#f6e8c3", "#f5f5f5", "#c7eae5",
                 "#80cdc1", "#35978f", "#01665e", "#003c30"),
    name     = "[mm]",
    na.value = "grey"
  ) +
  labs(
    title = "Monthly Rainfall – January 2020",
    x     = "lon",
    y     = "lat"
  ) +
  theme_bw()
  
p_map


nc_close(nc)

# --- Saving the map as PDF ---
pdf("spatial_map.pdf", width = 8, height = 7)
print(p_map)
dev.off()