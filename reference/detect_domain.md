# Detect the SDTM or ADaM domain of a dataset (possibly via filename)

Detect the SDTM or ADaM domain of a dataset (possibly via filename)

## Usage

``` r
detect_domain(x, filename = NULL, verbose = TRUE)
```

## Arguments

- x:

  The data

- filename:

  The filename associated with `x`, used only when the data do not
  identify the domain. It may be omitted (or `NULL`) when the data are
  not from a file.

- verbose:

  Report domain detected and detection method?

## Value

A character scalar with the name of the domain

## Errors

The three errors `detect_domain()` raises itself have the class
`"rsdtm_error_detect_domain"` and one of these more specific classes
(input that is not a data frame raises base R's own error):

- `"rsdtm_error_multiple_domain_values"`:

  The domain column has more than one value.

- `"rsdtm_error_conflicting_domain_columns"`:

  More than one column could give the domain (`ADDOMAIN` and `RDOMAIN`
  without `DOMAIN`).

- `"rsdtm_error_no_domain"`:

  Neither the data nor a filename identify the domain.
