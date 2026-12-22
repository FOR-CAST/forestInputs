## NRCan serves CanLaD, Pre-CanLaD, SCANFI v3, the Canada land cover and the kNN layers from two hosts.
## ftp.maps.canada.ca answers any client, with byte ranges; the inputs table reads from it.
## download-telecharger.services.geo.ca answers 403 to a .tif or .zip request unless it carries a browser's user
## agent (directory listings and text files are answered either way); its URLs are the rows' `mirror`.

#' Evaluate an expression
#'
#' forestInputs used this to send a browser's user agent to NRCan's
#' `download-telecharger.services.geo.ca` host, which refuses a `.tif` or `.zip` request without one.
#' That misstated the client to the server. The inputs table ([inputsTable()]) now reads NRCan's
#' files from `ftp.maps.canada.ca`, which answers any client, so this only evaluates `expr`; it is kept
#' so that code calling it keeps working. Downloads use `options(reproducible.useragent)`, as
#' everywhere else.
#'
#' @param expr the code to run.
#'
#' @return the value of `expr`.
#'
#' @export
#' @examples
#' withBrowserUserAgent(1 + 1)
withBrowserUserAgent <- function(expr) {
  expr
}
