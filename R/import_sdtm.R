#' Import an SDTM or ADaM file or directory of files
#'
#' @param path The path to the directory or file.
#' @param extension_choice What file extension(s) should be searched for within
#'   the directory?  If a domain exists with more than one extension, the first
#'   extension in \code{extension_choice} with a usable file will be used, and a
#'   warning will be given for subsequent files.
#' @param ignore_case Passed to \code{list.files} when loading a directory.
#' @param auto_supp Automatically combine --SUPP data with the main SDTM domain
#'   and remove the --SUPP data from the returned list of data.frames.
#' @param auto_dtc Automatically convert --DTC columns to date/times?
#' @param ... Arguments passed to \code{rio::import}
#' @return For \code{import_sdtm()} and \code{import_sdtm_dir()}, a named list
#'   of data.frames (including when a single file is given in \code{path}); the
#'   names of the list are the detected SDTM domain names.  For
#'   \code{import_sdtm_file()}, a data.frame (when
#'   \code{return_type = "data.frame"}, the default) or a single-element named
#'   list (when \code{return_type = "list"}).
#' @details It is an error to import the same filename base (filename without
#'   path or extension) more than once.  That can happen by loading more than
#'   one file with the same name from different directories or multiple versions
#'   of the same file.
#' @export
#' @family Data import
import_sdtm <- function(path,
                        extension_choice = c(".sas7bdat", ".xpt"),
                        ignore_case = TRUE,
                        auto_supp = FALSE,
                        auto_dtc = FALSE,
                        ...) {
  stopifnot(
    is.character(path),
    all(!is.na(path))
  )
  mask_dir <- dir.exists(path)
  mask_file <- file.exists(path) & !mask_dir
  mask_none <- !(mask_dir | mask_file)
  if (any(mask_none)) {
    stop(
      "The following were not found as directories or files: ",
      paste0('"', path[mask_none], '"', collapse = ", ")
    )
  }
  ret <- list()
  for (dir_idx in which(mask_dir)) {
    tmp_ret <- import_sdtm_dir(
      path = path[dir_idx],
      extension_choice = extension_choice,
      ignore_case = ignore_case,
      ...
    )
    ret <- append_no_duplicate_names(ret, tmp_ret, method=stop)
  }
  for (file_idx in which(mask_file)) {
    tmp_ret <- import_sdtm_file(
      path = path[file_idx],
      return_type = "list",
      ...
    )
    ret <- append_no_duplicate_names(ret, tmp_ret, method=stop)
  }

  if (auto_supp && !is.null(names(ret))) {
    supp_domains <- names(ret)[startsWith(names(ret), "SUPP")]
    for (current_supp in supp_domains) {
      current_domain <- gsub(x = current_supp, pattern = "^SUPP", replacement = "")
      if (!(current_domain %in% names(ret))) {
        stop("Domain ", current_domain, " was not found when trying to auto-combine --SUPP data with ", current_supp)
      }
      ret[[current_domain]] <- metatools::combine_supp(ret[[current_domain]], supp = ret[[current_supp]])
      ret[[current_supp]] <- NULL
    }
  }

  if (auto_dtc) {
    ret <- sdtm_dtc_to_datetime(ret)
  }
  ret
}

#' @describeIn import_sdtm Load a directory of SDTM files.
#' @param ignore_filename A vector of filenames not to load (case sensitive,
#'   filename only excluding directory name)
#' @export
import_sdtm_dir <- function(path,
                            extension_choice = c(".sas7bdat", ".xpt"),
                            ignore_case = TRUE,
                            ignore_filename=c(),
                            ...) {
  stopifnot(length(path) == 1, all(!is.na(path)))
  ret <- list()
  for (current_ext in extension_choice) {
    current_ext_pattern <-
      gsub(".", "\\.", current_ext, fixed = TRUE)
    current_ext_pattern <- paste0(current_ext_pattern, "$")
    current_files <-
      list.files(
        path = path,
        pattern = current_ext_pattern,
        full.names = TRUE,
        include.dirs = FALSE,
        ignore.case = ignore_case
      )
    mask_ignored_filenames <- basename(current_files) %in% ignore_filename
    if (any(mask_ignored_filenames)) {
      warning("Not loading the following file(s) as specified in `ignore_filename`: ",
              paste(current_files[mask_ignored_filenames], collapse="; "))
      current_files <- current_files[!mask_ignored_filenames]
    }
    ext_ret <- list()
    for (current_file in current_files) {
      tmp_ret <- import_sdtm_file(
        path = current_file,
        return_type = "list",
        ...
      )
      ext_ret <- append_no_duplicate_names(ext_ret, tmp_ret, method=stop)
    }
    if (length(ext_ret) > 0) {
      ret <- append_no_duplicate_names(ret, ext_ret, method=warning)
    }
  }
  ret
}

#' @describeIn import_sdtm Load a single SDTM file.
#' @param return_type When loading a single file with \code{import_sdtm_file()},
#'   what type of output should be provided (\code{"data.frame"} or
#'   \code{"list"})?
#' @importFrom rio import
#' @export
import_sdtm_file <- function(path,
                             return_type = c("data.frame", "list"),
                             ...) {
  return_type <- match.arg(return_type)
  ret <- rio::import(file = path, ...)
  if (return_type == "list") {
    ret <- stats::setNames(
      object = list(ret),
      nm = detect_domain(ret, path)
    )
  }
  ret
}

#' Add elements to a vector, only if names are not duplicated in \code{x} and
#' \code{values}
#' @param x,values,after See \code{base::append}
#' @param ignore_blank Ignore blank names? (Blank names \code{""} occur when an
#'   unnamed vector is appended to a named vector.)
#' @param method Function to notify the user if a duplicate is provided?  It is
#'   called with a message indicating the name of the duplicate. Typically this
#'   will be \code{stop} or \code{warning}.
#' @return See \code{base::append}
append_no_duplicate_names <- function(x, values, after = length(x), ignore_blank = TRUE, method = stop) {
  if (!(is.null(names(x)) ||
        is.null(names(values)))) {
    names_x <- names(x)
    names_values <- names(values)
    if (ignore_blank) {
      names_x <- setdiff(names_x, "")
      names_values <- setdiff(names_values, "")
    }
    name_overlap <- intersect(names_x, names_values)
    if (length(name_overlap)) {
      method(
        "The following names are duplicated: ",
        paste(name_overlap, collapse = ", ")
      )
      values <- values[!(names(values) %in% name_overlap)]
    }
  }
  if (is.null(x)) {
    values
  } else {
    append(x = x, values = values, after = after)
  }
}
