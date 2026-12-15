test_that("standAgeFromEvents() dates disturbed cells from the disturbance", {
  out <- standAgeFromEvents(2020, lastYear = c(2000, 1990), lastType = c("fire", "harvest"),
                            origin = c(1900, 1985), photoYear = c(1995, 2010))
  expect_equal(out$age, c(20L, 30L))
  expect_equal(out$source, c("disturbance", "disturbance"))
})

test_that("standAgeFromEvents() keeps an older stand photographed after a harvest", {
  ## photographed after the harvest, origin 100 years before it: the stand survived the harvest
  out <- standAgeFromEvents(2020, lastYear = 2000, lastType = "harvest", origin = 1900, photoYear = 2010)
  expect_equal(out$age, 120L)
  expect_equal(out$source, "inventoryAfterDisturbance")
})

test_that("standAgeFromEvents() keeps the older stand only for keepOlderTypes", {
  out <- standAgeFromEvents(2020, lastYear = c(2000, 2000), lastType = c("fire", "harvest"),
                            origin = c(1900, 1900), photoYear = c(2010, 2010))
  expect_equal(out$age, c(20L, 120L))
  none <- standAgeFromEvents(2020, lastYear = 2000, lastType = "harvest", origin = 1900, photoYear = 2010,
                             keepOlderTypes = character(0))
  expect_equal(none$age, 20L)
})

test_that("standAgeFromEvents() needs a photo after the disturbance and more than olderBy years", {
  out <- standAgeFromEvents(
    2020,
    lastYear = c(2000, 2000, 2000, 2000),
    lastType = rep("harvest", 4),
    origin = c(1900, 1995, 1994, 1900),
    photoYear = c(2000, 2010, 2010, NA)
  )
  ## photo in the harvest year; origin 5 years before (not more); 6 years before; no photo year
  expect_equal(out$age, c(20L, 20L, 26L, 20L))
})

test_that("standAgeFromEvents() reads the type codes of prepInputsDisturbanceYear()", {
  out <- standAgeFromEvents(2020, lastYear = c(2000, 2000), lastType = c(1L, 2L),
                            origin = c(1900, 1900), photoYear = c(2010, 2010))
  expect_equal(out$age, c(20L, 120L))
  out2 <- standAgeFromEvents(2020, lastYear = c(2000, 2000), lastType = c(1L, 2L),
                             origin = c(1900, 1900), photoYear = c(2010, 2010), keepOlderTypes = 1L)
  expect_equal(out2$age, c(120L, 20L))
})

test_that("standAgeFromEvents() ages undisturbed cells from the inventory, else the fallback", {
  out <- standAgeFromEvents(2020, lastYear = c(NA, NA, NA, NA), lastType = rep(NA, 4),
                            origin = c(1950, NA, 2022, NA), fallbackOrigin = c(1800, 1980, 1970, NA))
  ## inventory; fallback; inventory origin after the year (fallback used); nothing
  expect_equal(out$age, c(70L, 40L, 50L, NA))
  expect_equal(out$source, c("inventory", "fallback", "fallback", NA))
})

test_that("standAgeFromEvents() gives NA where every origin is after the year", {
  out <- standAgeFromEvents(2020, lastYear = NA, lastType = NA, origin = 2022, fallbackOrigin = 2021)
  expect_true(is.na(out$age))
  expect_true(is.na(out$source))
})

test_that("standAgeFromEvents() checks its inputs", {
  expect_error(standAgeFromEvents(2020, lastYear = 2021, lastType = "fire"), "at or before")
  expect_error(standAgeFromEvents(2020, lastYear = c(2000, NA), origin = 1900, keepOlderTypes = character(0)),
               "one value per cell")
  expect_error(standAgeFromEvents(2020, lastYear = 2000), "needs lastType")
  expect_equal(standAgeFromEvents(2020, lastYear = 2000, keepOlderTypes = character(0))$age, 20L)
})

test_that("standAgeFromEvents() dates a stand regrown after a harvest from the inventory", {
  ## harvest 2000, photo 2010: origin 2003 (regrown); origin after the photo; same after a fire
  out <- standAgeFromEvents(2020, lastYear = c(2000, 2000, 2000), lastType = c("harvest", "harvest", "fire"),
                            origin = c(2003, 2012, 2003), photoYear = c(2010, 2010, 2010))
  expect_equal(out$age, c(17L, 20L, 20L))
  expect_equal(out$source, c("inventoryRegrowth", "disturbance", "disturbance"))
  ## origin after the year asked for is not used
  late <- standAgeFromEvents(2004, lastYear = 2000, lastType = "harvest", origin = 2006, photoYear = 2010)
  expect_equal(late$age, 4L)
})

test_that("standAgeFromEvents() rejects unknown disturbance types", {
  expect_error(standAgeFromEvents(2020, 2000, lastType = 3L, origin = 1900, photoYear = 2010,
                                  keepOlderTypes = 3L), "unknown")
  expect_error(standAgeFromEvents(2020, 2000, lastType = 3L, origin = 1900, photoYear = 2010), "unknown lastType")
  expect_error(standAgeFromEvents(2020, 2000, lastType = "insect"), "unknown lastType")
  expect_error(standAgeFromEvents(2020, 2000, lastType = "harvest", keepOlderTypes = NA), "must not be NA")
  expect_equal(standAgeFromEvents(2020, c(2000, NA), lastType = c(2L, NA))$age, c(20L, NA))
})

test_that("standAgeFromEvents() rounds years", {
  out <- standAgeFromEvents(2020, lastYear = NA, origin = 1899.9, keepOlderTypes = character(0))
  expect_equal(out$age, 120L)
})

test_that("standAgeFromEvents() needs lastType only where a cell was disturbed", {
  out <- standAgeFromEvents(2020, lastYear = c(NA, NA), origin = c(1950, NA), fallbackOrigin = c(NA, 1980))
  expect_equal(out$age, c(70L, 40L))
})
