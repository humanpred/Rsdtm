#' Simplify the names of an SDTM data.frame to remove the DOMAIN from name
#' prefixes.
#' @param x A data.frame of SDTM data from a single domain.
#' @return \code{x} with the DOMAIN removed from names.
#' @details WARNING: Currently, this is implemented by looking at the domain and
#'   stripping those characters from the beginning of any column names.  If
#'   there are column names that incidentally start with the same two
#'   characters, the initial two characters will be removed in error (please
#'   report that as a bug).
#' @export
#' @importFrom dplyr rename_all
simplify_sdtm_names <- function(x) {
  if (!("DOMAIN" %in% names(x)) || nrow(x) == 0) {
    return(x)
  }
  if (any(is.na(x$DOMAIN))) {
    stop(
      structure(
        class=c("rsdtm_error_simplify_sdtm_names", "error", "condition"),
        list(
          message="DOMAIN must not contain NA values.",
          call=sys.call()
        )
      )
    )
  }
  domains <- unique(as.character(x$DOMAIN))
  if (length(domains) != 1) {
    stop(
      structure(
        class=c("rsdtm_error_simplify_sdtm_names", "error", "condition"),
        list(
          message=paste0(
            "x must contain a single DOMAIN value, found: ",
            paste(domains, collapse=", ")
          ),
          call=sys.call()
        )
      )
    )
  }
  dplyr::rename_all(.tbl=x, .funs=simplify_sdtm_drop_domain, domain=domains)
}

#' Strip a domain prefix from column names
#' @noRd
simplify_sdtm_drop_domain <- function(y, domain) {
  prefix_len <- nchar(domain)
  mask_drop <- substr(y, 1, prefix_len) == domain
  if (any(mask_drop)) {
    y[mask_drop] <- substr(y[mask_drop], prefix_len + 1L, nchar(y[mask_drop]))
  }
  y
}
