# Compare TPP results between two elections

Calculates the change in two-party preferred vote share between any two
federal elections. Joins on division ID (not name) to handle renamed
divisions correctly. Divisions that don't appear in both elections are
flagged rather than silently dropped.

## Usage

``` r
get_swing(from, to, division = NULL, state = NULL, refresh = FALSE)
```

## Arguments

- from:

  Election year to compare from. Use
  [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md)
  to see available years.

- to:

  Election year to compare to.

- division:

  Optionally filter to one or more division names.

- state:

  Optionally filter to a state abbreviation (e.g. "VIC").

- refresh:

  If `TRUE`, re-download from the AEC even if a cached copy exists.

## Value

A data frame with one row per division containing:

- division:

  Division name (from the later election)

- division_id:

  AEC division ID

- state:

  State abbreviation

- alp_pct_from, alp_pct_to:

  ALP TPP percentage in each election

- lnp_pct_from, lnp_pct_to:

  LNP TPP percentage in each election

- alp_swing:

  Change in ALP TPP (positive = swing to ALP)

- lnp_swing:

  Change in LNP TPP (positive = swing to LNP)

- winner_from, winner_to:

  Party that won the seat in each election

- tpp_leader_from, tpp_leader_to:

  Which of ALP/LNP led the TPP count

- seat_changed:

  TRUE if the seat changed hands

- redistribution_flag:

  TRUE if the division only appears in one election

## Details

The winner columns report the party that actually won the seat (from the
AEC's members elected file), so crossbench seats are identified
correctly. The TPP leader columns report which of ALP or the Coalition
led the two-party preferred count, which is not the same thing in seats
won by independents and minor parties.

## Examples

``` r
# \donttest{
op <- options(readaec.cache_dir = tempdir())
# National swing 2019 to 2022
get_swing(2019, 2022)
#> Downloading from AEC: HouseTppByDivisionDownload-24310.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByDivisionDownload-24310.csv (HTTP 403).

# Teal seats in Victoria
get_swing(2019, 2022, state = "VIC")
#> Downloading from AEC: HouseTppByDivisionDownload-24310.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByDivisionDownload-24310.csv (HTTP 403).

# A single seat
get_swing(2019, 2022, division = "Kooyong")
#> Downloading from AEC: HouseTppByDivisionDownload-24310.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByDivisionDownload-24310.csv (HTTP 403).

# Long-run comparison
get_swing(2013, 2025)
#> Downloading from AEC: HouseTppByDivisionDownload-17496.csv
#> Error in aec_download(url = aec_url(event_id, filename), basename = paste0(filename,     "-", event_id, ".csv"), refresh = refresh): Failed to download HouseTppByDivisionDownload-17496.csv (HTTP 403).
options(op)
# }
```
