# Get the final result of a by-election

Every candidate's votes with all types of vote included, and the count
between the last two. The figures come with the package, so this works
without a connection.

## Usage

``` r
get_by_election_result(division, year = NULL)
```

## Source

Australian Electoral Commission, results page for each by-election at
<https://results.aec.gov.au>.

## Arguments

- division:

  Division name, such as `"Dunkley"`.

- year:

  Year of the by-election. Only needed for a division that has had more
  than one (Mayo, in 2008 and 2018).

## Value

A tibble with one row per candidate, in ballot paper order, and one for
informal votes:

- division, state, date:

  The by-election.

- surname, given_name, party_name:

  The candidate, and their party as the AEC names it.

- elected:

  `"Y"` for the winner, otherwise `"N"`.

- ordinaryvotes, absentvotes, provisionalvotes, prepollvotes,
  postalvotes, total_votes:

  First preference votes by type, as in
  [`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md).

- tcp_votes:

  Votes on the two-candidate count, for the last two candidates. Missing
  for the others.

- formal:

  `FALSE` on the row for informal votes.

## Details

The AEC's downloadable files for by-elections give votes only by polling
place, which leaves out postal and other declaration votes: see
[`get_by_election_fp()`](https://charlescoverdale.github.io/readaec/reference/get_by_election_fp.md).
The full result is only on its web pages. This table was copied from
those pages. Its ordinary votes match the files for all 21 by-elections
where the two could be compared (not Aston, Fadden or Farrer).

## Examples

``` r
dunkley <- get_by_election_result("Dunkley")
dunkley[c("surname", "party_name", "total_votes", "tcp_votes")]
#> # A tibble: 9 × 4
#>   surname  party_name             total_votes tcp_votes
#>   <chr>    <chr>                        <dbl>     <dbl>
#> 1 CONROY   Liberal                      35746     43093
#> 2 CURRIE   Animal Justice Party          2818        NA
#> 3 ABRAHAM  Libertarian                   2246        NA
#> 4 YUNIS    Victorian Socialists          1529        NA
#> 5 BERGWERF Independent                   4315        NA
#> 6 BRESKIN  The Greens                    5798        NA
#> 7 McKENZIE Australian Democrats          1242        NA
#> 8 BELYEA   Australian Labor Party       37418     48019
#> 9 Informal NA                            3930        NA
```
