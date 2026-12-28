# Make README.md from README.Rmd. It downloads about 40 of the AEC's files. Run
# from the package root:
#
#   Rscript data-raw/readme.R
#
# While the AEC's results site is offline, set READAEC_BASE_URL to a copy of it,
# such as https://web.archive.org/web/2026id_/https://results.aec.gov.au, or
# READAEC_CACHE_DIR to a folder that already holds the files.
#
# Then read the result: words about the numbers may need changing too.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)
if (nzchar(Sys.getenv("READAEC_BASE_URL"))) {
  options(readaec.base_url = Sys.getenv("READAEC_BASE_URL"))
}
if (nzchar(Sys.getenv("READAEC_CACHE_DIR"))) {
  options(readaec.cache_dir = normalizePath(Sys.getenv("READAEC_CACHE_DIR")), readaec.cache_ttl = Inf)
}
rmarkdown::render("README.Rmd", quiet = TRUE)
