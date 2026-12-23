#' Detect the SDTM or ADaM domain of a dataset (possibly via filename)
#'
#' @param x The data
#' @param filename The filename associated with \code{x}, used only when the
#'   data do not identify the domain.  It may be omitted (or \code{NULL}) when
#'   the data are not from a file.
#' @param verbose Report domain detected and detection method?
#' @return A character scalar with the name of the domain
#' @section Errors:
#' The three errors \code{detect_domain()} raises itself have the class
#' \code{"rsdtm_error_detect_domain"} and one of these more specific classes
#' (input that is not a data frame raises base R's own error):
#' \describe{
#'   \item{\code{"rsdtm_error_multiple_domain_values"}}{The domain column has
#'   more than one value.}
#'   \item{\code{"rsdtm_error_conflicting_domain_columns"}}{More than one
#'   column could give the domain (\code{ADDOMAIN} and \code{RDOMAIN}
#'   without \code{DOMAIN}).}
#'   \item{\code{"rsdtm_error_no_domain"}}{Neither the data nor a filename
#'   identify the domain.}
#' }
#' @export
#' @family Domain detection
detect_domain <- function(x, filename=NULL, verbose=TRUE) {
  stopifnot(is.data.frame(x))
  if ("RELID" %in% names(x)) {
    return("RELREC")
  }
  ret <- make_sdtm_domain_from_domain(x)
  if (is.null(ret)) {
    ret <- make_sdtm_domain_from_filename(filename)
    if (verbose) {
      message("Detected domain ", ret, " from filename.")
    }
  } else if (verbose) {
    message("Detected domain ", ret, " from data.")
  }
  ret
}

#' Simplify a filename down to the SDTM list name that should be provided.
#' @param filenames The filenames to simplify.
#' @importFrom tools file_path_sans_ext
make_sdtm_domain_from_filename <- function(filenames = NULL) {
  if (is.null(filenames)) {
    stop_detect_domain("filenames may not be NULL.", class="rsdtm_error_no_domain")
  }
  if (!is.character(filenames) || length(filenames) != 1 || is.na(filenames) || !nzchar(filenames)) {
    stop_detect_domain("filenames must be a single non-NA, non-empty character string.", class="rsdtm_error_no_domain")
  }
  ret <- toupper(base::basename(tools::file_path_sans_ext(filenames)))
  if (!nzchar(ret)) {
    stop_detect_domain("filenames does not contain a valid domain name.", class="rsdtm_error_no_domain")
  }
  ret
}

#' Extract the domain from a dataset.
#' @param data The data with a DOMAIN column for extraction
make_sdtm_domain_from_domain <- function(data) {
  if (nrow(data) == 0) {
    # TODO: detect based on column names present
    return(NULL)
  }
  domain_column_name <- intersect(c("DOMAIN", "ADDOMAIN", "RDOMAIN"), names(data))
  if (length(domain_column_name) == 0) {
    return(NULL)
  } else if (length(domain_column_name) == 1) {
    # Proceed
  } else if (length(domain_column_name) > 1) {
    # Determine the right column for the domain
    if ("DOMAIN" %in% domain_column_name) {
      domain_column_name <- "DOMAIN"
    } else {
      stop_detect_domain(
        "Multiple columns that may define the domain are present (",
        paste(domain_column_name, collapse=", "),
        "); uncertain how to proceed.",
        class="rsdtm_error_conflicting_domain_columns"
      )
    }
  }
  ret <- unique(data[[domain_column_name]])
  if (length(ret) != 1) {
    stop_detect_domain(
      "More than one domain value cannot be present to make an SDTM name. ",
      domain_column_name,
      " values found are: ",
      paste(ret, collapse = ", "),
      class="rsdtm_error_multiple_domain_values"
    )
  }
  if (domain_column_name %in% "RDOMAIN") {
    # Handle supplementary datasets
    ret <- paste0("SUPP", ret)
  }
  ret
}

#' Signal a classed error from domain detection
#'
#' @param ... Pasted together (with no separator) as the error message
#' @param class The class for the specific reason of the error; the class
#'   `"rsdtm_error_detect_domain"` is always added after it.
#' @param call The call reported with the error
#' @return Does not return; signals an error
#' @noRd
stop_detect_domain <- function(..., class, call=sys.call(-1)) {
  if (missing(call)) {
    call <- sys.call(-1)
  }
  stop_rsdtm(
    message=paste0(...),
    class=c(class, "rsdtm_error_detect_domain"),
    call=call
  )
}
