# Get by-election two-candidate preferred votes by polling place

Get by-election two-candidate preferred votes by polling place

## Usage

``` r
get_by_election_tcp(division, year = NULL, refresh = FALSE)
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

A tidy data frame of TCP votes by candidate by polling place.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_by_election_tcp("Farrer")
#> Downloading from AEC: HouseTcpByCandidateByPollingPlaceDownload-31633.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTcpByCandidateByPollingPlaceDownload-31633.csv
#> (HTTP 403).
options(op)
# }
```
