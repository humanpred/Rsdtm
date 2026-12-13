# Rsdtm 0.0.9017

* Added `auto_supp` and `auto_dtc` arguments to `import_sdtm()`
* Removed `merge_supp()` and related functions in favor of `metatools::combine_supp()`
* `pattern_ISO8601_timezone()` (and the patterns and checks built on it) now
  accept the UTC offsets +10 and -10, which were wrongly rejected.
