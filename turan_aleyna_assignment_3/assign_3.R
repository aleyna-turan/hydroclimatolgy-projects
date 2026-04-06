
library(ncdf4)
library(tidyverse)
library(Kendall)
library(gridExtra)

pre_nc  <- nc_open("/Users/aleynaturan/Desktop/a/hydroclimatology/assignment_3/data/pre_1980_2020.nc")
tavg_nc <- nc_open("/Users/aleynaturan/Desktop/a/hydroclimatology/assignment_3/data/tavg_1980_2020.nc")

lon      <- ncvar_get(pre_nc, "lon")
lat      <- ncvar_get(pre_nc, "lat")
time_raw <- ncvar_get(pre_nc, "time")
dates    <- as.Date("1900-01-01") + time_raw / 24

pre_data  <- ncvar_get(pre_nc,  "pre")
tavg_data <- ncvar_get(tavg_nc, "tavg")

nc_close(pre_nc)
nc_close(tavg_nc)

# replacinbg fill values with NA
pre_data[pre_data   == -9999] <- NA
tavg_data[tavg_data == -9999] <- NA

#  spatial avarage 
# average over all lon/lat grid cells, keep time dimension
pre_mean  <- apply(pre_data,  3, mean, na.rm = TRUE)
tavg_mean <- apply(tavg_data, 3, mean, na.rm = TRUE)

# dataframe
df <- data.frame(
  date  = dates,
  year  = as.integer(format(dates, "%Y")),
  month = as.integer(format(dates, "%m")),
  pre   = pre_mean,
  tavg  = tavg_mean
)

#  seasons 

df$season <- ifelse(df$month %in% c(10,11,12,1,2,3), "summer", "winter")

# Oct-Dec belong to next year's summer
df$season_year <- ifelse(df$season == "summer" & df$month %in% c(10,11,12),
                         df$year + 1, df$year)

# seasonal means per year 
seasonal <- df %>%
  filter(season_year >= 1980 & season_year <= 2020) %>%
  group_by(season_year, season) %>%
  summarise(
    pre_mean  = mean(pre,  na.rm = TRUE),
    tavg_mean = mean(tavg, na.rm = TRUE),
    .groups   = "drop"
  )

# plotting
plot_trend <- function(data, season_name, variable, ylabel) {
  
  d    <- data %>% filter(season == season_name)
  mk   <- MannKendall(d[[variable]])
  tau  <- round(mk$tau, 3)
  pval <- round(mk$sl,  3)
  
  # Build interpretation sentence
  var_name <- ifelse(variable == "pre_mean", "precipitation", "temperature")
  
  if (pval >= 0.05) {
    interpretation <- paste0("No significant trend in ", var_name, 
                             " during ", season_name, 
                             " (tau = ", tau, ", p = ", pval, ").")
  } else if (tau > 0) {
    interpretation <- paste0("Significant increasing trend in ", var_name,
                             " during ", season_name,
                             " (tau = ", tau, ", p = ", pval, ").")
  } else {
    interpretation <- paste0("Significant decreasing trend in ", var_name,
                             " during ", season_name,
                             " (tau = ", tau, ", p = ", pval, ").")
  }
  
  ggplot(d, aes(x = season_year, y = .data[[variable]])) +
    geom_point(color = "#4472C4", size = 2.5) +
    geom_smooth(method = "lm", color = "#00008B", se = FALSE, linewidth = 1.2) +
    labs(
      title    = paste0("LON=-70.5 -69.75, LAT= -34.5 -33.0 ; ", season_name),
      subtitle = paste0("tau = ", tau, "     2-sided pvalue = ", pval),
      x        = NULL,
      y        = ylabel,
      caption  = interpretation
    ) +
    scale_x_continuous(breaks = seq(1980, 2020, by = 10)) +
    theme_classic(base_size = 13) +
    theme(
      plot.title    = element_text(face = "bold", size = 13),
      plot.subtitle = element_text(size = 10, color = "gray40"),
      axis.title.y  = element_text(size = 11),
      plot.caption  = element_text(size = 10, color = "black",
                                   hjust = 0, face = "italic",
                                   margin = margin(t = 8)),
      plot.margin   = margin(20, 25, 20, 25)
    )
}

p1 <- plot_trend(seasonal, "summer", "pre_mean",  "PRE [mm day-1]")
p2 <- plot_trend(seasonal, "summer", "tavg_mean", "T [deg C]")
p3 <- plot_trend(seasonal, "winter", "pre_mean",  "PRE [mm day-1]")
p4 <- plot_trend(seasonal, "winter", "tavg_mean", "T [deg C]")

# saving everything into a pdf 
pdf("/Users/aleynaturan/Desktop/a/hydroclimatology/assignment_3/assignment3_plots.pdf",
    width = 14, height = 10)

grid.arrange(
  p1, p2,
  p3, p4,
  ncol = 2,
  top  = grid::textGrob(
    "Alto Maipo Basin - Meteorological Conditions (ERA5)",
    gp = grid::gpar(fontsize = 16, fontface = "bold")
  )
)

dev.off()
