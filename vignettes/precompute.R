# Build README.md and the articles, which use results from the AEC.
#
# The AEC returns HTTP 403 to GitHub-hosted runners, so these vignettes
# cannot be knitted in CI. Knit them locally and commit the output.
#
# Run from the package root:
#   Rscript vignettes/precompute.R
#
# README.Rmd is knitted into README.md, and each vignettes/*.Rmd.orig into the
# matching .Rmd, with figures written to vignettes/figures/. Commit them all.
#
# Set READAEC_BASE_URL to a copy of the AEC's results site, such as
# https://web.archive.org/web/2026id_/https://results.aec.gov.au, to build while
# the AEC's own is offline, and READAEC_CACHE_DIR to use files saved elsewhere.

if (!file.exists("DESCRIPTION")) stop("Run from the package root.")

pkgload::load_all(quiet = TRUE)
if (nzchar(Sys.getenv("READAEC_BASE_URL"))) {
  options(readaec.base_url = Sys.getenv("READAEC_BASE_URL"))
}
if (nzchar(Sys.getenv("READAEC_CACHE_DIR"))) {
  options(readaec.cache_dir = normalizePath(Sys.getenv("READAEC_CACHE_DIR")))
}
# A page must not be built from code that fails
knitr::opts_chunk$set(error = FALSE)

message("Knitting README.Rmd -> README.md")
readme <- knitr::knit("README.Rmd", output = "README.md", quiet = TRUE)
text <- readLines(readme)
text <- text[-seq_len(which(text == "---")[2])]
writeLines(text[cumsum(nzchar(text)) > 0], readme)

old <- setwd("vignettes")
on.exit(setwd(old))

for (orig in list.files(pattern = "\\.Rmd\\.orig$")) {
  out <- sub("\\.orig$", "", orig)
  message("Knitting ", orig, " -> ", out)
  knitr::knit(orig, output = out, quiet = TRUE)
}

message("Done. Commit README.md, vignettes/*.Rmd and vignettes/figures/.")
