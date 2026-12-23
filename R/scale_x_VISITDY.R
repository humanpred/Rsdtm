# Shift non-negative values down by one day to close the gap at day 0
VISITDY_transform <- function(x) {
  x <- as.numeric(x)
  ret <- x - (x >= 0)
  mask_inf <- is.infinite(x)
  if (any(mask_inf)) {
    ret[mask_inf] <- sign(x[mask_inf]) * .Machine$integer.max
  }
  ret
}

# Shift non-negative values up by one day to restore the gap at day 0
VISITDY_inverse <- function(x) {
  x <- as.numeric(x)
  x + (x >= 0)
}

# Generate breaks daily then weekly, then with other choices
VISITDY_breaks <- function(n=5, ...) {
  n_default <- n
  function(x, n=n_default) {
    x <- x[is.finite(x)]
    if (length(x) == 0) {
      return(numeric())
    }
    # Prefer daily then weekly then other options
    Q_choices <- c(1, 7, 2, 4, 3, 5)
    x_trans <- VISITDY_transform(x)
    rng <- range(x_trans)
    rng_int <- c(floor(rng[1]), ceiling(rng[2]))
    if (rng_int[2] - rng_int[1] < max(n, 2)) {
      ret <- seq(rng_int[1], rng_int[2], by=1)
    } else {
      ret <- labeling::extended(dmin=rng[1], dmax=rng[2], m=n, Q=Q_choices, ...)
      if (any(abs(ret - round(ret)) > 1e-8)) {
        u_ret <- sort(unique(ret))
        if (length(u_ret) >= 2) {
          step <- max(1, round(min(diff(u_ret))))
          ret <- seq(
            floor(rng[1] / step) * step,
            ceiling(rng[2] / step) * step,
            by=step
          )
        } else {
          ret <- unique(round(u_ret))
        }
      } else {
        ret <- round(ret)
      }
    }
    ret <- VISITDY_inverse(ret)
    if (rng[1] <= 0 && rng[2] >= 0) {
      # Ensure that day 1 (and day -1 when the range reaches it) is displayed
      ret <- sort(unique(c(1, ret)))
      if (rng[1] <= -1) {
        ret <- sort(unique(c(-1, ret)))
      }
    }
    ret
  }
}

# Show every day with a minor break
VISITDY_minor_breaks <- function(b, limits, n) {
  if (length(limits) < 2 || !all(is.finite(limits))) {
    return(numeric())
  }
  b <- b[!is.na(b)]
  setdiff(seq(floor(limits[1]), ceiling(limits[2]), by=1), b)
}

# Built when called, not when the package is installed, so the object comes
# from the installed version of scales.
make_VISITDY_trans <- function() {
  scales::trans_new(
    name="VISITDY",
    transform=VISITDY_transform,
    inverse=VISITDY_inverse,
    breaks=VISITDY_breaks(5),
    minor_breaks=VISITDY_minor_breaks
  )
}

#' A scale for ggplots with SDTM day (DY) numbering
#'
#' The scale will skip over 0, always show 1 (if it is in the range of the
#' data), provide breaks with preference toward week scales, and provide minor
#' breaks every day.
#'
#' @param ... Passed to \code{ggplot2::scale_x_continuous()}
#' @examples
#' \dontrun{
#' ggplot(data.frame(x=-7:14, y=-7:14), aes(x=x, y=y, label=x)) +
#'   scale_x_VISITDY() +
#'   geom_text()
#' }
#' @family Output support
#' @export
scale_x_VISITDY <- function(...) {
  if ("trans" %in% ...names()) {
    stop("Cannot set 'trans' (just use scale_x_continuous())")
  }
  ggplot2::scale_x_continuous(..., trans=make_VISITDY_trans())
}
