test_that("VISITDY_transform and VISITDY_inverse", {
  expect_equal(
    VISITDY_transform(c(-1:1, -Inf, Inf, NA)),
    c(-1L, -1L, 0L, -.Machine$integer.max, .Machine$integer.max, NA_integer_)
  )
  expect_equal(
    VISITDY_inverse(c(-1:1, -Inf, Inf, NA)),
    c(-1L, 1L, 2L, -Inf, Inf, NA_integer_)
  )
  # Preserve fractions and return numeric for NA and empty inputs
  expect_identical(VISITDY_transform(NA_real_), NA_real_)
  expect_identical(VISITDY_transform(numeric(0)), numeric(0))
  expect_identical(VISITDY_inverse(NA_real_), NA_real_)
  expect_identical(VISITDY_inverse(numeric(0)), numeric(0))
  expect_identical(VISITDY_transform(1.5), 0.5)
  expect_equal(VISITDY_transform(c(1.2, 1.5, 1.8)), c(0.2, 0.5, 0.8))
  expect_identical(VISITDY_transform(VISITDY_inverse(-0.5)), -0.5)
})

test_that("VISITDY_breaks", {
  expect_identical(
    VISITDY_breaks(5)(-5:5),
    c(-4, -2, -1, 1, 3, 5)
  )
  expect_identical(
    VISITDY_breaks(5)(-100:100),
    c(-100, -50, -1, 1, 51, 101)
  )
  expect_identical(
    VISITDY_breaks()(1:2),
    c(1, 2)
  )
  expect_identical(
    VISITDY_breaks()(c(1, 3)),
    c(1, 2, 3)
  )
  expect_identical(
    VISITDY_breaks()(c(-3, -1)),
    c(-3, -2, -1)
  )
  expect_identical(
    VISITDY_breaks()(c(0, 1)),
    c(-1, 1)
  )
  expect_identical(
    VISITDY_breaks()(-7:14),
    c(-7, -1, 1, 8, 15)
  )
  expect_identical(
    VISITDY_breaks()(1:14),
    c(1, 4, 7, 10, 13)
  )
  expect_identical(
    VISITDY_breaks()(1:29),
    c(1, 8, 15, 22, 29)
  )
})

test_that("VISITDY_minor_breaks", {
  expect_equal(
    VISITDY_minor_breaks(b=c(-100, -50, -1, 0, 1, 50, 100), limits=c(-110, 110), n=3),
    setdiff(seq(-110, 110, by=1), c(-100, -50, -1, 0, 1, 50, 100))
  )
  expect_identical(VISITDY_minor_breaks(numeric(), c(NA_real_, NA_real_), 5), numeric(0))
  expect_identical(VISITDY_minor_breaks(numeric(), c(-Inf, Inf), 5), numeric(0))
})

test_that("scale_x_VISITDY renders valid breaks and handles all-NA data", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off(), add = TRUE)

  p <- ggplot2::ggplot(data.frame(x = 1:29, y = 1:29), ggplot2::aes(x = x, y = y)) +
    ggplot2::geom_point() +
    scale_x_VISITDY()
  built <- ggplot2::ggplot_build(p)
  panel <- built$layout$panel_params[[1]]
  breaks <- panel$x$get_breaks()
  breaks <- breaks[!is.na(breaks)]
  labels <- panel$x$get_labels()
  labels <- labels[!is.na(labels)]
  expect_true("1" %in% labels)
  expect_false("0" %in% labels)
  expect_false(any(duplicated(breaks)))

  p_span <- ggplot2::ggplot(data.frame(x = -7:14, y = -7:14), ggplot2::aes(x = x, y = y)) +
    ggplot2::geom_point() +
    scale_x_VISITDY()
  built_span <- ggplot2::ggplot_build(p_span)
  panel_span <- built_span$layout$panel_params[[1]]
  breaks_span <- panel_span$x$get_breaks()
  breaks_span <- breaks_span[!is.na(breaks_span)]
  labels_span <- panel_span$x$get_labels()
  labels_span <- labels_span[!is.na(labels_span)]
  expect_true("1" %in% labels_span)
  expect_false("0" %in% labels_span)
  expect_false(any(duplicated(breaks_span)))

  p_na <- ggplot2::ggplot(data.frame(x = NA_real_, y = 1), ggplot2::aes(x = x, y = y)) +
    ggplot2::geom_point() +
    scale_x_VISITDY()
  expect_s3_class(suppressWarnings(ggplot2::ggplotGrob(p_na)), "grob")
})

test_that("scale_x_VISITDY", {
  expect_equal(scale_x_VISITDY()$get_transformation()$name, "VISITDY")
  expect_equal(scale_x_VISITDY(name = "Day")$name, "Day")
  expect_error(
    scale_x_VISITDY(trans = "A"),
    regexp = "Cannot set 'trans' (just use scale_x_continuous())",
    fixed = TRUE
  )
})
