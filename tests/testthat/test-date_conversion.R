test_that("sdtm_dtc_to_datetime", {
  expect_message(
    ld_sdtm <- import_sdtm(path = test_path("example-sdtm"), auto_dtc = TRUE),
    regexp = "Detected domain SUPPDM from data."
  )
  expect_s3_class(ld_sdtm$DM$RFPENDTC, "POSIXt")
  expect_s3_class(ld_sdtm$DM$RFSTDTC, "Date")
})

test_that("generate_dtc works", {
  expect_equal(
    generate_dtc(datetime="2020-05-01T01:02:03"),
    "2020-05-01T01:02:03",
    info="Datetimes provided are not changed"
  )
  expect_equal(
    generate_dtc(datetime="2020-05-01T01:02:03", date="2020-04-01"),
    "2020-05-01T01:02:03",
    info="Datetimes provided take precedence over dates"
  )
  expect_equal(
    generate_dtc(
      datetime=c(NA, "2020-05-01T01:02:03"),
      date=c("2020-04-01", NA)
    ),
    c("2020-04-01TUN:UN:UN", "2020-05-01T01:02:03")
  )
  expect_equal(
    generate_dtc(
      datetime=c(NA, "2020-05-01T01:02:03", NA),
      date=c("2020-04-01", NA, NA)
    ),
    c("2020-04-01TUN:UN:UN", "2020-05-01T01:02:03", NA)
  )
  expect_equal(
    generate_dtc(as.POSIXct("2020-05-01 01:02:03")),
    "2020-05-01T01:02:03",
    info="non-character `datetime` input is coerced to character"
  )
  expect_equal(
    generate_dtc(date=as.POSIXct("2020-05-01 01:02:03")),
    "2020-05-01TUN:UN:UN",
    info="non-character `date` input is coerced to character (and the time part is ignored)."
  )
  expect_equal(
    generate_dtc(date="2020-05-15", time="6:01"),
    "2020-05-15T06:01",
    info="times are zero-padded, when needed."
  )
  expect_equal(
    generate_dtc(date="2020-05-15", time="4:01", assume_24_hr_time=TRUE),
    generate_dtc(date="2020-05-15", time="04:01"),
    info="24-hour clock triggering only occurs when zero-padding is required and when assume_24_hr_time=FALSE"
  )
})

test_that("generate_dtc errors correctly", {
  expect_error(
    generate_dtc(),
    regexp="At least one of `datetime` or `date` must be given"
  )
  expect_error(
    generate_dtc(LETTERS[1:3], LETTERS[1:2]),
    regexp="`datetime` and `date` must be the same length"
  )
  expect_error(
    generate_dtc(date=LETTERS[1:3], time=LETTERS[1:2]),
    regexp="`date` and `time` must be the same length"
  )
  expect_error(
    generate_dtc(date="2020-05-15", time="4:01"),
    regexp="Some times appear to be very early in the morning (before 05 hours), please confirm that these times come from a 24-hour clock.  If they do, set `assume_24_hr_time=TRUE`",
    fixed=TRUE,
    info="Unusual times are caught"
  )
  expect_error(
    generate_dtc(date="foo"),
    regexp="Some output does not appear to be an ISO8601 datetime formatted with SDTM unknowns: fooTUN:UN:UN",
    fixed=TRUE,
    info="invalid formats are caught"
  )
})

test_that("dateany_to_date", {
  expect_error(
    dateany_to_date(c("2022-01-02", "2022-02-31", "")),
    "Not all input strings match date formats: ''"
  )
  expect_equal(
    dateany_to_date("2022-01-02"),
    as.Date("2022-01-02")
  )
  expect_equal(
    dateany_to_date("2022-01-02T03:04"),
    as.Date("2022-01-02")
  )
  expect_equal(
    dateany_to_date(as.Date("2022-01-02")),
    as.Date("2022-01-02")
  )
  expect_equal(
    dateany_to_date(as.POSIXct("2022-01-02T03:04", tryFormats = "%Y-%m-%dT%H:%M")),
    as.Date("2022-01-02")
  )
  expect_equal(
    dateany_to_date(c("2022-01-02", "2022-01-03")),
    as.Date(c("2022-01-02", "2022-01-03"))
  )
  expect_equal(
    dateany_to_date(c("2022-01-02", "2022-01-03", NA)),
    as.Date(c("2022-01-02", "2022-01-03", NA))
  )
  expect_error(
    dateany_to_date(5),
    "Invalid input class: numeric"
  )
  expect_error(
    dateany_to_date(c("2022-01-02", "2022-02-31", NA)),
    "NAs introduced in date conversion: '2022-02-31'"
  )
})

test_that("make_dy", {
  expect_equal(
    make_dy(c("2022-01-02", "2022-01-03", "2022-01-04"), "2022-01-03"),
    c(-1L, 1L, 2L)
  )
  expect_equal(
    make_dy(c("2022-01-02", "2022-01-03", "2022-01-04", NA), "2022-01-03"),
    c(-1L, 1L, 2L, NA_integer_)
  )
  expect_error(
    make_dy(c("2022-01-02", "2022-01-03", "2022-01-04", NA), c("2022-01-03", "2022-01-04"))
  )
  expect_equal(
    make_dy(c("2022-01-02", "2022-01-03", "2022-01-04", NA), rep(c("2022-01-03", "2022-01-04"), each = 2)),
    c(-1L, 1L, 1L, NA_integer_)
  )
})

test_that("dtc_complete_to_datetime keeps only complete date-times", {
  expect_equal(
    dtc_complete_to_datetime(
      c("2015-04-13T08:00", "2015-04-13T08:00:01.5", "2015-04-13T08:00+02:00",
        "2015-04-13T08:00:00-01:30", "2015-04-13T08", "2015-04-13", "2015-04",
        "2015-04-13TUN:UN:UN", "", NA)
    ),
    as.POSIXct(
      c("2015-04-13 08:00:00", "2015-04-13 08:00:01.5", "2015-04-13 06:00:00",
        "2015-04-13 09:30:00", NA, NA, NA, NA, NA, NA),
      tz = "UTC"
    )
  )
  expect_equal(dtc_complete_to_datetime(character()), as.POSIXct(numeric(), origin = "1970-01-01", tz = "UTC"))
  expect_equal(dtc_complete_to_datetime(NA_character_), as.POSIXct(NA_real_, tz = "UTC"))
  expect_equal(dtc_complete_to_datetime(as.Date("2015-04-13")), as.POSIXct(NA_real_, tz = "UTC"))
  expect_error(dtc_complete_to_datetime(5), regexp = "Invalid input class: numeric")
})

test_that("dtc_complete_to_datetime reads values without an offset in tz", {
  skip_if_no_time_zone("America/New_York")
  expect_equal(
    dtc_complete_to_datetime("2015-04-13T08:00", tz = "America/New_York"),
    as.POSIXct("2015-04-13 08:00", tz = "America/New_York")
  )
})

test_that("dateany_to_date and make_dy keep the date of a date-time in its own time zone", {
  skip_if_no_time_zone(c("America/New_York", "Asia/Tokyo"))
  late_ny <- as.POSIXct("2022-01-02 22:00", tz = "America/New_York")
  early_tokyo <- as.POSIXct("2022-01-02 01:00", tz = "Asia/Tokyo")
  expect_equal(dateany_to_date(late_ny), as.Date("2022-01-02"))
  expect_equal(dateany_to_date(early_tokyo), as.Date("2022-01-02"))
  expect_equal(dateany_to_date(as.POSIXlt(late_ny)), as.Date("2022-01-02"))
  expect_equal(dateany_to_date(as.POSIXlt(early_tokyo)), as.Date("2022-01-02"))
  expect_equal(
    dateany_to_date(c(late_ny, NA)),
    as.Date(c("2022-01-02", NA))
  )
  expect_equal(make_dy(late_ny, "2022-01-02"), 1L)
  expect_equal(make_dy(early_tokyo, "2022-01-02"), 1L)
  expect_equal(make_dy("2022-01-03", late_ny), 2L)
})

test_that("sdtm_dtc_to_datetime data.frame and list methods pass arguments on", {
  d <- data.frame(XXDTC = c("2020-01-02T03:04", "2020-01-02T03"), XXORRES = "A")
  # truncated = 1 requires minutes, so the hour-only value does not parse
  expect_warning(
    ret_truncated <- sdtm_dtc_to_datetime(d, truncated = 1),
    regexp = "1 failed to parse"
  )
  expect_equal(ret_truncated$XXDTC, as.POSIXct(c("2020-01-02 03:04", NA), tz = "UTC"))
  expect_equal(sdtm_dtc_to_datetime(d)$XXORRES, c("A", "A"))
})

test_that("sdtm_dtc_to_datetime data.frame and list methods pass tz on", {
  skip_if_no_time_zone("America/New_York")
  d <- data.frame(XXDTC = c("2020-01-02T03:04", "2020-01-02T03"), XXORRES = "A")
  expect_equal(
    sdtm_dtc_to_datetime(d, tz = "America/New_York")$XXDTC,
    as.POSIXct(c("2020-01-02 03:04", "2020-01-02 03:00"), tz = "America/New_York")
  )
  expect_equal(
    sdtm_dtc_to_datetime(list(XX = d), tz = "America/New_York")$XX$XXDTC,
    as.POSIXct(c("2020-01-02 03:04", "2020-01-02 03:00"), tz = "America/New_York")
  )
})

test_that("import_sdtm sends ... to rio::import only, also with auto_dtc", {
  ld_sdtm <-
    suppressMessages(
      import_sdtm(path = test_path("example-sdtm"), auto_dtc = TRUE, setclass = "tbl_df")
    )
  expect_s3_class(ld_sdtm$DM, "tbl_df")
  expect_s3_class(ld_sdtm$DM$RFPENDTC, "POSIXct")
  expect_equal(nrow(ld_sdtm$DM), nrow(suppressMessages(import_sdtm(test_path("example-sdtm/dm.xpt")))$DM))
})

test_that("dtc_complete_to_datetime reads every complete form the pattern accepts", {
  # Each accepted complete form and the instant (in UTC) it stands for
  forms <-
    rbind(
      data.frame(dtc = "2020-04-02T03:04", utc = "2020-04-02 03:04:00"),
      data.frame(dtc = "2020-04-02T03:04:05", utc = "2020-04-02 03:04:05"),
      data.frame(dtc = "2020-04-02T03:04:05.5", utc = "2020-04-02 03:04:05.5"),
      data.frame(dtc = "2020-04-02T03:04:05,5", utc = "2020-04-02 03:04:05.5"),
      data.frame(dtc = "2020-04-02T23:59:59.999", utc = "2020-04-02 23:59:59.999"),
      data.frame(dtc = "2020-04-02T03:04Z", utc = "2020-04-02 03:04:00"),
      data.frame(dtc = "2020-04-02T03:04:05Z", utc = "2020-04-02 03:04:05"),
      data.frame(dtc = "2020-04-02T03:04:05.5Z", utc = "2020-04-02 03:04:05.5"),
      data.frame(dtc = "2020-04-02T03:04:05,5Z", utc = "2020-04-02 03:04:05.5"),
      data.frame(dtc = "2020-04-02T03:04+02", utc = "2020-04-02 01:04:00"),
      data.frame(dtc = "2020-04-02T03:04+02:30", utc = "2020-04-02 00:34:00"),
      data.frame(dtc = "2020-04-02T03:04-00:30", utc = "2020-04-02 03:34:00"),
      data.frame(dtc = "2020-04-02T03:04:05-10:00", utc = "2020-04-02 13:04:05"),
      data.frame(dtc = "2020-04-02T03:04:05+14", utc = "2020-04-01 13:04:05"),
      data.frame(dtc = "2020-04-02T03:04:05.123+05:45", utc = "2020-04-01 21:19:05.123"),
      data.frame(dtc = "2020-04-02T03:04:05,25-00:15", utc = "2020-04-02 03:19:05.25")
    )
  expect_equal(
    is_ISO8601_calendar_datetime(forms$dtc, truncated = 1),
    rep(TRUE, nrow(forms))
  )
  expect_no_warning(ret <- dtc_complete_to_datetime(forms$dtc))
  expect_equal(ret, as.POSIXct(forms$utc, tz = "UTC"), tolerance = 1e-6)
})

test_that("dtc_complete_to_datetime with a non-UTC tz gives no message and the same instants", {
  skip_if_no_time_zone("America/New_York")
  x <- c("2015-04-13T08:00Z", "2015-04-13T08:00+02:00", "2015-04-13T08:00")
  expect_no_message(ret <- dtc_complete_to_datetime(x, tz = "America/New_York"))
  expect_equal(attr(ret, "tzone"), "America/New_York")
  expect_equal(
    as.numeric(ret),
    as.numeric(as.POSIXct(c("2015-04-13 08:00", "2015-04-13 06:00", "2015-04-13 12:00"), tz = "UTC"))
  )
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = "2015-04-13T08:00Z")
  expect_no_message(ret_first <- sdtm_first_dose(ex, tz = "America/New_York"))
  expect_equal(as.numeric(ret_first$DTC_first_dose), as.numeric(as.POSIXct("2015-04-13 08:00", tz = "UTC")))
})

test_that("dtc_complete_to_datetime gives NA with a warning for a local time that does not exist", {
  skip_if_no_time_zone("America/New_York")
  # Clocks in New York moved from 02:00 to 03:00 on 2015-03-08
  expect_warning(
    ret <- dtc_complete_to_datetime(c("2015-03-08T02:30", "2015-03-08T03:30"), tz = "America/New_York"),
    regexp = 'Some date-times do not exist in the time zone America/New_York (for example the hour skipped when clocks move forward) and are NA: "2015-03-08T02:30"',
    fixed = TRUE
  )
  expect_equal(ret, as.POSIXct(c(NA, "2015-03-08 03:30"), tz = "America/New_York"))
  # With a UTC offset the instant is known, so it exists
  expect_no_warning(dtc_complete_to_datetime("2015-03-08T02:30-05:00", tz = "America/New_York"))
})

test_that("dtc_complete_to_datetime handles high-precision sub-second values and ambiguous fall-back hours", {
  base_utc <- as.numeric(as.POSIXct("2020-04-02 08:59:59", tz = "UTC"))
  expect_no_warning(ret_utc <- dtc_complete_to_datetime("2020-04-02T08:59:59.9999999", tz = "UTC"))
  expect_identical(attr(ret_utc, "tzone"), "UTC")
  expect_lt(abs(as.numeric(ret_utc) - (base_utc + 0.9999999)), 1e-6)
  expect_equal(as.numeric(ret_utc) - base_utc, 0.9999999, tolerance = 1e-6)

  expect_no_warning(ret_utc_us <- dtc_complete_to_datetime("2020-04-02T08:59:59.999999", tz = "UTC"))
  expect_lt(abs(as.numeric(ret_utc_us) - (base_utc + 0.999999)), 1e-6)
  expect_lt(as.numeric(ret_utc_us), base_utc + 1)

  skip_if_no_time_zone("America/New_York")
  base_ny <- as.numeric(as.POSIXct("2020-04-02 08:59:59", tz = "America/New_York"))
  expect_no_warning(ret_ny <- dtc_complete_to_datetime("2020-04-02T08:59:59.9999999", tz = "America/New_York"))
  expect_identical(attr(ret_ny, "tzone"), "America/New_York")
  expect_lt(abs(as.numeric(ret_ny) - (base_ny + 0.9999999)), 1e-6)
  expect_equal(as.numeric(ret_ny) - base_ny, 0.9999999, tolerance = 1e-6)

  expect_no_warning(ret_ny_us <- dtc_complete_to_datetime("2020-04-02T08:59:59.999999", tz = "America/New_York"))
  expect_lt(abs(as.numeric(ret_ny_us) - (base_ny + 0.999999)), 1e-6)
  expect_lt(as.numeric(ret_ny_us), base_ny + 1)

  expect_warning(
    ret_ambig <- dtc_complete_to_datetime("2020-11-01T01:30", tz = "America/New_York"),
    regexp = 'Some date-times are ambiguous in the time zone America/New_York (for example the hour repeated when clocks move back): "2020-11-01T01:30"',
    fixed = TRUE
  )
  expect_identical(attr(ret_ambig, "tzone"), "America/New_York")
  expect_identical(format(ret_ambig, "%Y-%m-%dT%H:%M", tz = "America/New_York"), "2020-11-01T01:30")
  expect_no_warning(dtc_complete_to_datetime("2020-11-01T01:30-05:00", tz = "America/New_York"))
})

test_that("dtc_first_datetime returns NA when a leading partial date is invalid", {
  na_posix <- as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  expect_identical(dtc_first_datetime(c("2020-04-13T08:00", "2020-13-04")), na_posix)
  expect_identical(dtc_first_datetime(c("2020-04-13T08:00", "2020-99-99")), na_posix)
  expect_identical(dtc_first_datetime(c("2020-04-13T08:00", "2021-02-30")), na_posix)
  expect_equal(
    dtc_first_datetime(c("2020-04-13T08:00", "2020-05")),
    as.POSIXct("2020-04-13 08:00:00", tz = "UTC")
  )
  expect_identical(dtc_date_number(character(0), 6), integer(0))
})

test_that("sdtm_dtc_to_datetime and dtc_complete_to_datetime handle logical NA and factors", {
  expect_identical(sdtm_dtc_to_datetime(NA), as.Date(NA))
  expect_identical(
    sdtm_dtc_to_datetime(data.frame(EXSTDTC = NA)),
    data.frame(EXSTDTC = as.Date(NA))
  )
  expect_error(sdtm_dtc_to_datetime(TRUE), regexp = "must be all NA when logical")
  expect_identical(sdtm_dtc_to_datetime(factor("2020-04-02")), as.Date("2020-04-02"))
  expect_equal(
    sdtm_dtc_to_datetime(data.frame(EXSTDTC = factor("2020-04-02T08:00"))),
    data.frame(EXSTDTC = as.POSIXct("2020-04-02 08:00:00", tz = "UTC"))
  )
  expect_equal(
    dtc_complete_to_datetime(NA),
    as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  )
  expect_error(dtc_complete_to_datetime(TRUE), regexp = "Invalid input class: logical")
})

test_that("make_dy returns integer for all-NA reference and empty input", {
  expect_identical(
    make_dy(c("2022-01-02", "2022-01-03"), NA_character_),
    c(NA_integer_, NA_integer_)
  )
  expect_identical(
    make_dy(character(0), "2022-01-03"),
    integer(0)
  )
})

test_that("generate_dtc restricts early-hour check to padded rows with missing datetime", {
  expect_identical(
    generate_dtc(
      datetime = c("2020-01-01T12:00", NA),
      date = rep("2020-01-01", 2),
      time = c("02:00", "9:00")
    ),
    c("2020-01-01T12:00", "2020-01-01T09:00")
  )
  expect_identical(
    generate_dtc(
      datetime = c("2020-01-01T12:00", NA),
      date = rep("2020-01-01", 2),
      time = c("3:00", "9:00")
    ),
    c("2020-01-01T12:00", "2020-01-01T09:00")
  )
  expect_identical(
    generate_dtc(
      date = c("2020-01-01", "2020-01-01"),
      time = c("9:00", "02:00")
    ),
    c("2020-01-01T09:00", "2020-01-01T02:00")
  )
  expect_error(
    generate_dtc(date = "2020-01-01", time = "3:00"),
    regexp = "Some times appear to be very early in the morning"
  )
})

test_that("generate_dtc handles logical NA and factor inputs", {
  expect_identical(generate_dtc(date = NA), NA_character_)
  expect_identical(
    generate_dtc(datetime = NA, date = "2020-01-01"),
    "2020-01-01TUN:UN:UN"
  )
  expect_identical(
    generate_dtc(date = factor("2020-01-01")),
    "2020-01-01TUN:UN:UN"
  )
  expect_identical(
    generate_dtc(date = "2020-01-01", time = factor("05:12")),
    "2020-01-01T05:12"
  )
})
