install.packages("ncdf4")
install.packages("fields")
install.packages("maps")
install.packages("RColorBrewer")

nc_fm    <- nc_open("data/rr_turkey_fldmean.nc")
time_int <- ncvar_get(nc_fm, "time")
rr_fm    <- ncvar_get(nc_fm, "rr")
nc_close(nc_fm)

date  <- as.Date(time_int, origin = "1920-01-01", tz = "UTC")
years <- as.integer(format(date, "%Y"))
rr_fm <- as.numeric(rr_fm)

## ── Find driest and wettest year ─────────────────────────────────────────
year_dry <- years[which.min(rr_fm)]
year_wet <- years[which.max(rr_fm)]

cat(sprintf("Driest year : %d  (%.1f mm)\n", year_dry, min(rr_fm, na.rm=TRUE)))
cat(sprintf("Wettest year: %d  (%.1f mm)\n", year_wet, max(rr_fm, na.rm=TRUE)))

## ── Read annual spatial maps ──────────────────────────────────────────────
nc_data   <- nc_open("data/rr_turkey_yearsum.nc")
lon       <- ncvar_get(nc_data, "longitude")
lat       <- ncvar_get(nc_data, "latitude")
rr        <- ncvar_get(nc_data, "rr")
time_int2 <- ncvar_get(nc_data, "time")
nc_close(nc_data)

date2  <- as.Date(time_int2, origin = "1920-01-01", tz = "UTC")
years2 <- as.integer(format(date2, "%Y"))

## extract 2D maps
map_dry <- rr[,, which(years2 == year_dry)]
map_wet <- rr[,, which(years2 == year_wet)]

## ── Save PDF ──────────────────────────────────────────────────────────────
pdf("assign_02_turkey.pdf", width = 12, height = 10, family = "Helvetica")

layout(matrix(c(1,1, 2,3), nrow = 2, byrow = TRUE))

par(oma  = c(0.25, 0.25, 1.5, 0.5),
    mar  = c(4, 4, 2, 1.5),
    las  = 1, lwd = 2,
    cex.lab = 1.2, cex.axis = 1.0,
    mgp = c(1.95, 0.65, 0))

## --- Panel 1: time series ---
plot(years, rr_fm,
     type = "l",
     col  = "steelblue",
     lwd  = 2,
     xlab = "Year",
     ylab = "Annual rainfall [mm]",
     main = "Turkey — Annual spatial mean rainfall (1920–2024)")

points(year_dry, min(rr_fm, na.rm=TRUE), pch=19, col="red",  cex=1.8)
points(year_wet, max(rr_fm, na.rm=TRUE), pch=19, col="blue", cex=1.8)

text(year_dry, min(rr_fm, na.rm=TRUE),
     labels=paste("Driest\n", year_dry), pos=4, col="red",  cex=0.9)
text(year_wet, max(rr_fm, na.rm=TRUE),
     labels=paste("Wettest\n", year_wet), pos=4, col="blue", cex=0.9)

abline(h=mean(rr_fm, na.rm=TRUE), lty=2, col="gray40", lwd=1.5)

## --- Panel 1: time series ---
plot(years, rr_fm,
     type = "l",
     col  = "steelblue",
     lwd  = 2,
     xlab = "Year",
     ylab = "Annual rainfall [mm]",
     main = "Turkey — Annual spatial mean rainfall (1920–2024)")

points(year_dry, min(rr_fm, na.rm=TRUE), pch=19, col="red",  cex=1.8)
points(year_wet, max(rr_fm, na.rm=TRUE), pch=19, col="blue", cex=1.8)

text(year_dry, min(rr_fm, na.rm=TRUE),
     labels=paste("Driest\n", year_dry), pos=4, col="red",  cex=0.9)
text(year_wet, max(rr_fm, na.rm=TRUE),
     labels=paste("Wettest\n", year_wet), pos=4, col="blue", cex=0.9)

abline(h=mean(rr_fm, na.rm=TRUE), lty=2, col="gray40", lwd=1.5)

legend("topright",
       legend = c("Annual mean", "Long-term mean", "Driest", "Wettest"),
       col    = c("steelblue", "gray40", "red", "blue"),
       lty    = c(1, 2, NA, NA),
       pch    = c(NA, NA, 19, 19),
       cex=0.9, bty="n")

## shared colour scale
vmin        <- min(map_dry, map_wet, na.rm=TRUE)
vmax        <- max(map_dry, map_wet, na.rm=TRUE)
col_palette <- brewer.pal(n=10, name="YlGnBu")

## --- Panel 2: driest year ---
image.plot(lon, lat, map_dry,
           main = paste("Driest year:", year_dry),
           col  = col_palette,
           zlim = c(vmin, vmax),
           xlab = "lon", ylab = "lat",
           legend.args = list(text="[mm]", side=1,
                              font=1, line=0.25, cex=1))
map(add=TRUE, lwd=2, col=1)

## --- Panel 3: wettest year ---
image.plot(lon, lat, map_wet,
           main = paste("Wettest year:", year_wet),
           col  = col_palette,
           zlim = c(vmin, vmax),
           xlab = "lon", ylab = "lat",
           legend.args = list(text="[mm]", side=1,
                              font=1, line=0.25, cex=1))
map(add=TRUE, lwd=2, col=1)

dev.off()
cat("Saved: assign_02_turkey.pdf\n")