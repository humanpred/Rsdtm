# Generate a regular expression matching an ISO8601 calendar year

Generate a regular expression matching an ISO8601 calendar year

## Usage

``` r
pattern_ISO8601_calendar_year(allow_before_year_1583 = FALSE)
```

## Arguments

- allow_before_year_1583:

  Should years between 0 and 1582 be allowed (they are only allowed in
  ISO 8601 with mutual agreement)

## Details

Sign on the year (+ or -) is not supported (therefore years before 0000
are not supported). Years after 9999 are not supported.

## References

https://en.wikipedia.org/wiki/ISO_8601

## See also

Other ISO8601 patterns:
[`pattern_ISO8601_any_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_any_date.md),
[`pattern_ISO8601_any_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_any_datetime.md),
[`pattern_ISO8601_calendar_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_calendar_date.md),
[`pattern_ISO8601_calendar_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_calendar_datetime.md),
[`pattern_ISO8601_ordinal_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_date.md),
[`pattern_ISO8601_ordinal_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_datetime.md),
[`pattern_ISO8601_time()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_time.md),
[`pattern_ISO8601_timezone()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_timezone.md),
[`pattern_ISO8601_week_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_date.md),
[`pattern_ISO8601_week_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_datetime.md)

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
[`pattern_ISO8601_ordinal_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_date.md),
[`pattern_ISO8601_ordinal_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_ordinal_datetime.md),
[`pattern_ISO8601_time()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_time.md),
[`pattern_ISO8601_timezone()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_timezone.md),
[`pattern_ISO8601_week_date()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_date.md),
[`pattern_ISO8601_week_datetime()`](https://humanpred.github.io/Rsdtm/reference/pattern_ISO8601_week_datetime.md),
[`sdtm_dtc_to_datetime()`](https://humanpred.github.io/Rsdtm/reference/sdtm_dtc_to_datetime.md),
[`sdtm_first_dose()`](https://humanpred.github.io/Rsdtm/reference/sdtm_first_dose.md),
[`sdtm_time_actual()`](https://humanpred.github.io/Rsdtm/reference/sdtm_time_actual.md)
