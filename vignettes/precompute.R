# Pre-render vignettes that download from the AEC.
#
# The AEC returns HTTP 403 to GitHub-hosted runners, so these vignettes
# cannot be knitted in CI. Knit them locally and commit the output.
#
# Run from the package root:
#   Rscript vignettes/precompute.R
#
# Each vignettes/*.Rmd.orig is knitted into the matching .Rmd, with figures
# written to vignettes/figures/. Commit both.

if (!file.exists("DESCRIPTION")) stop("Run from the package root.")

pkgload::load_all(quiet = TRUE)

old <- setwd("vignettes")
on.exit(setwd(old))

for (orig in list.files(pattern = "\\.Rmd\\.orig$")) {
  out <- sub("\\.orig$", "", orig)
  message("Knitting ", orig, " -> ", out)
  knitr::knit(orig, output = out, quiet = TRUE)
}

message("Done. Commit vignettes/*.Rmd and vignettes/figures/.")
