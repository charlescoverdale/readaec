# CRAN submission comments: readaec 0.2.1

## Reason for this submission

Bug-fix release. Downloads from the Australian Electoral Commission now
time out instead of hanging the R session when a server stalls, and the
download cache now expires after 30 days (configurable with
`options(readaec.cache_ttl = )`), so users no longer keep a file they
downloaded before the AEC finished counting or revised it. Details in
NEWS.md.

## R CMD check results

0 errors | 0 warnings | 1 note (`R CMD check --as-cran --run-donttest`
with the remote incoming checks, R 4.5.2, macOS). The NOTE is local
tooling: HTML Tidy on this machine is too old to validate the HTML
manual.

## Notes on internet access

All data-fetching functions download CSV files from the AEC's public
results website <https://results.aec.gov.au>. Examples that make network
requests are wrapped in `\donttest{}` with caching redirected to
`tempdir()`, so no files are written to the user's home filespace.
Network-dependent tests are skipped on CRAN via `skip_on_cran()`.

## Downstream dependencies

None on CRAN.
