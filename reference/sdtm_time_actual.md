# Generate actual times from dates and times

Generate actual times from dates and times

## Usage

``` r
sdtm_time_actual(x, ...)

# S3 method for class 'list'
sdtm_time_actual(x, ...)

# S3 method for class 'data.frame'
sdtm_time_actual(
  x,
  ref_col = "DTC_first_dose",
  dtc_col_pattern = "DTC$",
  units = "hours",
  tz = NULL,
  ...
)
```

## Arguments

- x:

  An SDTM data set

- ...:

  Passed to methods.

- ref_col:

  The character name of the column to use as a reference time point.

- dtc_col_pattern:

  The regex to use to select columns to use for actual time generation.
  The regex will also be used to modify the name.

- units:

  The units to report the actual time in (passed to
  [`as.numeric()`](https://rdrr.io/r/base/numeric.html) for a
  `difftime`, for example `"hours"`, `"mins"`, or `"days"`).

- tz:

  The time zone used to read date-times without a UTC offset (UTC if
  `is.null(tz)`). Use the same `tz` as in
  [`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md)
  when its result is the reference column. A column that is already a
  date-time keeps its own instants.

## Value

`x` with new columns matching `dtc_col_pattern` named
`gsub(pattern=dtc_col_pattern, replacement=paste0("actual_", units), names(x))`
The new columns will have the actual time in numerical values matching
the `units`.

## Details

Character values are read as date-times before the difference is taken.
Only values with a complete date and a time to at least the minute are
used; blank, missing, date-only, and partial values (and Date columns)
give `NA` rather than a made-up time. A value without a UTC offset is
read as a local time in `tz`; a local time that does not exist there
(the hour skipped when clocks move forward) is `NA` with a warning, and
an ambiguous local time (the hour repeated when clocks move back) emits
a warning.

## See also

Other Date management and conversion:
[`dateany_to_date()`](https://humanpred.github.io/Rsdtm/reference/dateany_to_date.md),
[`generate_dtc()`](https://humanpred.github.io/Rsdtm/reference/generate_dtc.md),
[`is_ISO8601_calendar_date()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_calendar_date.md),
[`is_ISO8601_calendar_datetime()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_calendar_datetime.md),
[`is_ISO8601_ordinal_datetime()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_ordinal_datetime.md),
[`is_ISO8601_time()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_time.md),
[`is_ISO8601_timezone()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_timezone.md),
[`is_ISO8601_week_datetime()`](https://humanpred.github.io/Rsdtm/reference/is_ISO8601_week_datetime.md),
[`make_dy()`](https://humanpred.github.io/Rsdtm/reference/make_dy.md),
[`pattern_ISO8601_any_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_any_date.md),
[`pattern_ISO8601_any_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_any_datetime.md),
[`pattern_ISO8601_calendar_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_calendar_date.md),
[`pattern_ISO8601_calendar_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_calendar_datetime.md),
[`pattern_ISO8601_calendar_year()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_calendar_year.md),
[`pattern_ISO8601_ordinal_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_date.md),
[`pattern_ISO8601_ordinal_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_datetime.md),
[`pattern_ISO8601_time()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_time.md),
[`pattern_ISO8601_timezone()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_timezone.md),
[`pattern_ISO8601_week_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_date.md),
[`pattern_ISO8601_week_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_datetime.md),
[`sdtm_dtc_to_datetime()`](https://humanpred.github.io/Rsdtm/reference/sdtm_dtc_to_datetime.md),
[`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md)
