# Get by-election first preference votes by polling place

By-election results are published at polling place level. Use
[`list_by_elections()`](https://charlescoverdale.github.io/readaec/reference/list_by_elections.md)
to see which by-elections are available.

## Usage

``` r
get_by_election_fp(division, year = NULL, refresh = FALSE)
```

## Arguments

- division:

  Division name (e.g. "Farrer").

- year:

  By-election year. Only needed where a division has had more than one
  by-election (e.g. Mayo in 2008 and 2018).

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A tidy data frame of first preference votes by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
try({
  get_by_election_fp("Farrer")
})
#> Downloading from AEC: HouseStateFirstPrefsByPollingPlaceDownload-31633-NSW.csv
#> Error in aec_download(url, paste0(filename, ".csv"), refresh) : 
#>   Failed to download
#> HouseStateFirstPrefsByPollingPlaceDownload-31633-NSW.csv (HTTP 403).
options(op)
# }
```
