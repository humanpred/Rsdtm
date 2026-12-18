# Rsdtm 0.0.9017

* Added `auto_supp` and `auto_dtc` arguments to `import_sdtm()`
* Removed `merge_supp()` and related functions in favor of `metatools::combine_supp()`
* Rsdtm now declares that it requires R 4.1 or later, which it already did
  (`scale_x_VISITDY()` uses `...names()`, and dplyr, ggplot2, metatools, and
  scales require R 4.1).  scales moved from Suggests to Imports because
  `scale_x_VISITDY()` needs it, stats and tools are now declared in
  Imports, and the unused methods, readr, rlang, and tidyr were removed from
  Imports.
* The three errors `detect_domain()` raises itself now have classes, so
  callers can catch them without matching message text: each has the class
  `rsdtm_error_detect_domain` plus `rsdtm_error_multiple_domain_values`
  (more than one domain value), `rsdtm_error_conflicting_domain_columns`
  (more than one column could give the domain), or `rsdtm_error_no_domain`
  (neither the data nor a filename identify the domain).  The messages are
  unchanged.  Input that is not a data frame still raises base R's own
  error.
* `detect_domain()`'s `filename` argument is now optional (default `NULL`);
  it is needed only when the data do not identify the domain.
* The data frame method of `c_to_n()` now passes its extra arguments (such as
  `pattern_numeric`) on to the column method; they were ignored.
* The data frame and list methods of `sdtm_dtc_to_datetime()` now pass their
  extra arguments (such as `truncated` and `tz`) on; they were ignored.
  `import_sdtm(auto_dtc = TRUE)` sends its `...` only to `rio::import()`, as
  documented.
* `dateany_to_date()`, and so `make_dy()`, now take the date of a POSIXct
  value in its own time zone instead of in UTC (behavior change: a late
  evening time west of UTC, or an early morning time east of it, gave the
  wrong day).
* `sdtm_first_dose()` and `sdtm_time_actual()` now read --DTC values as
  date-times before comparing or subtracting them (behavior change: the
  results were wrong).  Previously the first dose was the smallest value as
  text (so a blank value won and the result was `NA`), and
  `sdtm_time_actual()` dropped the time of day.  Only values with a complete
  date and a time to at least the minute are used; blank values are ignored,
  and date-only or partial values give `NA` instead of a made-up time
  (including Date columns).  `sdtm_time_actual()` reads values without a UTC
  offset in `tz`, now UTC by default instead of the session's time zone, and
  gives a clear error when `ref_col` is missing.  `sdtm_first_dose()` gains
  the same `tz` argument, so the two give consistent results when used
  together.
* `pattern_ISO8601_timezone()` (and the patterns and checks built on it) now
  accept the UTC offsets +10 and -10, which were wrongly rejected.
