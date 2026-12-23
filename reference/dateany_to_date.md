# Reformat any date format (ISO8601 character string, POSIXt, or Date) to be a Date object

All values must be converted (without additional NA values created). For
character strings, the year-month-day part is required to be in ISO 8601
format, but the (ignored) time format only requires separation by a
`"T"`.

## Usage

``` r
dateany_to_date(x)
```

## Arguments

- x:

  An ISO8601 formatted character string, POSIXt object, or Date object

## Value

A Date object. For a POSIXt object, the date is the one in the object's
own time zone.

## See also

Other Date management and conversion:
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
[`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md),
[`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)

## Examples

``` r
dateany_to_date("2022-01-02")
#> [1] "2022-01-02"
dateany_to_date("2022-01-02T03:04") # the time part is automatically dropped
#> [1] "2022-01-02"
dateany_to_date(as.Date("2022-01-02"))
#> [1] "2022-01-02"
dateany_to_date(as.POSIXct("2022-01-02T03:04")) # the time part is still gone
#> [1] "2022-01-02"
```
