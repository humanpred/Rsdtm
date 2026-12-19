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
* `scale_x_VISITDY()` breaks (`VISITDY_breaks()`) are now returned in data
  space as whole study days rather than transformed space, fixing duplicate
  ticks at day -1, dropped day 1 breaks, shifted weekly ticks, and fractional
  day breaks on short ranges.
* `VISITDY_transform()` and `VISITDY_inverse()` now preserve fractional values
  and return `numeric` instead of `logical` for empty or all-`NA` input.
* `scale_x_VISITDY()` (`VISITDY_minor_breaks()`) no longer errors on all-`NA`
  data or non-finite limits.
* `sdtm_first_dose()` and `sdtm_time_actual()` no longer lose high-precision
  sub-second values that round across a minute boundary to `NA` with a false
  non-existent time warning.
* `sdtm_first_dose()` and `sdtm_time_actual()` now warn on ambiguous local
  date-times during fall-back DST transitions.
* `sdtm_first_dose()` now treats invalid leading partial dates (such as month
  13 or February 30) as unknown (`NA`) rather than comparing them as numbers.
* `sdtm_dtc_to_datetime()`, `sdtm_first_dose()`, and `sdtm_time_actual()` now
  accept all-`NA` logical `--DTC` inputs, and `sdtm_dtc_to_datetime()` now
  also accepts factor inputs.
* `make_dy()` now always returns an integer vector, including for empty inputs
  or an all-`NA` reference date.
* `generate_dtc()` now restricts zero-padding and its early-hour check to rows
  where `datetime` is `NA` and the time string needs padding.
* `generate_dtc()` now accepts factor and all-`NA` logical inputs.
* `pattern_ISO8601_time(timezone = FALSE)` now retains hour-only times at
  `truncated >= 2`.
* `pattern_ISO8601_any_date()` and `pattern_ISO8601_any_datetime()` no longer
  match year-only dates below their precision level.
* `pattern_ISO8601_any_date()` now validates that `truncated` is a non-`NA`
  numeric scalar between 0 and 3.
* `pattern_ISO8601_time()` and `pattern_ISO8601_timezone()` no longer match a
  literal backslash as a decimal mark or UTC offset sign.
* `pattern_ISO8601_time()` now documents that hour-only times
  (`truncated >= 2`) always require a leading `"T"` regardless of `require_T`.
* `standardize_sdtm_id()` now preserves bridge columns across chained `id`
  tables until all merges finish.
* `standardize_sdtm_id()` now checks that non-`NA` `USUBJID` values start with
  `STUDYID` followed by `sep_usubjid` when deriving `SUBJID`, raising a classed
  error (`rsdtm_error_invalid_usubjid`) otherwise.
* `standardize_sdtm_id()` now coerces factor ID columns to character instead of
  erroring in `nchar()`.
* `standardize_sdtm_id()` now handles 0-row inputs and always returns character
  ID columns.
* `import_sdtm(auto_supp = TRUE)` no longer errors when no files are imported.
* `import_sdtm_dir()` now errors on duplicate domains within the same extension
  even when earlier extensions in `extension_choice` match no files.
* `import_sdtm()` documentation now matches its named-list return value for
  single-file imports (with `import_sdtm_file()` returning a data frame by
  default).
* `append_no_duplicate_names()` now keeps non-duplicated values when
  overlapping names are dropped and returns `values` when `x` is `NULL`.
* `detect_domain()` now rejects non-data-frame inputs even when they contain a
  `RELID` element.
* `detect_domain()` (`make_sdtm_domain_from_filename()`) now validates that
  `filename` is a single non-`NA`, non-empty character string, raising
  `rsdtm_error_no_domain` otherwise.
* `simplify_sdtm_names()` now raises a classed error
  (`rsdtm_error_simplify_sdtm_names`) when `DOMAIN` contains `NA` or more than
  one domain value.
* `c_to_n()` on data frames now excludes `--DTC` date/time columns from numeric
  conversion.
* `c_to_n()` on data frames now suppresses all status messages when
  `verbose = FALSE`.
* `make_param_label()` now builds optional specimen and unit text without
  `ifelse()`, ensuring character output on empty or `NA` inputs.
