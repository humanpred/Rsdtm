test_that("sdtm_first_dose takes the earliest dose by time, not by text", {
  ex <-
    rbind(
      # A blank value is ignored
      data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = c("2015-04-13T08:00", "")),
      # A date-only value on a later day does not hide an earlier time
      data.frame(USUBJID = "B", EXTRT = "X", EXSTDTC = c("2015-04-13", "2015-04-12T23:00")),
      # A date-only value on an earlier day makes the time unknown
      data.frame(USUBJID = "C", EXTRT = "X", EXSTDTC = c("2015-04-12", "2015-04-13T08:00")),
      # Seconds are kept
      data.frame(USUBJID = "D", EXTRT = "X", EXSTDTC = c("2015-04-13T09:00", "2015-04-13T08:30:15")),
      # All blank
      data.frame(USUBJID = "E", EXTRT = "X", EXSTDTC = c("", NA)),
      # An hour-only value on the same day makes the time unknown
      data.frame(USUBJID = "F", EXTRT = "X", EXSTDTC = c("2015-04-13T08", "2015-04-13T09:00")),
      # The UTC offset is honoured: 08:00+02:00 is 06:00 UTC
      data.frame(USUBJID = "G", EXTRT = "X", EXSTDTC = c("2015-04-13T07:00", "2015-04-13T08:00+02:00")),
      # A partial date in an earlier or the same month makes the time unknown
      data.frame(USUBJID = "H", EXTRT = "X", EXSTDTC = c("2015-04", "2015-04-13T08:00")),
      # A partial date in a later month does not
      data.frame(USUBJID = "I", EXTRT = "X", EXSTDTC = c("2015-05", "2015-04-13T08:00")),
      # Unknown time parts as written by generate_dtc() on the same day
      data.frame(USUBJID = "J", EXTRT = "X", EXSTDTC = c("2015-04-13TUN:UN:UN", "2015-04-13T08:00"))
    )
  ret <- sdtm_first_dose(ex)
  expect_equal(ret$USUBJID, LETTERS[1:10])
  expect_equal(
    ret$DTC_first_dose,
    as.POSIXct(
      c(
        "2015-04-13 08:00:00", "2015-04-12 23:00:00", NA, "2015-04-13 08:30:15",
        NA, NA, "2015-04-13 06:00:00", NA, "2015-04-13 08:00:00", NA
      ),
      tz = "UTC"
    )
  )
})

test_that("sdtm_first_dose with POSIXct, Date, single-row, and empty input", {
  ex_posix <-
    data.frame(
      USUBJID = c("A", "A", "B"),
      EXTRT = "X",
      EXSTDTC = as.POSIXct(c("2015-04-13 08:00", "2015-04-13 07:00", NA), tz = "UTC")
    )
  ret <- sdtm_first_dose(ex_posix)
  expect_equal(ret$DTC_first_dose, as.POSIXct(c("2015-04-13 07:00", NA), tz = "UTC"))

  # Dates have no time of day, so the time of the first dose is unknown
  ex_date <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = as.Date("2015-04-13"))
  expect_equal(sdtm_first_dose(ex_date)$DTC_first_dose, as.POSIXct(NA_real_, tz = "UTC"))

  ex_one <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = "2015-04-13T08:00")
  expect_equal(sdtm_first_dose(ex_one)$DTC_first_dose, as.POSIXct("2015-04-13 08:00", tz = "UTC"))

  ex_empty <- data.frame(USUBJID = character(), EXTRT = character(), EXSTDTC = character())
  ret_empty <- sdtm_first_dose(ex_empty, trt_value = "X")
  expect_equal(nrow(ret_empty), 0L)
  expect_s3_class(ret_empty$DTC_first_dose, "POSIXct")
})

test_that("sdtm_first_dose list method and errors", {
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = "2015-04-13T08:00")
  expect_equal(sdtm_first_dose(list(EX = ex)), sdtm_first_dose(ex))
  expect_error(sdtm_first_dose(list(PC = ex)), regexp = "The list does not have an element named 'EX'")
  expect_error(
    sdtm_first_dose(rbind(ex, data.frame(USUBJID = "A", EXTRT = "Y", EXSTDTC = "2015-04-13"))),
    regexp = "Only one value is expected in the trt_col"
  )
})

test_that("dtc_first_datetime treats white space as blank and text without a date as unknown", {
  first <- as.POSIXct("2015-04-13 08:00", tz = "UTC")
  expect_equal(dtc_first_datetime(c("2015-04-13T08:00", "  ")), first)
  expect_equal(dtc_first_datetime(c("2015-04-13T08:00", "\t")), first)
  expect_equal(dtc_first_datetime(c(" 2015-04-13T08:00 ", "")), first)
  # Text that is no date says nothing about when the dose was given, so it
  # could be the earliest dose
  expect_equal(dtc_first_datetime(c("2015-04-13T08:00", "UNK")), first[NA_integer_])
  expect_equal(dtc_first_datetime(c("2015-04-13T08:00", "NOT DONE")), first[NA_integer_])
  expect_equal(dtc_first_datetime(c("UNK", "  ")), first[NA_integer_])
})

test_that("dtc_date_part_after compares year, month, and day as numbers", {
  expect_equal(
    dtc_date_part_after(
      c("2016", "2015", "2014", "2015-05", "2015-04", "2015-03", "2015-04-14", "2015-04-13", "2015-04-12", "2016-01-01"),
      "2015-04-13"
    ),
    c(TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE)
  )
  expect_equal(dtc_date_part_after(character(), "2015-04-13"), logical())
})

test_that("dtc_first_datetime limits: same-day incomplete values and mixed offsets", {
  # An incomplete value later on the same day still makes the time unknown
  expect_equal(
    dtc_first_datetime(c("2015-04-13T08:00", "2015-04-13T20")),
    as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC")
  )
  # A date-only value is compared with the date as written in the earliest
  # complete value, not its date in UTC
  expect_equal(
    dtc_first_datetime(c("2015-04-13T23:00-05:00", "2015-04-14")),
    as.POSIXct("2015-04-14 04:00", tz = "UTC")
  )
})

test_that("sdtm_first_dose and sdtm_time_actual read a factor as its text", {
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = factor(c("2015-04-13T09:00", "2015-04-13T08:00", "")))
  ret <- sdtm_first_dose(ex)
  expect_equal(ret$DTC_first_dose, as.POSIXct("2015-04-13 08:00", tz = "UTC"))
  pc <- data.frame(PCDTC = factor("2015-04-13T10:30"), DTC_first_dose = factor("2015-04-13T08:00"))
  expect_equal(sdtm_time_actual(pc)$PCactual_hours, 2.5)
})

test_that("sdtm_first_dose accepts an all-NA logical --DTC column", {
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = NA)
  ret <- sdtm_first_dose(ex)
  expect_equal(ret$DTC_first_dose, as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"))
})
