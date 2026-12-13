# Extracted from test-iso8601_regexp.R:800

# setup ------------------------------------------------------------------------
library(testthat)
test_env <- simulate_test_env(package = "Rsdtm", path = "..")
attach(test_env, warn.conflicts = FALSE)

# test -------------------------------------------------------------------------
hours <- sprintf("%02d", 0:14)
minutes <- c("00", "15", "30", "45")
offsets <- expand.grid(sign = c("+", "-"), hour = hours, minute = minutes)
with_minutes <- paste0(offsets$sign, offsets$hour, ":", offsets$minute)
hour_only <- paste0(rep(c("+", "-"), each = length(hours)), hours)
zero_negative <- c("-00", "-00:00")
valid <- c(setdiff(c(with_minutes, hour_only), zero_negative), "Z")
expect_length(valid, 2 * 15 * 4 + 2 * 15 - 2 + 1)
expect_equal(is_ISO8601_timezone(valid), rep(TRUE, length(valid)))
