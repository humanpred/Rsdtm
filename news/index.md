# Changelog

## Rsdtm 0.0.9017

- Added `auto_supp` and `auto_dtc` arguments to
  [`import_sdtm()`](https://humanpred.github.io/Rsdtm/reference/import_sdtm.md)
- Removed
  [`merge_supp()`](https://humanpred.github.io/Rsdtm/reference/merge_supp.md)
  and related functions in favor of
  [`metatools::combine_supp()`](https://pharmaverse.github.io/metatools/reference/combine_supp.html)
- Rsdtm now declares that it requires R 4.1 or later, which it already
  did
  ([`scale_x_VISITDY()`](https://humanpred.github.io/Rsdtm/reference/scale_x_VISITDY.md)
  uses [`...names()`](https://rdrr.io/r/base/dots.html), and dplyr,
  ggplot2, metatools, and scales require R 4.1). scales moved from
  Suggests to Imports because
  [`scale_x_VISITDY()`](https://humanpred.github.io/Rsdtm/reference/scale_x_VISITDY.md)
  needs it, stats and tools are now declared in Imports, and the unused
  methods, readr, rlang, and tidyr were removed from Imports.
- The three errors
  [`detect_domain()`](https://humanpred.github.io/Rsdtm/reference/detect_domain.md)
  raises itself now have classes, so callers can catch them without
  matching message text: each has the class `rsdtm_error_detect_domain`
  plus `rsdtm_error_multiple_domain_values` (more than one domain
  value), `rsdtm_error_conflicting_domain_columns` (more than one column
  could give the domain), or `rsdtm_error_no_domain` (neither the data
  nor a filename identify the domain). The messages are unchanged. Input
  that is not a data frame still raises base R’s own error.
- [`detect_domain()`](https://humanpred.github.io/Rsdtm/reference/detect_domain.md)’s
  `filename` argument is now optional (default `NULL`); it is needed
  only when the data do not identify the domain.
- The data frame method of
  [`c_to_n()`](https://humanpred.github.io/Rsdtm/reference/c_to_n.md)
  now passes its extra arguments (such as `pattern_numeric`) on to the
  column method; they were ignored.
- The data frame and list methods of
  [`sdtm_dtc_to_datetime()`](https://humanpred.github.io/Rsdtm/reference/sdtm_dtc_to_datetime.md)
  now pass their extra arguments (such as `truncated` and `tz`) on; they
  were ignored. `import_sdtm(auto_dtc = TRUE)` sends its `...` only to
  [`rio::import()`](http://gesistsa.github.io/rio/reference/import.md),
  as documented.
- [`dateany_to_date()`](https://humanpred.github.io/Rsdtm/reference/dateany_to_date.md),
  and so
  [`make_dy()`](https://humanpred.github.io/Rsdtm/reference/make_dy.md),
  now take the date of a POSIXct value in its own time zone instead of
  in UTC (behavior change: a late evening time west of UTC, or an early
  morning time east of it, gave the wrong day).
- [`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md)
  and
  [`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)
  now read –DTC values as date-times before comparing or subtracting
  them (behavior change: the results were wrong). Previously the first
  dose was the smallest value as text (so a blank value won and the
  result was `NA`), and
  [`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)
  dropped the time of day. Only values with a complete date and a time
  to at least the minute are used; blank values are ignored, and
  date-only or partial values give `NA` instead of a made-up time
  (including Date columns).
  [`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)
  reads values without a UTC offset in `tz`, now UTC by default instead
  of the session’s time zone, and gives a clear error when `ref_col` is
  missing.
  [`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md)
  gains the same `tz` argument, so the two give consistent results when
  used together.
- [`pattern_ISO8601_timezone()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_timezone.md)
  (and the patterns and checks built on it) now accept the UTC offsets
  +10 and -10, which were wrongly rejected.
