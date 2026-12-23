# Storm Pulse Through the Little River Stream Network

**Mason Parker | GEOG 576 | San Diego State University**

## Project overview

This project visualizes storm-pulse propagation through a
synthetic stream network in the Little River watershed,
Northern California, using the November 20-22, 2024 storm.

## Key findings

- Drainage area used in runoff analysis: 40.7 square miles.
- Storm duration: 63 hourly observations.
- Total precipitation: 134.366 mm.
- Runoff coefficient: 0.569668.
- Effective precipitation: 76.544 mm.
- Peak hourly discharge: 75.181 cubic meters per second.
- Synthetic network: 18,700 reaches and 9,378 headwaters.
- Strahler stream orders: 1-7.
- Longest upstream network path: 31.851 km.
- Assumed maximum modeled travel time: 10.996 hours.

## Storm animation

![Storm pulse animation](outputs/storm_animation.gif)

## Project files

- index.qmd: Quarto report source.
- index.html: Rendered scientific report.
- Run.R: Main reproducible workflow.
- R/route.R: Network routing calculations.
- R/network.R: Network connectivity verification.
- R/animate.R: Three-panel animation generation.
- data/: Input data and model configuration.
- outputs/: Calculated metrics and animation.
- figures/: Static visualization.

## Reproducing the results

Open StormPulse.Rproj in RStudio.
Install the sf, gifski, knitr, rmarkdown and quarto R packages.
Install a compatible Quarto CLI version.
Run source('Run.R') from the project directory.
The workflow uses the verified November event and metadata
to regenerate the routing, animation and HTML report.

## Data sources

- USGS streamgage 11481200.
- Iowa Environmental Mesonet ACV precipitation archive.
- USGS Northern California B22 LiDAR.

## Scientific limitations

Rainfall is represented by a single observation station.
Effective precipitation uses one basin-wide runoff coefficient.
Routing is length-based and uses an assumed effective delay.
The model does not estimate measured reach-scale velocity,
reach discharge, flood depth or inundation.

The runoff calculation uses an extended baseflow-separation
window that may include additional rainfall.

See index.html for the complete methodology and results.

## Viewing and reproducing this release

Open index.html in a browser for the self-contained report. The animation and static three-panel figure are embedded. The peak hourly mean flow at 21:00 UTC on November 21 preceded the wettest hour by nine hours. The 10.996 h delay uses the rainfall centroid instead of the rainfall maximum.

The RStudio workflow starts with event.csv, metadata.csv and the reaches and gage layers of reaches.gpkg. The original environment used R 4.5.2 and Quarto 1.9.38. Run the full workflow only in a working copy because it replaces outputs. Rendering index.qmd alone uses the existing animation but refreshes the routing and metrics. Run.R regenerates the large intermediate states.rds locally. Historical storm selection, ArcGIS processing and baseflow separation are documented upstream steps, outside Run.R. Do not mix the December 2002 preparation scripts with this release.

## Data access and attribution

- [Iowa Environmental Mesonet ASOS](https://mesonet.agron.iastate.edu/request/download.phtml) — choose California station ACV, UTC and one-hour precipitation (p01i, inches). ACV.csv.gz, inventory.csv and qualifying.csv preserve the source series and event screening. Use 25.4 mm per inch. See [IEM public-domain statement](https://mesonet.agron.iastate.edu/disclaimer.php).
- [USGS Water Data](https://waterdata.usgs.gov/monitoring-location/11481200/) — select instantaneous discharge 00060 for November 19–24, 2024 UTC. USGS_2024.csv contains the quarter-hour records. Convert cubic feet per second to cubic meters per second with 0.028316846592. November2024_Statistics.csv and outputs/November2024_baseflow.csv document the longer runoff window. See [USGS copyright and credits](https://www.usgs.gov/information-policies-and-instructions/copyrights-and-credits).
- [The National Map](https://apps.nationalmap.gov/downloader/) — locate Little River near Trinidad, California, and select 1 m elevation data for USGS Northern California B22. The raw terrain tiles are omitted. Fill, flow direction and accumulation with a threshold of 2,842.3 cells produced the synthetic network. Only branches upstream of the snapped gage were retained. See [USGS 3DEP access terms](https://www.usgs.gov/3d-elevation-program/3dep-product-news).

Source terms apply to the respective datasets. No additional reuse license is granted here for original code or writing. This archive includes the prepared event and derived network so the full DEM is unnecessary for the R workflow.
