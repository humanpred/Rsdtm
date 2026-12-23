#' Generate actual times from dates and times
#'
#' @param x An SDTM data set
#' @param ref_col The character name of the column to use as a reference time
#'   point.
#' @param dtc_col_pattern The regex to use to select columns to use for actual
#'   time generation.  The regex will also be used to modify the name.
#' @param units The units to report the actual time in (passed to
#'   \code{as.numeric()} for a \code{difftime}, for example \code{"hours"},
#'   \code{"mins"}, or \code{"days"}).
#' @param tz The time zone used to read date-times without a UTC offset (UTC
#'   if \code{is.null(tz)}).  Use the same \code{tz} as in
#'   \code{sdtm_first_dose()} when its result is the reference column.  A
#'   column that is already a date-time keeps its own instants.
#' @param ... Passed to methods.
#' @return \code{x} with new columns matching \code{dtc_col_pattern} named
#'   \code{gsub(pattern=dtc_col_pattern, replacement=paste0("actual_", units),
#'   names(x))} The new columns will have the actual time in numerical values
#'   matching the \code{units}.
#' @details Character values are read as date-times before the difference is
#'   taken.  Only values with a complete date and a time to at least the minute
#'   are used; blank, missing, date-only, and partial values (and Date columns)
#'   give \code{NA} rather than a made-up time.  A value without a UTC offset
#'   is read as a local time in \code{tz}; a local time that does not exist
#'   there (the hour skipped when clocks move forward) is \code{NA} with a
#'   warning, and an ambiguous local time (the hour repeated when clocks move
#'   back) emits a warning.
#' @family Date management and conversion
#' @export
sdtm_time_actual <- function(x, ...) {
  UseMethod("sdtm_time_actual")
}

#' @rdname sdtm_time_actual
#' @export
sdtm_time_actual.list <- function(x, ...) {
  lapply(X=x,
         FUN=sdtm_time_actual,
         ...)
}

#' @rdname sdtm_time_actual
#' @export
sdtm_time_actual.data.frame <- function(x, ref_col="DTC_first_dose", dtc_col_pattern="DTC$", units="hours", tz=NULL, ...) {
  if (!(ref_col %in% names(x))) {
    stop("`ref_col` (", ref_col, ") is not a column in `x`")
  }
  if (is.null(tz)) {
    tz <- "UTC"
  }
  time_ref <- dtc_complete_to_datetime(x[[ref_col]], tz=tz)
  dtc_cols <- grep(pattern=dtc_col_pattern, x=names(x), value=TRUE)
  for (current_name in dtc_cols) {
    new_name <- gsub(pattern=dtc_col_pattern, replacement=paste0("actual_", units), x=current_name)
    time_current <- dtc_complete_to_datetime(x[[current_name]], tz=tz)
    x[[new_name]] <- as.numeric(difftime(time1=time_current, time2=time_ref), units=units)
  }
  x
}
