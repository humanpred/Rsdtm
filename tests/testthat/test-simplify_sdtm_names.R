test_that("simplify_sdtm_names removes the domain prefix for a single domain", {
  d <- data.frame(
    DOMAIN = c("AE", "AE"),
    AETERM = c("Headache", "Nausea"),
    USUBJID = c("S1-1", "S1-2")
  )
  expect_identical(
    simplify_sdtm_names(d),
    data.frame(
      DOMAIN = c("AE", "AE"),
      TERM = c("Headache", "Nausea"),
      USUBJID = c("S1-1", "S1-2")
    )
  )
  # 0-row and no-DOMAIN data frames are returned unchanged
  d_empty <- data.frame(DOMAIN = character(0), AETERM = character(0))
  expect_identical(simplify_sdtm_names(d_empty), d_empty)
  d_nodomain <- data.frame(AETERM = "Headache")
  expect_identical(simplify_sdtm_names(d_nodomain), d_nodomain)
})

test_that("simplify_sdtm_names errors on NA or multiple DOMAIN values", {
  expect_error(
    simplify_sdtm_names(data.frame(DOMAIN = NA_character_, AETERM = "Headache")),
    regexp = "DOMAIN must not contain NA values.",
    fixed = TRUE,
    class = "rsdtm_error_simplify_sdtm_names"
  )
  expect_error(
    simplify_sdtm_names(data.frame(DOMAIN = c("AE", NA), AETERM = c("Headache", "Nausea"))),
    regexp = "DOMAIN must not contain NA values.",
    fixed = TRUE,
    class = "rsdtm_error_simplify_sdtm_names"
  )
  expect_error(
    simplify_sdtm_names(data.frame(DOMAIN = c("AE", "DM"), AETERM = c("x", "y"), DMAGE = c(1, 2))),
    regexp = "x must contain a single DOMAIN value, found: AE, DM",
    fixed = TRUE,
    class = "rsdtm_error_simplify_sdtm_names"
  )
})
