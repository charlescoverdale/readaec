# CRAN submission comments: readaec 0.3.0

## Reason for this submission

Professor Ripley wrote on 27 December 2026 that readaec 0.2.1 fails its checks
because a vignette downloads data while it is being built, and asked for a
correction before 17 January 2027.

* The vignette has been removed.
* No example or test on CRAN uses the internet. Examples that download run only in
  an interactive session (`@examplesIf interactive()`), and the tests that do so are
  skipped unless an environment variable is set.
* When the Australian Electoral Commission's site is down, functions stop with an
  error that says so, or use a saved copy with a warning.
* The package was checked with no internet connection, and with every website
  answering with the wrong page.

This version also removes functions and corrects results. NEWS.md lists both.

## R CMD check results

0 errors | 0 warnings | 0 notes
(`R CMD check --as-cran`, R 4.5.2, macOS)

## Reverse dependencies

None on CRAN.
