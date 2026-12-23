# GEOG 576 Final Project
# Mason Parker
# Little River - November 2024
# Run from the StormPulse project directory.

stopifnot(file.exists("data/metadata.csv"))
stopifnot(file.exists("data/event.csv"))
stopifnot(file.exists("data/reaches.gpkg"))

source("R/route.R")
print(metrics)

message("Generating storm animation...")
source("R/animate.R")

message("Rendering Quarto report...")
quarto::quarto_render("index.qmd")

stopifnot(file.exists("index.html"))
stopifnot(file.exists("outputs/storm_animation.gif"))

message("PROJECT COMPLETE")
browseURL(normalizePath("index.html"))
