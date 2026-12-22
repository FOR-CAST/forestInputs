test_that("withBrowserUserAgent() evaluates its argument and leaves the user agent alone", {
  ua <- function() withBrowserUserAgent(getOption("reproducible.useragent"))
  default <- reproducible::reproducibleOptions()[["reproducible.useragent"]]
  withr::local_options(reproducible.useragent = default)
  expect_identical(ua(), default)
  withr::local_options(reproducible.useragent = NULL)
  expect_null(ua())
  withr::local_options(reproducible.useragent = "mine")
  expect_identical(ua(), "mine")
  expect_identical(withBrowserUserAgent(1 + 1), 2)
})
