# Skip a test that names time zones the machine's zone database lacks
skip_if_no_time_zone <- function(tz) {
  missing_tz <- setdiff(tz, OlsonNames())
  testthat::skip_if_not(
    length(missing_tz) == 0,
    message = paste("Time zone(s) not available:", paste(missing_tz, collapse = ", "))
  )
}
