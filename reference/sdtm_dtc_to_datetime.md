# Convert the character representation of the date in an original SDTM dataset to a POSIXct object.

Convert the character representation of the date in an original SDTM
dataset to a POSIXct object.

## Usage

``` r
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'list'
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'Date'
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'POSIXt'
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'factor'
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'logical'
sdtm_dtc_to_datetime(x, ...)

# S3 method for class 'character'
sdtm_dtc_to_datetime(x, truncated = 5, ...)

# S3 method for class 'data.frame'
sdtm_dtc_to_datetime(x, date_col_pattern = "DTC$", ...)
```

## Arguments

- x:

  The data to convert

- ...:

  Additional arguments passed to \`lubridate::ymd_hms()\` or
  \`lubridate::ymd()\`

- truncated:

  Passed to \`lubridate::ymd_hms()\` or \`lubridate::ymd()\`; the
  \`truncated\` argument is always considered relative to \`ymd_hms\`
  formatting, so it is used as \`truncated - 3\` for dates.

- date_col_pattern:

  A regex to search column names for dates to convert.

## Value

The data with the date converted. A vector (or column) whose values are
all complete dates (`YYYY-MM-DD`), blank, or missing is returned as a
Date vector, so an all-blank column gives a Date vector of `NA`. Any
other vector is returned as POSIXct (in UTC unless `tz` is given in
`...`), and the parts of a value that are missing are filled in with
their lowest value: a partial date such as `"2020-04"` becomes midnight
on the first day of the month, an hour-only time such as
`"2020-04-02T03"` becomes 03:00:00, and the unknown time written by
[`generate_dtc()`](https://humanpred.github.io/Rsdtm/reference/generate_dtc.md)
(`"2020-04-02TUN:UN:UN"`) becomes midnight. Values that cannot be read
become `NA` with a warning from lubridate.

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
[`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md),
[`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)
