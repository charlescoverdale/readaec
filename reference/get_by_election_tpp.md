# Get by-election two-party preferred votes by polling place

Note that TPP figures are only meaningful where the final two candidates
were ALP and Coalition. In by-elections decided between other candidates
(such as Farrer in 2026), use
[`get_by_election_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_tcp.md)
instead.

## Usage

``` r
get_by_election_tpp(division, year = NULL, refresh = FALSE)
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

A tidy data frame of TPP votes by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_by_election_tpp("Dunkley")
#> Downloading from AEC: HouseTppByPollingPlaceDownload-29778.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByPollingPlaceDownload-29778.csv (HTTP 403).
options(op)
# }
```
