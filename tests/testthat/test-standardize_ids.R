test_that("standardize_sdtm_id", {
  # Column order is standardized
  expect_equal(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID="B", USUBJID="C")),
    data.frame(STUDYID="A", USUBJID="C", SUBJID="B")
  )
  # STUDYID is added
  expect_equal(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), studyid="A"),
    data.frame(STUDYID="A", USUBJID="C", SUBJID="B")
  )
  # SUBJID is added
  expect_equal(
    standardize_sdtm_id(data=data.frame(USUBJID="A-C"), studyid="A"),
    data.frame(STUDYID="A", USUBJID="A-C", SUBJID="C")
  )
  # USUBJID is added
  expect_equal(
    standardize_sdtm_id(data=data.frame(SUBJID="A-C"), studyid="B"),
    data.frame(STUDYID="B", USUBJID="B-A-C", SUBJID="A-C")
  )
})

test_that("standardize_sdtm_id id addition", {
  expect_equal(
    standardize_sdtm_id(
      data=data.frame(RANDID="foo"), studyid="B",
      id=data.frame(RANDID="foo", SUBJID="C")
    ),
    data.frame(STUDYID="B", USUBJID="B-C", SUBJID="C")
  )
  expect_error(
    standardize_sdtm_id(
      data=data.frame(RANDID="foo"), studyid="B",
      id=data.frame(RANDID="foo", bar=c("bar", "baz"), SUBJID="C")
    ),
    regexp="Likely merge error, different number of rows in output than input"
  )
})

test_that("standardize_sdtm_id alternate paths", {
  expect_error(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID=NA_character_, USUBJID="C")),
    regexp="NA not allowed in SUBJID"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID="B", USUBJID=NA_character_)),
    regexp="NA not allowed in USUBJID"
  )
  expect_equal(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID=NA_character_, USUBJID="C"), allow_missing_id=TRUE),
    data.frame(STUDYID="A", USUBJID="C", SUBJID=NA_character_)
  )
  expect_equal(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID="B", USUBJID=NA_character_), allow_missing_id=TRUE),
    data.frame(STUDYID="A", USUBJID=NA_character_, SUBJID="B")
  )
  expect_equal(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID="B", USUBJID=NA_character_), allow_missing_id=TRUE),
    data.frame(STUDYID="A", USUBJID=NA_character_, SUBJID=c("B"))
  )
  # Do not create "[STUDYID]-NA" values for USUBJID
  expect_equal(
    standardize_sdtm_id(data=data.frame(STUDYID="A", SUBJID=c("B", NA_character_)), allow_missing_id=TRUE),
    data.frame(STUDYID="A", USUBJID=c("A-B", NA_character_), SUBJID=c("B", NA_character_))
  )
})

test_that("standardize_sdtm_id errors", {
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), sep_usubjid=factor("A")),
    regexp="'sep_usubjid' must be a character"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), sep_usubjid=NA_character_),
    regexp="'sep_usubjid' must not be NA"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), sep_usubjid=c("A", "B")),
    regexp="'sep_usubjid' must be a scalar"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C")),
    regexp='argument "studyid" is missing, with no default'
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), studyid=factor("A")),
    regexp="'studyid' must be a character"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), studyid=NA_character_),
    regexp="'studyid' must not be NA"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(SUBJID="B", USUBJID="C"), studyid=c("A", "B")),
    regexp="'studyid' must be a scalar"
  )
  expect_error(
    standardize_sdtm_id(data=data.frame(STUDYID=NA_character_, SUBJID="B", USUBJID="C")),
    regexp="NA not allowed in STUDYID"
  )
})

test_that("standardize_sdtm_id merges chained id tables without dropping bridge columns", {
  res <- standardize_sdtm_id(
    data = data.frame(RANDID = "R1", VAL = 1),
    id = list(
      data.frame(RANDID = "R1", SCRNID = "S1"),
      data.frame(SCRNID = "S1", SUBJID = "001")
    ),
    studyid = "S1"
  )
  expect_identical(
    res,
    data.frame(STUDYID = "S1", USUBJID = "S1-001", SUBJID = "001", VAL = 1)
  )
})

test_that("standardize_sdtm_id validates USUBJID prefix and handles factor IDs", {
  expect_error(
    standardize_sdtm_id(data.frame(STUDYID = "STUDY01", USUBJID = "SITE01-001")),
    regexp = 'USUBJID must start with STUDYID followed by sep_usubjid (\'-\'). Invalid USUBJID value(s): "SITE01-001"',
    fixed = TRUE,
    class = "rsdtm_error_invalid_usubjid"
  )
  expect_error(
    standardize_sdtm_id(data.frame(STUDYID = "STUDY01", USUBJID = "001")),
    regexp = 'USUBJID must start with STUDYID followed by sep_usubjid (\'-\'). Invalid USUBJID value(s): "001"',
    fixed = TRUE,
    class = "rsdtm_error_invalid_usubjid"
  )
  expect_identical(
    standardize_sdtm_id(data.frame(STUDYID = factor("S1"), USUBJID = factor("S1-01"))),
    standardize_sdtm_id(data.frame(STUDYID = "S1", USUBJID = "S1-01"))
  )
  expect_identical(
    standardize_sdtm_id(data.frame(STUDYID = "S1", USUBJID = factor("S1-01"))),
    standardize_sdtm_id(data.frame(STUDYID = "S1", USUBJID = "S1-01"))
  )
})

test_that("standardize_sdtm_id handles 0-row data frames with character ID columns", {
  expected_empty <- data.frame(
    STUDYID = character(0),
    USUBJID = character(0),
    SUBJID = character(0)
  )
  expect_identical(
    standardize_sdtm_id(data.frame(SUBJID = character(0)), studyid = "S1"),
    expected_empty
  )
  expect_identical(
    standardize_sdtm_id(data.frame(STUDYID = character(0), SUBJID = character(0))),
    expected_empty
  )
  expect_identical(
    standardize_sdtm_id(data.frame(USUBJID = character(0)), studyid = "S1"),
    expected_empty
  )
})
