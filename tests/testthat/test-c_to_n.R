context("c_to_n")

test_that("vector classes other than character work", {
  expect_equal(expect_warning(c_to_n(1)), 1)
  expect_equal(expect_warning(c_to_n(as.integer(1))), as.integer(1))
  expect_equal(c_to_n(factor(1)), c_to_n("1"))
  expect_equal(expect_warning(c_to_n(TRUE)), NA_real_)
  expect_equal(c_to_n(NA), NA_real_, info="No warning with all logical(NA)")
})

test_that("character works for basic character strings", {
  expect_equal(c_to_n("5"), 5)
  expect_equal(c_to_n(c("5", "6")), 5:6)
  expect_equal(c_to_n(c("5", "^")), c(5, NA))
  expect_equal(c_to_n(c("5", NA)), c(5, NA))
})

test_that("character works for all expected numeric strings", {
  expect_equal(
    c_to_n(
      c("5", "6.", ".7", "6.1", "0.8",
        "2e1", "3E2", "4e+3", "5E-2")
    ),
    c(5, 6, 0.7, 6.1, 0.8,
      20, 300, 4000, 0.05),
    info="Working, general number formats"
  )
  expect_equal(
    c_to_n(
      c(" 5", " 6.", " .7", "6.1 ", "0.8 ",
        " 2e1 ", " 3E2 ", " 4e+3 ", " 5E-2")
    ),
    c(5, 6, 0.7, 6.1, 0.8,
      20, 300, 4000, 0.05),
    info="Spaces are removed from the beginning or end."
  )
})

test_that("data.frame (including tibble) outputs work", {
  expect_equal(
    c_to_n(data.frame(A=1)),
    data.frame(A=1),
    info="data.frames are unmodified, if no modification is required."
  )
  expect_equal(
    c_to_n(data.frame(STRESC=1)),
    data.frame(STRESC=1),
    info="data.frames are unmodified, if no columns matching the expected column regex are detected (even for close cousins)."
  )
  expect_equal(
    expect_warning(
      expect_message(
        c_to_n(data.frame(OOSTRESC=1)),
        regexp="Converting column OOSTRESC to OOSTRESN"
      ),
      regexp="is generally not called on a numeric vector"
    ),
    data.frame(OOSTRESC=1, OOSTRESN=1),
    info="data.frames are modified correctly, numeric input"
  )
  expect_equal(
    expect_message(
      c_to_n(data.frame(OOSTRESC="1")),
      regexp="Converting column OOSTRESC to OOSTRESN"
    ),
    data.frame(OOSTRESC="1", OOSTRESN=1),
    info="data.frames are modified correctly, factor input"
  )
  expect_equal(
    expect_message(
      c_to_n(data.frame(OOSTRESC="1")),
      regexp="Converting column OOSTRESC to OOSTRESN"
    ),
    data.frame(OOSTRESC="1", OOSTRESN=1),
    info="data.frames are modified correctly, character input"
  )
  expect_equal(
    expect_message(
      c_to_n(tibble::tibble(OOSTRESC="1")),
      regexp="Converting column OOSTRESC to OOSTRESN"
    ),
    tibble::tibble(OOSTRESC="1", OOSTRESN=1),
    info="tibbles are modified correctly, character input"
  )
  expect_equal(
    expect_message(
      c_to_n(tibble::tibble(OOSTRESC="1", OOSTRESN=2)),
      regexp="The following numeric columns already exist, not generating from the character equivalent: OOSTRESN"
    ),
    tibble::tibble(OOSTRESC="1", OOSTRESN=2),
    info="columns are not replaced"
  )
})

test_that("c_to_n.data.frame passes arguments on to the column method", {
  d <- data.frame(LBSTRESC = c("1", "2"))
  ret <- suppressMessages(c_to_n(d, pattern_numeric = "^1$"))
  expect_equal(ret$LBSTRESN, c(1, NA))
})

test_that("c_to_n.data.frame ignores --DTC columns", {
  expect_identical(c_to_n(sdtm_example_theoph_ex, verbose = FALSE), sdtm_example_theoph_ex)
  expect_false("AESTDTN" %in% names(c_to_n(sdtm_example_dataverse_ae, verbose = FALSE)))

  d_dt <- data.frame(
    EXSTDTC = as.POSIXct("2020-01-01 08:00:00", tz = "UTC"),
    LBSTRESC = "1.5"
  )
  res_dt <- c_to_n(d_dt, verbose = FALSE)
  expect_identical(names(res_dt), c("EXSTDTC", "LBSTRESC", "LBSTRESN"))
  expect_identical(res_dt$LBSTRESN, 1.5)
})

test_that("c_to_n.data.frame(verbose = FALSE) suppresses all messages", {
  d <- data.frame(LBSTRESC = "1", EGSTRESC = "2", EGSTRESN = 2)
  expect_no_message(res <- c_to_n(d, verbose = FALSE))
  expect_identical(res$LBSTRESN, 1)
  expect_identical(res$EGSTRESN, 2)

  expect_no_message(res2 <- c_to_n(data.frame(LBSTRESC = "1"), verbose = FALSE))
  expect_identical(res2$LBSTRESN, 1)
})
