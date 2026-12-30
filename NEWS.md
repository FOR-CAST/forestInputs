# forestInputs (development version)

* `prepInputsDisturbanceYear()` reads NBAC's 20261027 release by default (`inputsUrl("nbac")`, `NBAC_1972to2026_20261027.zip`, 1972-2026): NRCan moved the 20260513 release the package named to <https://cwfis.cfs.nrcan.gc.ca/downloads/nbac/archive/>, so its old address answers 404. To reproduce results from that release, pass `nbacURL = "https://cwfis.cfs.nrcan.gc.ca/downloads/nbac/archive/NBAC_1972to2025_20260513_shp.zip"`. Of NBAC's columns, `YEAR` and `PRESCRIBED` are read, and the new release keeps both.
* SCANFI v3 land cover, the Canada land cover (2005, 2010, 2015) and the kNN species and biomass layers moved here from
  LandR, with their sources in `inputsTable()` (`scanfi_lcc_v3`, `canada_lcc`, `knn_species`, `knn_biomass`).
  New `prepInputsSCANFIv3LCC()`, `scanfiV3ToCanadaLCC`, `scanfiV3Years`, `prepInputsLCC()` and `urlFileNames()`
  (lists a web folder). `withBrowserUserAgent()` is exported; it only evaluates its argument (below).
  A failed SCANFI v3 download says where to get the year's file by hand.
  New exported `inputsUrl()` (was the internal `.input()`): the URL, or another field, of one row of `inputsTable()`.
  Needs reproducible >= 3.3.0.9001, whose COG read passes a user agent set in `options(reproducible.useragent)`
  on to GDAL, so a SCANFI v3 year is read only over the study area, not downloaded whole, even from a host
  that checks the user agent (reproducible#714).
* NRCan's files (CanLaD, Pre-CanLaD, SCANFI v3, the Canada land cover and the kNN layers) download from
  `ftp.maps.canada.ca`, which answers any client (#12). It stopped answering on 2026-12-06 and was answering
  again by 2026-12-14, and while it is down these reads fail. The same files are on
  `download-telecharger.services.geo.ca`, now each row's `mirror`, for downloading by hand with a web browser:
  that host refuses a `.tif` or `.zip` request unless it carries a browser's user agent. forestInputs no
  longer sends a browser's user agent, which misstated the client to the server: `withBrowserUserAgent()` only
  evaluates its argument, and every download uses `options(reproducible.useragent)`.
  Cached calls whose key includes these URLs run again once.
* `prepInputsFireYear()` reads a fire year stored as text as the year. It gave factor codes 1, 2, ...,
  so the map was entirely `NA` (#4).
* `prepInputsDisturbanceYear(polygon = )` no longer partially matches `polygonAgreement`, because
  `polygonsBefore` shares the prefix; give the full name.
* Cached calls of `prepInputsFireYear()`, including the one inside `prepInputsStandAgeMap()`, run again
  once after upgrading from LandR, because `Cache()` keys include the function's code.
* `inputsTable()`: the SCANFI stand age rows have `access = restricted` (their `url` is a shared Google
  Drive folder); the public copies are in `mirror`.
* `prepInputsDisturbanceYear()` takes regional settings, each defaulting to the current rule, so results do not
  change unless they are set (from Julie Turner's test in the southern interior BC mountains):
  `polygonsBefore` (before it an NFDB polygon counts without Pre-CanLaD; `1950` counts Pre-CanLaD alone),
  `prescribed` (keep prescribed burns), `harvest` (which Landsat records give harvest, or a layer of harvest
  years such as BC cutblocks that replaces them), `unknownYear` (Pre-CanLaD's year 999) and `withType` (a
  second layer, the type of the last disturbance: 1 fire, 2 harvest). A 30 m `rasterToMatch` gives 30 m output.
* `replaceAgeInFires()` uses a `startTime` after 2023. It treated any year after 2023 as missing and dated
  each fire from the latest fire year in `firePerimeters` instead, so `prepInputsStandAgeMap()` with a
  `dataYear` after 2023 made burned stands too young by the years between that fire and `dataYear`, unless
  the area burned in `dataYear` itself. A `startTime` earlier than 1950 (e.g., a simulation time of 0) still
  falls back to the latest fire year.

# forestInputs 0.0.1

* First version. Moved from LandR 1.2.0.9069, unchanged unless noted: `prepInputsDisturbanceYear()`,
  `disturbancesByYear()`, `lastDisturbanceYear()`, `prepInputsFireYear()`, `prepInputsStandAgeMap()`,
  `replaceAgeInFires()` and `scanfiUrlRemap()`, with their tests.
* `prepInputsFireYear()` rasterizes with terra only; it no longer needs sf, raster or fasterize. A
  `RasterLayer` `rasterToMatch` is converted to a `SpatRaster`, and the result is a `SpatRaster`
  (the old `RasterLayer` branch referred to an undefined object and could not run). A non-numeric
  `fireField` is now coerced as its warning says (it also referred to an undefined object).
* The SCANFI mirror is switched by `options(forestInputs.scanfiMirror = )`; `LandR.scanfiMirror`
  is still read when that is unset.
* `inputsTable()`: the URLs of the national inputs, one row per input, in hsaCEtool's columns plus
  `year` and `mirror`. The function defaults read their URLs from it; the URLs are unchanged.
