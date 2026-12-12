# Get the full distribution of preferences by division

Returns the count-by-count distribution of preferences for every
division: each exclusion round, the candidate excluded, and where their
preferences flowed. This is the dataset for analysing seats won from
second or third place on preference flows, which division-level TPP and
TCP figures cannot show.

## Usage

``` r
get_dop(year, refresh = FALSE)
```

## Arguments

- year:

  Election year. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.
  Useful on election night when counts are still updating.

## Value

A tidy data frame with one row per candidate per count per division,
including `countnumber`, `calculationtype` (preference count, transfer
count, and percentages), and `calculationvalue`.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
dop <- get_dop(2025)
#> Downloading from AEC: HouseDopByDivisionDownload-31496.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseDopByDivisionDownload-31496.csv (HTTP 403).

# Final count in a single seat
mel <- subset(dop, division == "Melbourne")
#> Error: object 'dop' not found
subset(mel, countnumber == max(countnumber))
#> Error: object 'mel' not found
options(op)
# }
```
