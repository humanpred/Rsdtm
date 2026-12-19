# This is how the example SDTM data were created
# rio::export(x = pharmaversesdtm::dm, file = test_path("example-sdtm/dm.xpt"))
# rio::export(x = pharmaversesdtm::suppdm, file = test_path("example-sdtm/suppdm.xpt"))

test_that("import_sdtm", {
  # Automatically import a directory
  expect_message(
    import_sdtm(path = test_path("example-sdtm")),
    regexp = "Detected domain SUPPDM from data."
  )

  # Import a single file
  expect_message(
    import_sdtm(path = test_path("example-sdtm/dm.xpt")),
    regexp = "Detected domain DM from data."
  )
})

test_that("import_sdtm expected errors", {
  expect_error(
    import_sdtm(path = "foo"),
    regexp = 'The following were not found as directories or files: "foo"'
  )
  expect_error(
    suppressMessages(import_sdtm(path = test_path("example-sdtm/suppdm.xpt"), auto_supp = TRUE)),
    regexp = "Domain DM was not found when trying to auto-combine --SUPP data with SUPPDM"
  )
})

test_that("import_sdtm auto_supp automatically merges --SUPP domains", {
  expect_message(
    ld_sdtm <- import_sdtm(path = test_path("example-sdtm")),
    regexp = "Detected domain SUPPDM from data."
  )
  expect_named(ld_sdtm, c("DM", "SUPPDM"))

  expect_message(
    ld_sdtm <- import_sdtm(path = test_path("example-sdtm"), auto_supp = TRUE),
    regexp = "Detected domain SUPPDM from data."
  )
  expect_named(ld_sdtm, "DM")
})

test_that("import_sdtm returns a named list for a single file while import_sdtm_file returns a data.frame", {
  dm_list <- suppressMessages(import_sdtm(path = test_path("example-sdtm/dm.xpt")))
  expect_type(dm_list, "list")
  expect_named(dm_list, "DM")
  expect_s3_class(dm_list$DM, "data.frame")

  dm_df <- import_sdtm_file(path = test_path("example-sdtm/dm.xpt"))
  expect_s3_class(dm_df, "data.frame")
})

test_that("import_sdtm handles empty inputs with auto_supp = TRUE", {
  empty_dir <- tempfile()
  dir.create(empty_dir)
  on.exit(unlink(empty_dir, recursive = TRUE), add = TRUE)

  expect_identical(import_sdtm(empty_dir, auto_supp = TRUE), list())
  expect_identical(import_sdtm(character(0), auto_supp = TRUE), list())
})

test_that("import_sdtm_dir errors on duplicate domains within the same extension even when earlier extensions match nothing", {
  dup_dir <- tempfile()
  dir.create(dup_dir)
  on.exit(unlink(dup_dir, recursive = TRUE), add = TRUE)

  file.copy(test_path("example-sdtm/dm.xpt"), file.path(dup_dir, "dm.xpt"))
  file.copy(test_path("example-sdtm/dm.xpt"), file.path(dup_dir, "dm_copy.xpt"))

  expect_error(
    suppressMessages(import_sdtm_dir(dup_dir)),
    regexp = "The following names are duplicated: DM",
    fixed = TRUE
  )
})

test_that("append_no_duplicate_names keeps non-duplicated values and handles NULL x", {
  expect_warning(
    res <- append_no_duplicate_names(list(DM = 1), list(DM = 2, AE = 3), method = warning),
    regexp = "The following names are duplicated: DM",
    fixed = TRUE
  )
  expect_identical(res, list(DM = 1, AE = 3))
  expect_identical(
    append_no_duplicate_names(NULL, list(DM = 2, AE = 3)),
    list(DM = 2, AE = 3)
  )
})

