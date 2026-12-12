# Get members elected to the House of Representatives

Get members elected to the House of Representatives

## Usage

``` r
get_members_elected(year, refresh = FALSE)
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

A tidy data frame of elected members.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_members_elected(2022)
#> Downloading from AEC: HouseMembersElectedDownload-27966.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseMembersElectedDownload-27966.csv (HTTP 403).
options(op)
# }
```
