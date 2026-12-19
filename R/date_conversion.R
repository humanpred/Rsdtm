#' Convert the character representation of the date in an original SDTM dataset
#' to a POSIXct object.
#'
#' @param x The data to convert
#' @param date_col_pattern A regex to search column names for dates to convert.
#' @param truncated Passed to `lubridate::ymd_hms()` or `lubridate::ymd()`; the
#'   `truncated` argument is always considered relative to `ymd_hms` formatting,
#'   so it is used as `truncated - 3` for dates.
#' @param ... Additional arguments passed to `lubridate::ymd_hms()` or
#'   `lubridate::ymd()`
#' @return The data with the date converted.  A vector (or column) whose
#'   values are all complete dates (\code{YYYY-MM-DD}), blank, or missing is
#'   returned as a Date vector, so an all-blank column gives a Date vector of
#'   \code{NA}.  Any other vector is returned as POSIXct (in UTC unless \code{tz} is
#'   given in \code{...}), and the parts of a value that are missing are filled in
#'   with their lowest value: a partial date such as \code{"2020-04"} becomes
#'   midnight on the first day of the month, an hour-only time such as
#'   \code{"2020-04-02T03"} becomes 03:00:00, and the unknown time written by
#'   \code{generate_dtc()} (\code{"2020-04-02TUN:UN:UN"}) becomes midnight.  Values that
#'   cannot be read become \code{NA} with a warning from lubridate.
#' @family Date management and conversion
#' @export
sdtm_dtc_to_datetime <- function(x, ...) {
  UseMethod("sdtm_dtc_to_datetime")
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.list <- function(x, ...) {
  lapply(X=x, FUN=sdtm_dtc_to_datetime, ...)
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.Date <- function(x, ...) {
  x
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.POSIXt <- function(x, ...) {
  x
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.factor <- function(x, ...) {
  sdtm_dtc_to_datetime(as.character(x), ...)
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.logical <- function(x, ...) {
  if (!all(is.na(x))) {
    stop("`x` must be all NA when logical")
  }
  sdtm_dtc_to_datetime(rep(NA_character_, length(x)), ...)
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.character <- function(x, truncated=5, ...) {
  # Treat empty strings as NA
  x_current <- x
  x_current[x_current %in% ""] <- NA_character_

  # Detect columns that only contain dates and load them as dates rather than
  # datetimes
  is_date <-
    grepl(
      x = x_current,
      pattern = paste0("^", pattern_ISO8601_calendar_date(), "$")
    )
  if (all(is.na(x_current) | is_date)) {
    # If it is a date
    x <- lubridate::ymd(x_current, truncated=max(truncated - 3, 0), ...)
  } else {
    # Otherwise try to consider it a datetime
    x <- lubridate::ymd_hms(x_current, truncated=truncated, ...)
  }
  x
}

#' @rdname sdtm_dtc_to_datetime
#' @export
sdtm_dtc_to_datetime.data.frame <- function(x, date_col_pattern="DTC$", ...) {
  date_col_names <- grep(names(x), pattern=date_col_pattern, value=TRUE)
  for (current_name in date_col_names) {
    x[[current_name]] <- sdtm_dtc_to_datetime(x[[current_name]], ...)
  }
  x
}

#' Convert dates and times to SDTM-formatted ISO8601 datetime values
#'
#' @details When times are not zero-padded (for example, "5:12" instead of
#'   "05:12"), the probability that they are from a 12-hour clock instead of a
#'   24-hour clock is increased.  To minimize the impact of this, when the
#'   length of a time character string (for a row with `NA` `datetime`) is 4 or
#'   7 characters, padded times less than the `early_hour` will trigger an error
#'   under the assumption that generally activities are not happening in the
#'   middle of the night.  If the times are known to be accurate, setting
#'   `assume_24_hr_time=TRUE` will prevent the error and simply pad the strings
#'   with zeros.
#'
#'   If a non-NA value is given for `datetime`, then values in `date` and `time`
#'   will be ignored.
#'
#' @param datetime A combined date/time representation (either an
#'   ISO8601-formatted character string or a POSIXt object).
#' @param date The date (either an ISO8601-formatted character string, a Date
#'   object, or a POSIXt object).
#' @param time The time (an ISO8601-formatted character string)
#' @param early_hour An hour of the day that would suggest times that are not
#'   zero padded are from a 12-hour clock instead of a 24-hour clock.  (See
#'   Details)
#' @param assume_24_hr_time Assume that times of day are from a 24-hour clock
#'   even if the hour is an `early_hour`.  (See Details)
#' @return An SDTM-formatted ISO8601 date-time with "UN:UN:UN" if the time is
#'   `NA`.  If all inputs are `NA`, then the output is also `NA`.
#' @export
#' @family Date management and conversion
#' @importFrom dplyr case_when
#' @importFrom lubridate format_ISO8601
generate_dtc <- function(datetime=NULL, date=NULL, time=NULL, early_hour="05", assume_24_hr_time=FALSE) {
  # Check that valid input arguments are given.
  if (is.null(datetime) & is.null(date)) {
    stop("At least one of `datetime` or `date` must be given.")
  } else if (is.null(datetime)) {
    datetime <- rep(NA_character_, length(date))
  } else if (is.null(date)) {
    date <- rep(NA_character_, length(datetime))
  }
  if (is.null(time)) {
    time <- rep(NA_character_, length(date))
  }
  if (length(datetime) != length(date)) {
    stop("`datetime` and `date` must be the same length.")
  } else if (length(time) != length(date)) {
    stop("`date` and `time` must be the same length")
  }
  # Convert factors and all-NA logical vectors to character before formatting
  datetime <- coerce_factor_or_na_to_character(datetime)
  date <- coerce_factor_or_na_to_character(date)
  time <- coerce_factor_or_na_to_character(time)
  # Convert non-character objects to character
  if (!is.character(datetime)) {
    datetime <- lubridate::format_ISO8601(datetime, precision="ymdhms")
  }
  if (!is.character(date)) {
    date <- lubridate::format_ISO8601(date, precision="ymd")
  }
  # Convert times that are not zero-padded to be zero-padded on rows where time is used
  mask_pad <- is.na(datetime) & (nchar(time) %in% c(4, 7))
  if (any(mask_pad)) {
    time[mask_pad] <- paste0("0", time[mask_pad])
    if (!assume_24_hr_time) {
      # Check that padded times are not too early in the morning, which may
      # indicate a 12-hour clock rather than a 24-hour clock.
      hour <- substr(time[mask_pad], 1, 2)
      if (any(!is.na(hour) & hour < early_hour)) {
        stop(
          "Some times appear to be very early in the morning (before ", early_hour,
          " hours), please confirm that these times come from a 24-hour clock.  ",
          "If they do, set `assume_24_hr_time=TRUE`."
        )
      }
    }
  }
  ret <-
    dplyr::case_when(
      !is.na(datetime)~datetime,
      !is.na(date) & !is.na(time)~paste0(date, "T", time),
      !is.na(date) & is.na(time)~paste0(date, "TUN:UN:UN"),
      TRUE~NA_character_
    )
  # Check that the output looks like an SDTM-formatted ISO8601 date
  pattern_sdtm_iso8601 <-
    paste0(
      "^",
      "(19[0-9][0-9]|20[0-9][0-9])", # yyyy requiring it to be 19xx or 20xx
      "-",
      "(0[1-9]|1[0-2])", # mm part requiring it to be 01 to 12
      "-",
      "(0[1-9]|[12][0-9]|3[0-1])", # dd part requiring it to be 01 to 31
      "T",
      "(UN|[01][0-9]|2[0-3])", # hh part requiring it to be "UN" or 00 to 23
      ":",
      "(UN|[0-5][0-9])", # mm part requiring it to be "UN" or 00 to 59
      "(:(UN|[0-5][0-9]))?", # optional ss part requiring it to be "UN" or 00 to 59
      "$"
    )
  matches <- is.na(ret) | grepl(x=ret, pattern=pattern_sdtm_iso8601)
  if (!all(matches)) {
    stop(
      "Some output does not appear to be an ISO8601 datetime formatted with SDTM unknowns: ",
      paste(ret[!matches], collapse=", ")
    )
  }
  ret
}

#' Reformat any date format (ISO8601 character string, POSIXt, or Date) to be a
#' Date object
#'
#' All values must be converted (without additional NA values created).  For
#' character strings, the year-month-day part is required to be in ISO 8601
#' format, but the (ignored) time format only requires separation by a
#' \code{"T"}.
#'
#' @param x An ISO8601 formatted character string, POSIXt object, or Date object
#' @return A Date object.  For a POSIXt object, the date is the one in the
#'   object's own time zone.
#' @examples
#' dateany_to_date("2022-01-02")
#' dateany_to_date("2022-01-02T03:04") # the time part is automatically dropped
#' dateany_to_date(as.Date("2022-01-02"))
#' dateany_to_date(as.POSIXct("2022-01-02T03:04")) # the time part is still gone
#' @export
#' @family Date management and conversion
dateany_to_date <- function(x) {
  if (is.character(x)) {
    pattern_date <- "^(158[3-9]|159[0-9]|1[6-9][0-9]{2}|[2-9][0-9]{3})-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])(?:T.*)?$"
    pattern_date_match <- grepl(x = x, pattern = pattern_date) | is.na(x)
    if (!all(pattern_date_match)) {
      date_mismatch <- unique(x[!pattern_date_match])
      stop("Not all input strings match date formats: ", paste("'", date_mismatch, "'", collapse = ", ", sep = ""))
    }
    ret <- base::as.Date(x = substr(x, 1, 10), tryFormats = "%Y-%m-%d")
  } else if (is.POSIXt(x)) {
    # format() gives the date in the value's own time zone; as.Date() on a
    # POSIXct would give the date in UTC.
    ret <- as.Date(format(x, "%Y-%m-%d"))
  } else if (inherits(x, "Date")) {
    ret <- x
  } else {
    stop("Invalid input class: ", paste(class(x), collapse = ", "))
  }
  na_match <- is.na(ret) == is.na(x)
  if (!all(na_match)) {
    new_na <- unique(x[!na_match])
    stop("NAs introduced in date conversion: ", paste("'", new_na, "'", collapse = ", ", sep = ""))
  }
  ret
}

#' Calculate an SDTM --DY value from a date and a reference date
#'
#' @details \code{dates} and \code{refdt} is passed through
#'   \code{dateany_to_date()} to ensure that they are R Date class objects.
#'
#' @param dates The dates for calculation
#' @param refdt The dates for reference
#' @return An integer vector with days since the reference date according to
#'   SDTM calculation rules:  If \code{dates < refdt}, the difference in days;
#'   if \code{dates >= refdt}, the difference in days plus one.
#' @examples
#' make_dy(c("2022-01-02", "2022-01-03", "2022-01-04"), "2022-01-03")
#' @export
#' @family Date management and conversion
make_dy <- function(dates, refdt) {
  stopifnot(length(refdt) %in% c(1, length(dates)))
  dates <- dateany_to_date(dates)
  refdt <- dateany_to_date(refdt)
  ady_raw <- as.integer(dates) - as.integer(refdt)
  ady_raw + (ady_raw >= 0L)
}

#' Coerce factor or all-NA logical vectors to character, leaving other types
#' unchanged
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

#' Convert --DTC values to POSIXct, keeping only complete date-times
#'
#' A value is complete when it has a full calendar date and a time to at least
#' the minute (seconds, fractional seconds, and a UTC offset are optional).
#' Leading and trailing white space is removed first.  Blank, missing,
#' date-only, and partial values give `NA`, never a time made up from the
#' missing parts.
#'
#' @param x A character vector (or factor) of ISO 8601 values, a Date vector
#'   (no time of day, so all `NA`), or a POSIXt vector (returned as POSIXct).
#' @param tz The time zone for values without a UTC offset.
#' @return A POSIXct vector the length of `x`
#' @keywords Internal
#' @noRd
dtc_complete_to_datetime <- function(x, tz = "UTC") {
  if (inherits(x, "POSIXt")) {
    return(as.POSIXct(x))
  }
  if (inherits(x, "Date")) {
    x <- format(x, "%Y-%m-%d")
  } else {
    x <- coerce_factor_or_na_to_character(x)
  }
  if (!is.character(x)) {
    stop("Invalid input class: ", paste(class(x), collapse = ", "))
  }
  x <- trimws(x)
  ret <- rep(NA_real_, length(x))
  complete <- is_ISO8601_calendar_datetime(x, truncated = 1)
  if (any(complete)) {
    ret[complete] <- dtc_complete_to_seconds(x[complete], tz = tz)
  }
  as.POSIXct(ret, origin = "1970-01-01", tz = tz)
}

#' Seconds since 1970-01-01 UTC for complete ISO 8601 calendar date-times
#'
#' Each value is split into its local date-time and its UTC offset and read
#' with one explicit format.  (`lubridate::ymd_hms()` guesses the format from
#' the whole vector, so the same value can lose its fraction or fail to parse
#' depending on the other values, and it cannot read "hh:mm" followed by an
#' offset or a comma as the decimal sign.)
#'
#' @param x Character values for which
#'   `is_ISO8601_calendar_datetime(x, truncated = 1)` is `TRUE`
#' @inheritParams dtc_complete_to_datetime
#' @return A numeric vector; `NA` with a warning for a local time that does
#'   not exist in `tz` (the hour skipped when clocks move forward)
#' @keywords Internal
#' @noRd
dtc_complete_to_seconds <- function(x, tz) {
  pattern_parts <-
    paste0(
      "^([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2})", # date, hour, minute
      "(?::([0-9]{2})(?:[.,]([0-9]+))?)?", # second and fraction
      "(Z|[+-][0-9]{2}(?::[0-9]{2})?)?$" # UTC offset
    )
  part_minute <- sub(pattern_parts, "\\1", x, perl = TRUE)
  part_second <- sub(pattern_parts, "\\2", x, perl = TRUE)
  part_fraction <- sub(pattern_parts, "\\3", x, perl = TRUE)
  part_offset <- sub(pattern_parts, "\\4", x, perl = TRUE)
  part_second[part_second %in% ""] <- "00"
  whole_text <- paste0(part_minute, ":", part_second)
  fraction_seconds <- rep(0, length(x))
  has_fraction <- !(part_fraction %in% "")
  if (any(has_fraction)) {
    fraction_seconds[has_fraction] <- as.numeric(paste0("0.", part_fraction[has_fraction]))
  }
  format_whole <- "%Y-%m-%dT%H:%M:%S"
  has_offset <- !(part_offset %in% "")
  ret <- rep(NA_real_, length(x))
  if (any(!has_offset)) {
    parsed_whole <- lubridate::fast_strptime(whole_text[!has_offset], format = format_whole, tz = tz, lt = FALSE)
    # A local time that does not exist in tz is NA on some platforms and moved
    # by the skipped hour on others; it does not format back to itself.
    round_trip <- format(parsed_whole, "%Y-%m-%dT%H:%M", tz = tz)
    exists_local <- !is.na(round_trip) & round_trip == part_minute[!has_offset]
    local_seconds <- rep(NA_real_, sum(!has_offset))
    if (any(exists_local)) {
      parsed_valid <- parsed_whole[exists_local]
      local_seconds[exists_local] <- as.numeric(parsed_valid) + fraction_seconds[!has_offset][exists_local]
      minute_valid <- part_minute[!has_offset][exists_local]
      ambiguous_valid <- rep(FALSE, length(parsed_valid))
      for (shift_sec in c(-3600, -1800, 1800, 3600)) {
        shifted_text <- format(parsed_valid + shift_sec, "%Y-%m-%dT%H:%M", tz = tz)
        ambiguous_valid <- ambiguous_valid | (!is.na(shifted_text) & shifted_text == minute_valid)
      }
      if (any(ambiguous_valid)) {
        warning(
          "Some date-times are ambiguous in the time zone ", tz,
          " (for example the hour repeated when clocks move back): ",
          paste0('"', unique(x[!has_offset][exists_local][ambiguous_valid]), '"', collapse = ", ")
        )
      }
    }
    ret[!has_offset] <- local_seconds
  }
  if (any(has_offset)) {
    offset <- part_offset[has_offset]
    offset_sign <- rep(1, length(offset))
    offset_sign[startsWith(offset, "-")] <- -1
    offset_hour <- rep(0, length(offset))
    mask_non_z <- !(offset %in% "Z")
    if (any(mask_non_z)) {
      offset_hour[mask_non_z] <- as.numeric(substr(offset[mask_non_z], 2, 3))
    }
    offset_minute <- rep(0, length(offset))
    mask_offset_min <- nchar(offset) == 6
    if (any(mask_offset_min)) {
      offset_minute[mask_offset_min] <- as.numeric(substr(offset[mask_offset_min], 5, 6))
    }
    offset_seconds <- offset_sign * (offset_hour * 3600 + offset_minute * 60)
    # The local time is read as if it were UTC, then the offset is removed
    parsed_utc <- lubridate::fast_strptime(whole_text[has_offset], format = format_whole, tz = "UTC", lt = FALSE)
    ret[has_offset] <- as.numeric(parsed_utc) + fraction_seconds[has_offset] - offset_seconds
  }
  if (any(is.na(ret))) {
    warning(
      "Some date-times do not exist in the time zone ", tz,
      " (for example the hour skipped when clocks move forward) and are NA: ",
      paste0('"', unique(x[is.na(ret)]), '"', collapse = ", ")
    )
  }
  ret
}

#' The earliest complete --DTC date-time, or `NA` when it cannot be known
#'
#' Blank (including white-space-only) and missing values are ignored.  When a
#' non-blank value is not a complete date-time (see
#' `dtc_complete_to_datetime()`) and its known date part is on or before the
#' date of the earliest complete value, the earliest time is unknown, so the
#' result is `NA`.  Text with no leading date at all (such as "UNK") says
#' nothing about when the dose was given, so it also makes the result `NA`.
#'
#' @inheritParams dtc_complete_to_datetime
#' @return A POSIXct scalar
#' @keywords Internal
#' @noRd
dtc_first_datetime <- function(x, tz = "UTC") {
  if (inherits(x, "Date")) {
    x <- format(x, "%Y-%m-%d")
  } else {
    x <- coerce_factor_or_na_to_character(x)
  }
  times <- dtc_complete_to_datetime(x, tz = tz)
  if (all(is.na(times))) {
    return(times[NA_integer_])
  }
  idx_first <- which.min(times)
  if (is.character(x)) {
    x <- trimws(x)
    incomplete <- is.na(times) & !is.na(x) & !(x %in% "")
    if (any(incomplete)) {
      # The leading year, year-month, or year-month-day
      date_match <- regexpr("^[0-9]{4}(-[0-9]{2}(-[0-9]{2})?)?", x[incomplete])
      if (any(date_match < 0)) {
        # Text without a date (such as "UNK") could be the earliest dose
        return(times[NA_integer_])
      }
      incomplete_date <- substr(x[incomplete], 1, attr(date_match, "match.length"))
      if (!all(dtc_is_valid_partial_date(incomplete_date))) {
        return(times[NA_integer_])
      }
      # The date as written, so a value with a UTC offset keeps its own date
      first_date <- substr(x[idx_first], 1, 10)
      if (!all(dtc_date_part_after(incomplete_date, first_date))) {
        return(times[NA_integer_])
      }
    }
  }
  times[idx_first]
}

#' Check whether partial calendar dates ("YYYY", "YYYY-MM", or "YYYY-MM-DD")
#' represent valid calendar dates
#' @noRd
dtc_is_valid_partial_date <- function(date) {
  n <- nchar(date)
  full <- date
  full[n == 4L] <- paste0(date[n == 4L], "-01-01")
  full[n == 7L] <- paste0(date[n == 7L], "-01")
  (n %in% c(4L, 7L, 10L)) & !is.na(base::as.Date(full, format = "%Y-%m-%d"))
}

#' Is a (possibly partial) date certainly after a complete date?
#'
#' Year, month, and day are compared as numbers, so the result does not depend
#' on the session's collation.  A partial date is after `first_date` only when
#' its known parts show it: `"2015-05"` is after `"2015-04-13"`, but
#' `"2015-04"` may be the same day, so it is not.
#'
#' @param date A character vector of `"YYYY"`, `"YYYY-MM"`, or `"YYYY-MM-DD"`
#' @param first_date A complete date, `"YYYY-MM-DD"`
#' @return A logical vector the length of `date`
#' @keywords Internal
#' @noRd
dtc_date_part_after <- function(date, first_date) {
  year <- as.integer(substr(date, 1, 4))
  month <- dtc_date_number(date, 6)
  day <- dtc_date_number(date, 9)
  first_year <- as.integer(substr(first_date, 1, 4))
  first_month <- as.integer(substr(first_date, 6, 7))
  first_day <- as.integer(substr(first_date, 9, 10))
  later_day <- !is.na(day) & day > first_day
  later_month <- !is.na(month) & (month > first_month | (month == first_month & later_day))
  year > first_year | (year == first_year & later_month)
}

#' The two-digit number starting at `start` in a partial date, `NA` when the
#' date is too short to have it
#' @noRd
dtc_date_number <- function(x, start) {
  ret <- rep(NA_integer_, length(x))
  has_part <- !is.na(x) & nchar(x) >= start + 1L
  if (any(has_part)) {
    ret[has_part] <- as.integer(substr(x[has_part], start, start + 1L))
  }
  ret
}
