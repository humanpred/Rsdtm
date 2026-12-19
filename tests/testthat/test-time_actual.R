test_that("sdtm_time_actual differences date-times, not dates", {
  d <-
    data.frame(
      PCDTC = c("2015-04-13T10:30", "2015-04-13", "", NA, "2015-04-14T08:00:00", "2015-04-13T10:30+01:00", "2015-04-13T08:30:30"),
      DTC_first_dose = "2015-04-13T08:00"
    )
  ret <- sdtm_time_actual(d)
  expect_equal(ret$PCactual_hours, c(2.5, NA, NA, NA, 24, 1.5, 0.5 + 30 / 3600))
  expect_equal(
    sdtm_time_actual(d[1, ], units = "mins")$PCactual_mins,
    150
  )
})

test_that("sdtm_time_actual works with the output of sdtm_first_dose", {
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = c("2015-04-13T08:00", ""))
  pc <- data.frame(USUBJID = "A", PCDTC = c("2015-04-13T07:00", "2015-04-13T09:15"))
  d <- merge(pc, sdtm_first_dose(ex))
  expect_equal(sdtm_time_actual(d)$PCactual_hours, c(-1, 1.25))
})

test_that("sdtm_time_actual uses tz for values without a UTC offset", {
  skip_if_no_time_zone("America/New_York")
  # Clocks in New York moved forward by one hour at 02:00 on 2015-03-08
  d <- data.frame(PCDTC = "2015-03-08T12:00", DTC_first_dose = "2015-03-08T00:00")
  expect_equal(sdtm_time_actual(d)$PCactual_hours, 12)
  expect_equal(sdtm_time_actual(d, tz = "America/New_York")$PCactual_hours, 11)
})

test_that("sdtm_time_actual with empty and all-missing input, the list method, and errors", {
  d_empty <- data.frame(PCDTC = character(), DTC_first_dose = character())
  expect_equal(sdtm_time_actual(d_empty)$PCactual_hours, numeric())
  d_na <- data.frame(PCDTC = c(NA_character_, ""), DTC_first_dose = c("", NA))
  expect_equal(sdtm_time_actual(d_na)$PCactual_hours, c(NA_real_, NA_real_))
  d <- data.frame(PCDTC = "2015-04-13T10:30", DTC_first_dose = "2015-04-13T08:00")
  expect_equal(sdtm_time_actual(list(PC = d)), list(PC = sdtm_time_actual(d)))
  expect_error(
    sdtm_time_actual(data.frame(PCDTC = "2015-04-13T10:30")),
    regexp = "`ref_col` (DTC_first_dose) is not a column in `x`",
    fixed = TRUE
  )
})

test_that("sdtm_first_dose and sdtm_time_actual agree on tz", {
  ex <- data.frame(USUBJID = "A", EXTRT = "X", EXSTDTC = "2015-04-13T08:00")
  pc <- data.frame(USUBJID = "A", PCDTC = "2015-04-13T10:30")
  m_utc <- merge(pc, sdtm_first_dose(ex))
  expect_equal(sdtm_time_actual(m_utc)$PCactual_hours, 2.5)
  skip_if_no_time_zone("America/New_York")
  m_ny <- merge(pc, sdtm_first_dose(ex, tz = "America/New_York"))
  expect_equal(
    m_ny$DTC_first_dose,
    as.POSIXct("2015-04-13 08:00", tz = "America/New_York")
  )
  expect_equal(sdtm_time_actual(m_ny, tz = "America/New_York")$PCactual_hours, 2.5)
  # The list method passes tz on
  expect_equal(
    sdtm_first_dose(list(EX = ex), tz = "America/New_York"),
    sdtm_first_dose(ex, tz = "America/New_York")
  )
})

test_that("sdtm_time_actual accepts an all-NA logical --DTC column", {
  ae <- data.frame(
    AESTDTC = "2015-04-13T10:30",
    AEENDTC = NA,
    DTC_first_dose = "2015-04-13T08:00"
  )
  ret <- sdtm_time_actual(ae)
  expect_identical(ret$AESTactual_hours, 2.5)
  expect_identical(ret$AEENactual_hours, NA_real_)
})
