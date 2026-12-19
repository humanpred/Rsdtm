#' Signal a classed Rsdtm error
#'
#' @param message Character scalar error message (or character vector pasted
#'   together with no separator).
#' @param class Character vector of error class name(s).  `"error"` and
#'   `"condition"` are always appended.
#' @param call The call reported with the error.
#' @return Does not return; signals an error.
#' @noRd
stop_rsdtm <- function(message, class, call = sys.call(-1)) {
  if (missing(call)) {
    call <- sys.call(-1)
  }
  cond <- structure(
    class = c(class, "error", "condition"),
    list(message = paste0(message, collapse = ""), call = call)
  )
  stop(cond)
}

#' Coerce factor or all-NA logical vectors to character, leaving other types
#' unchanged
#'
#' @param x A vector to coerce when it is a factor or an all-NA logical vector.
#' @return A character vector for factor or all-NA logical input; otherwise `x`.
#' @noRd
coerce_factor_or_na_to_character <- function(x) {
  if (is.factor(x)) {
    as.character(x)
  } else if (is.logical(x) && all(is.na(x))) {
    rep(NA_character_, length(x))
  } else {
    x
  }
}
