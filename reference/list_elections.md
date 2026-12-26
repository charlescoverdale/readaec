# List federal elections

List federal elections

## Usage

``` r
list_elections()
```

## Value

A data frame with one row per general election since 2001 and the
columns:

- year:

  Election year, as the other functions take it.

- event_id:

  The AEC's number for the election.

- date:

  Polling day.

- type:

  `"double_dissolution"` for 2016, when every senator was up for
  election, and `"general"` otherwise.

- has_downloads:

  `TRUE` for the elections this package can download (2004 onwards).
  2001 is listed for reference.

The 2014 Western Australian Senate election is not listed, because it
did not elect a House.
[`get_senate()`](https://charlescoverdale.github.io/readaec/reference/get_senate.md)
and
[`get_senators_elected()`](https://charlescoverdale.github.io/readaec/reference/get_senators_elected.md)
take `year = 2014` for it.

## Examples

``` r
list_elections()
#>   year event_id       date               type has_downloads
#> 1 2001    10822 2001-11-10            general         FALSE
#> 2 2004    12246 2004-10-09            general          TRUE
#> 3 2007    13745 2007-11-24            general          TRUE
#> 4 2010    15508 2010-08-21            general          TRUE
#> 5 2013    17496 2013-09-07            general          TRUE
#> 6 2016    20499 2016-07-02 double_dissolution          TRUE
#> 7 2019    24310 2019-05-18            general          TRUE
#> 8 2022    27966 2022-05-21            general          TRUE
#> 9 2025    31496 2025-05-03            general          TRUE

# Only years with downloadable data
subset(list_elections(), has_downloads)
#>   year event_id       date               type has_downloads
#> 2 2004    12246 2004-10-09            general          TRUE
#> 3 2007    13745 2007-11-24            general          TRUE
#> 4 2010    15508 2010-08-21            general          TRUE
#> 5 2013    17496 2013-09-07            general          TRUE
#> 6 2016    20499 2016-07-02 double_dissolution          TRUE
#> 7 2019    24310 2019-05-18            general          TRUE
#> 8 2022    27966 2022-05-21            general          TRUE
#> 9 2025    31496 2025-05-03            general          TRUE
```
