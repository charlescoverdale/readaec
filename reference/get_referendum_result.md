# Get the final result of a referendum

Votes for Yes and No in each state and territory and nationally, with
every type of vote included. The figures come with the package, so this
works without a connection.

## Usage

``` r
get_referendum_result(year = 2023)
```

## Source

Australian Electoral Commission, 2023 Referendum, National results,
<https://results.aec.gov.au/29581/Website/ReferendumNationalResults-29581.htm>.

## Arguments

- year:

  Referendum year. See
  [`list_referendums()`](https://charlescoverdale.github.io/readaec/reference/list_referendums.md).

## Value

A tibble with one row for each state and territory and one, with `state`
equal to `"National"`, for Australia: `yes_votes`, `yes_pct`,
`no_votes`, `no_pct`, `informal_votes`, `total_votes` and `year`. The
percentages are shares of the formal votes, which are Yes and No
together.

## Details

The AEC's downloadable files give Yes and No votes only by polling
place, which leaves out postal and other declaration votes: see
[`get_referendum_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_referendum_by_booth.md).

## Examples

``` r
get_referendum_result(2023)
#> # A tibble: 9 × 8
#>   state    yes_votes yes_pct no_votes no_pct informal_votes total_votes  year
#>   <chr>        <dbl>   <dbl>    <dbl>  <dbl>          <dbl>       <dbl> <dbl>
#> 1 NSW        2058764    41.0  2957880   59.0          57285     5073929  2023
#> 2 VIC        1846623    45.8  2180851   54.2          39038     4066512  2023
#> 3 QLD        1010416    31.8  2167957   68.2          27266     3205639  2023
#> 4 SA          417745    35.8   748318   64.2          11478     1177541  2023
#> 5 WA          582077    36.7  1002740   63.3          13454     1598271  2023
#> 6 TAS         152171    41.1   218425   58.9           3967      374563  2023
#> 7 NT           43076    39.7    65429   60.3            820      109325  2023
#> 8 ACT         176022    61.3   111192   38.7           2237      289451  2023
#> 9 National   6286894    39.9  9452792   60.1         155545    15895231  2023
```
