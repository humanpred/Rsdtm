test_that("detect_domain finds the domain from data or the filename", {
  expect_message(
    expect_equal(detect_domain(data.frame(DOMAIN = c("DM", "DM")), "foo.xpt"), "DM"),
    regexp = "Detected domain DM from data."
  )
  expect_message(
    expect_equal(detect_domain(data.frame(RDOMAIN = "DM", QNAM = "A"), "foo.xpt"), "SUPPDM"),
    regexp = "Detected domain SUPPDM from data."
  )
  expect_equal(detect_domain(data.frame(ADDOMAIN = "ADSL"), "foo.xpt", verbose = FALSE), "ADSL")
  expect_equal(detect_domain(data.frame(DOMAIN = "AE", RDOMAIN = "DM"), "foo.xpt", verbose = FALSE), "AE")
  expect_equal(detect_domain(data.frame(RELID = 1, RDOMAIN = c("AE", "DM")), "foo.xpt"), "RELREC")
  expect_message(
    expect_equal(detect_domain(data.frame(A = 1), "path/to/ae.xpt"), "AE"),
    regexp = "Detected domain AE from filename."
  )
  # Zero rows: the DOMAIN column has no value to use
  expect_equal(detect_domain(data.frame(DOMAIN = character()), "path/to/ae.xpt", verbose = FALSE), "AE")
})

test_that("detect_domain does not need a filename when the data identify the domain", {
  expect_equal(detect_domain(data.frame(DOMAIN = "DM"), verbose = FALSE), "DM")
  expect_equal(detect_domain(data.frame(DOMAIN = "DM"), filename = NULL, verbose = FALSE), "DM")
})

test_that("detect_domain errors have a class", {
  expect_error(
    detect_domain(data.frame(DOMAIN = c("DM", "AE")), "foo.xpt"),
    regexp = "More than one domain value cannot be present to make an SDTM name. DOMAIN values found are: DM, AE",
    fixed = TRUE,
    class = "rsdtm_error_multiple_domain_values"
  )
  expect_error(
    detect_domain(data.frame(RDOMAIN = c("DM", "AE")), "foo.xpt"),
    class = "rsdtm_error_detect_domain"
  )
  expect_error(
    detect_domain(data.frame(ADDOMAIN = "A", RDOMAIN = "B"), "foo.xpt"),
    regexp = "Multiple columns that may define the domain are present (ADDOMAIN, RDOMAIN); uncertain how to proceed.",
    fixed = TRUE,
    class = "rsdtm_error_conflicting_domain_columns"
  )
  expect_error(
    detect_domain(data.frame(A = 1)),
    regexp = "filenames may not be NULL.",
    fixed = TRUE,
    class = "rsdtm_error_no_domain"
  )
  expect_error(
    detect_domain(data.frame(A = 1), filename = NULL),
    class = "rsdtm_error_no_domain"
  )
  expect_error(
    detect_domain(data.frame(DOMAIN = character())),
    class = "rsdtm_error_no_domain"
  )
  # Every class also inherits from the shared parent class
  for (current_x in list(data.frame(DOMAIN = c("DM", "AE")), data.frame(ADDOMAIN = "A", RDOMAIN = "B"), data.frame(A = 1))) {
    expect_error(detect_domain(current_x), class = "rsdtm_error_detect_domain")
  }
})

test_that("detect_domain rejects non-data.frame input including lists with RELID", {
  expect_error(
    detect_domain(list(RELID = 1)),
    regexp = "is.data.frame(x) is not TRUE",
    fixed = TRUE
  )
})

test_that("detect_domain validates filename when falling back to filename detection", {
  expect_error(
    detect_domain(data.frame(a = 1), filename = character(0)),
    regexp = "filenames must be a single non-NA, non-empty character string.",
    fixed = TRUE,
    class = "rsdtm_error_no_domain"
  )
  expect_error(
    detect_domain(data.frame(a = 1), filename = NA_character_),
    regexp = "filenames must be a single non-NA, non-empty character string.",
    fixed = TRUE,
    class = "rsdtm_error_no_domain"
  )
  expect_error(
    detect_domain(data.frame(a = 1), filename = ""),
    regexp = "filenames must be a single non-NA, non-empty character string.",
    fixed = TRUE,
    class = "rsdtm_error_no_domain"
  )
  expect_error(
    detect_domain(data.frame(a = 1), filename = c("ae.xpt", "dm.xpt")),
    regexp = "filenames must be a single non-NA, non-empty character string.",
    fixed = TRUE,
    class = "rsdtm_error_no_domain"
  )
})
