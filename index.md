# readaec

[![CRAN
status](https://www.r-pkg.org/badges/version/readaec)](https://CRAN.R-project.org/package=readaec)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/readaec)](https://CRAN.R-project.org/package=readaec)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/readaec)](https://CRAN.R-project.org/package=readaec)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Australian federal election results in R, from the [Australian Electoral
Commission](https://results.aec.gov.au) (AEC).

- **House of Representatives and Senate**, 2004 to 2025: first
  preferences, two-candidate and two-party votes, every count of
  preferences, members elected, candidates, enrolment and turnout.
- **Polling places**: votes at each one, with coordinates.
- **By-elections** from 2008 and the **2023 referendum**, with the
  official totals.

The AEC publishes good, detailed files for each election, under an
address built from an internal number. They are not quite alike, though:
the published two-party swing is to Labor in some years and to the
Coalition in others, some parties have two codes, and rows for informal
votes sit among the candidates. `readaec` finds the files, saves them on
your computer, and returns tables that mean the same thing in every
year.

## Installation

``` r

install.packages("readaec")

# Development version
# install.packages("pak")
pak::pak("charlescoverdale/readaec")
```

This page describes the development version. The version on CRAN has
other names for some columns: see the
[news](https://charlescoverdale.github.io/readaec/news/).

## Examples

``` r

library(readaec)

# The national two-party result
tpp <- get_tpp(2025)
100 * sum(tpp$alp_votes) / sum(tpp$total_votes)
#> [1] 55.22

# How each party's candidates did in one seat
fp <- subset(get_fp(2025), division == "Bradfield" & formal)
fp$share <- 100 * fp$total_votes / sum(fp$total_votes)
fp[order(-fp$share), c("surname", "party", "total_votes", "share")]
#> # A tibble: 8 × 4
#>   surname   party total_votes share
#>   <chr>     <chr>       <dbl> <dbl>
#> 1 KAPTERIAN LP          42676 38.0 
#> 2 BOELE     IND         30309 27.0 
#> 3 McCALLUM  ALP         22768 20.3 
#> 4 SINGH     GRN          7551  6.73
#> 5 YIN       IND          4635  4.13
#> 6 MANTON    ON           1725  1.54
#> 7 GUNNING   LTP          1376  1.23
#> 8 MULLIGAN  CYA          1162  1.04

# The last two, once preferences were passed on
subset(get_tcp(2025), division == "Bradfield", c(surname, party, total_votes, elected))
#> # A tibble: 2 × 4
#>   surname   party total_votes elected
#>   <chr>     <chr>       <dbl> <chr>  
#> 1 KAPTERIAN LP          56088 N      
#> 2 BOELE     IND         56114 Y
```

[`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md)
compares any two elections. It follows divisions through changes of
name, and shows where new boundaries make the plain change in votes
misleading.

``` r

swing <- get_swing(2022, 2025, division = c("Riverina", "Bullwinkel", "Kooyong"))
swing[c("division", "alp_swing", "aec_alp_swing", "winner_from", "winner_to", "redistribution_flag")]
#> # A tibble: 3 × 6
#>   division   alp_swing aec_alp_swing winner_from winner_to redistribution_flag
#>   <chr>          <dbl>         <dbl> <chr>       <chr>     <lgl>              
#> 1 Riverina        2.23         -2.91 NP          NP        TRUE               
#> 2 Kooyong         1.81          1.37 IND         IND       TRUE               
#> 3 Bullwinkel     NA            -2.84 <NA>        ALP       TRUE
```

The AEC’s files for by-elections and the referendum leave out postal
votes. The official totals come with the package.

``` r

get_by_election_result("Farrer")[c("surname", "party_name", "total_votes", "tcp_votes")]
#> # A tibble: 13 × 4
#>    surname   party_name                                           total_votes tcp_votes
#>    <chr>     <chr>                                                      <dbl>     <dbl>
#>  1 BUTKOWSKI Liberal                                                    12572        NA
#>  2 MILTHORPE Independent                                                28442     42992
#>  3 BONNEFIN  Gerard Rennick People First                                  705        NA
#>  4 ROBERTSON The Nationals                                               9901        NA
#>  5 PEARSON   Legalise Cannabis Party                                     2357        NA
#>  6 HENDRIE   The Greens                                                  2346        NA
#>  7 WOODWARD  Independent                                                  321        NA
#>  8 FARLEY    One Nation                                                 40042     58294
#>  9 SCRIVEN   Family First                                                1234        NA
#> 10 ELLIS     Affordable Housing Now - Sustainable Australia Party         595        NA
#> 11 PAPPIN    Independent                                                  790        NA
#> 12 SINCLAIR  Shooters, Fishers and Farmers                               1981        NA
#> 13 Informal  <NA>                                                        7599        NA

get_referendum_result(2023)[c("state", "yes_pct", "no_pct")]
#> # A tibble: 9 × 3
#>   state    yes_pct no_pct
#>   <chr>      <dbl>  <dbl>
#> 1 NSW         41.0   59.0
#> 2 VIC         45.8   54.2
#> 3 QLD         31.8   68.2
#> 4 SA          35.8   64.2
#> 5 WA          36.7   63.3
#> 6 TAS         41.1   58.9
#> 7 NT          39.7   60.3
#> 8 ACT         61.3   38.7
#> 9 National    39.9   60.1
```

## Functions

| Function | Returns |
|----|----|
| [`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md), [`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md), [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md) | First preference, two-candidate and two-party votes by division |
| [`get_dop()`](https://charlescoverdale.github.io/readaec/reference/get_dop.md) | Every count of the distribution of preferences |
| [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md) | Change between any two elections, and seats that changed hands |
| [`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md), [`get_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_candidates.md) | Who won and who stood |
| [`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md), [`get_tcp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tcp_by_booth.md), [`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md) | Votes by polling place |
| [`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md) | Address and coordinates of each polling place |
| [`get_enrolment()`](https://charlescoverdale.github.io/readaec/reference/get_enrolment.md), [`get_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_turnout.md) | Voters by division |
| [`get_senate()`](https://charlescoverdale.github.io/readaec/reference/get_senate.md), [`get_senators_elected()`](https://charlescoverdale.github.io/readaec/reference/get_senators_elected.md) | Senate votes and winners |
| [`get_by_election_result()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_result.md) | Official result of a by-election |
| [`get_by_election_fp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_fp.md), [`get_by_election_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_tcp.md), [`get_by_election_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_tpp.md), [`get_by_election_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_candidates.md) | By-election votes by polling place, and candidates |
| [`get_referendum_result()`](https://charlescoverdale.github.io/readaec/reference/get_referendum_result.md) | Official result of the referendum |
| [`get_referendum_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_referendum_by_booth.md), [`get_referendum_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_referendum_turnout.md) | Referendum votes by polling place, and turnout |
| [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md), [`list_by_elections()`](https://charlescoverdale.github.io/readaec/reference/list_by_elections.md), [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md) | What is covered |

The [Richmond
article](https://charlescoverdale.github.io/readaec/articles/richmond-example.html)
works through one seat from its first preferences to a map of its
polling places.

## Before you use the numbers

- **Polling places hold about four votes in five.** Postal, absent and
  other declaration votes belong to no polling place. Use the division
  tables for totals.
- **Leave out informal votes** before working out a share:
  `subset(get_fp(2025), formal)`.
- **Two-party is not two-candidate.**
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md)
  is Labor against the Coalition everywhere. The seat goes to whoever
  leads
  [`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md).
- **Boundaries move.** A division can keep its name while many of its
  voters change. See
  [`?get_swing`](https://charlescoverdale.github.io/readaec/reference/get_swing.md).
- **Western Australia’s 2013 Senate result was void.** Use
  `get_senate(2014)` for the election that replaced it.

## Saved files

Files are saved on your computer on first use and downloaded again after
30 days. Pass `refresh = TRUE` for a new copy during a count.
[`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md)
deletes them.

The AEC sometimes takes its results site offline, as it did in late
December 2026.
[`?readaec`](https://charlescoverdale.github.io/readaec/reference/readaec-package.md)
explains how to read from the Internet Archive’s copies in the meantime.

## Related projects

- [eechidna](https://github.com/jforbes14/eechidna): House results from
  2001 to 2022 with census data for each division. It was archived from
  CRAN in October 2023 and can be installed from GitHub.
- [AEC statistics
  files](https://www.aec.gov.au/elections/federal_elections/Stats_CDRom.htm):
  results for 1993, 1996, 1998 and 2001.
- [Psephos](http://psephos.adam-carr.net/): Adam Carr’s archive of
  federal results since 1901, as text pages.
- [David Barry’s dataset](https://pappubahry.com/pseph/aus_stats/data/):
  House results from 1901 to 2019 in one format, with estimates of
  two-party votes for early elections.
- [The Tally Room](https://www.tallyroom.com.au/data): Ben Raue’s
  datasets for state, territory, council and New Zealand elections. The
  latest are free and older ones are for subscribers.
- [scrutineer](https://github.com/charlescoverdale/scrutineer): works
  out preference flows and margins from
  [`get_dop()`](https://charlescoverdale.github.io/readaec/reference/get_dop.md).

## Data

Results are © Commonwealth of Australia (Australian Electoral
Commission), published under the [Creative Commons Attribution 4.0
International Licence](https://www.aec.gov.au/footer/Copyright.htm).
This package is not connected with the AEC or endorsed by it.

Please report problems at
<https://github.com/charlescoverdale/readaec/issues>.
