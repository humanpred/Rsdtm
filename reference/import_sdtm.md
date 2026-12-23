# Import an SDTM or ADaM file or directory of files

Import an SDTM or ADaM file or directory of files

## Usage

``` r
import_sdtm(
  path,
  extension_choice = c(".sas7bdat", ".xpt"),
  ignore_case = TRUE,
  auto_supp = FALSE,
  auto_dtc = FALSE,
  ...
)

import_sdtm_dir(
  path,
  extension_choice = c(".sas7bdat", ".xpt"),
  ignore_case = TRUE,
  ignore_filename = c(),
  ...
)

import_sdtm_file(path, return_type = c("data.frame", "list"), ...)
```

## Arguments

- path:

  The path to the directory or file.

- extension_choice:

  What file extension(s) should be searched for within the directory? If
  a domain exists with more than one extension, the first extension in
  `extension_choice` with a usable file will be used, and a warning will
  be given for subsequent files.

- ignore_case:

  Passed to `list.files` when loading a directory.

- auto_supp:

  Automatically combine –SUPP data with the main SDTM domain and remove
  the –SUPP data from the returned list of data.frames.

- auto_dtc:

  Automatically convert –DTC columns to date/times?

- ...:

  Arguments passed to
  [`rio::import`](http://gesistsa.github.io/rio/reference/import.md)

- ignore_filename:

  A vector of filenames not to load (case sensitive, filename only
  excluding directory name)

- return_type:

  When loading a single file with `import_sdtm_file()`, what type of
  output should be provided (`"data.frame"` or `"list"`)?

## Value

For `import_sdtm()` and `import_sdtm_dir()`, a named list of data.frames
(including when a single file is given in `path`); the names of the list
are the detected SDTM domain names. For `import_sdtm_file()`, a
data.frame (when `return_type = "data.frame"`, the default) or a
single-element named list (when `return_type = "list"`).

## Details

It is an error to import the same filename base (filename without path
or extension) more than once. That can happen by loading more than one
file with the same name from different directories or multiple versions
of the same file.

## Functions

- `import_sdtm_dir()`: Load a directory of SDTM files.

- `import_sdtm_file()`: Load a single SDTM file.
