# Get by-election candidates

Get by-election candidates

## Usage

``` r
get_by_election_candidates(division, year = NULL, refresh = FALSE)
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

A tidy data frame of candidates.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
get_by_election_candidates("Farrer")
#> Downloading from AEC: HouseCandidatesDownload-31633.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseCandidatesDownload-31633.csv (HTTP 403).
options(op)
# }
```
