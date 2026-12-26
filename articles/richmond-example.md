# Richmond: a safe seat in a three-horse race

Richmond, on the far north coast of New South Wales, looks like one of
Labor’s safer seats. Justine Elliot has held it since 2004 and won in
2025 with 60% of the two-candidate vote, a margin of 10 points.

That number hides the real contest. Labor, the Greens and the Nationals
each win between a quarter and a third of first preferences, and the
seat is decided at the second-last count, when one of the three is
knocked out. In 2025 Labor survived that count by 3.2 points. Had the
Greens finished ahead of Labor at that stage, Labor’s preferences would
very probably have elected them.

This article tells that story with readaec, and every number in it comes
from the code shown. The same steps work for any of the 150 seats: the
final section wraps them into a function.

``` r

library(readaec)
library(dplyr)
library(purrr)
library(tidyr)
```

|  |  |
|----|----|
| **Member** | Justine Elliot (Labor), since 2004 |
| **Margin after 2025** | Labor 10.0% versus the Nationals |
| **Gap that matters** | Labor 3.2 points ahead of the Greens at the last three |
| **Councils** | Tweed, Byron, Ballina |
| **Enrolled voters, 2025** | 126,814 |

## The seat

Richmond is one of the original federation seats. The Country Party (now
the Nationals) won it in 1922 and held it for most of the next seven
decades, for much of that time through one family: Larry Anthony (1937
to 1957), his son Doug Anthony (1957 to 1984, later Deputy Prime
Minister), and Doug’s son Larry (1996 to 2004). Labor’s Neville Newell
broke the run in 1990 by defeating the sitting Nationals leader, Charles
Blunt. Elliot took the seat from the younger Larry Anthony in 2004 and
has held it since.

The electorate today runs from Tweed Heads on the Queensland border,
down through Murwillumbah, Byron Bay and Mullumbimby, to Ballina. It
mixes Gold Coast commuter suburbs, retirement towns, farming hinterland
and some of the strongest Greens territory in the country.

## A seat decided at the second-last count

Australian lower house seats are counted by full preferential voting. If
no candidate has a majority of first preferences, the candidate with the
fewest votes is excluded and their ballots are passed on to the next
preference marked. This repeats until two candidates remain.

[`get_dop()`](https://charlescoverdale.github.io/readaec/reference/get_dop.md)
returns that whole process: one row per candidate per count, with each
candidate’s running total.

``` r

dop_2025 <- get_dop(2025) |>
  filter(division == "Richmond", calculationtype == "Preference Percent")

dop_2025 |>
  filter(countnumber %in% c(0, max(countnumber) - 1, max(countnumber)),
         calculationvalue > 0) |>
  select(count = countnumber, surname, party, pct = calculationvalue) |>
  pivot_wider(names_from = count, values_from = pct, names_prefix = "count_")
#> # A tibble: 10 × 5
#>    surname  party count_0 count_7 count_8
#>    <chr>    <chr>   <dbl>   <dbl>   <dbl>
#>  1 NOLAN    GRN     26.5     30.5      NA
#>  2 ELLIOT   ALP     30.4     33.8      60
#>  3 LOUGHREY IND      1.67    NA        NA
#>  4 MYE      ON       5.44    NA        NA
#>  5 McMAHON  HMP      3.81    NA        NA
#>  6 PETERKIN CYA      1.96    NA        NA
#>  7 HONE     NP      24.6     35.7      40
#>  8 WILLIS   LTP      1.54    NA        NA
#>  9 McKENZIE IND      0.93    NA        NA
#> 10 CURTIN   GRPF     3.21    NA        NA
```

Ten candidates stood. Seven were excluded one by one, and at count seven
three were left: the Nationals’ Kimberly Hone on 35.7%, Elliot on 33.8%
and the Greens’ Mandy Nolan on 30.5%. Nolan was excluded, her
preferences flowed overwhelmingly to Labor, and Elliot won 60 to 40.

![Line chart of each candidate's share of the vote at every count in
Richmond in 2025. Labor, the Greens and the Nationals start between
24.6% and 30.4%, climb together as seven minor candidates are excluded,
and reach 33.8%, 30.5% and 35.7% at the seventh count. The Greens are
then excluded and Labor wins 60% to 40%.](figures/richmond-hero-1.png)

## Two margins

The AEC publishes a seat’s margin as the winner’s
two-candidate-preferred vote minus 50. In a three-horse race a better
measure is the gap at the last three: how far the third-placed candidate
there was from overtaking the candidate who went on to win. Antony Green
uses this measure for Richmond in his ABC election guide.

Both come straight out of
[`get_dop()`](https://charlescoverdale.github.io/readaec/reference/get_dop.md).
The final count gives the published margin; the count before it gives
the gap at the last three.

``` r

years <- c(2007, 2010, 2013, 2016, 2019, 2022, 2025)

dop_richmond <- map_dfr(years, \(y) {
  get_dop(y) |>
    filter(division == "Richmond", calculationtype == "Preference Percent",
           calculationvalue > 0)
})

final_three <- dop_richmond |>
  group_by(year) |>
  filter(countnumber == max(countnumber) - 1) |>
  ungroup()

margins <- dop_richmond |>
  group_by(year) |>
  filter(countnumber == max(countnumber)) |>
  summarise(published = max(calculationvalue) - 50) |>
  left_join(
    final_three |>
      group_by(year) |>
      summarise(alp = calculationvalue[party == "ALP"],
                third = min(calculationvalue),
                third_party = party[which.min(calculationvalue)]),
    by = "year"
  ) |>
  mutate(gap_last_three = alp - third)

margins
#> # A tibble: 7 × 6
#>    year published   alp third third_party gap_last_three
#>   <dbl>     <dbl> <dbl> <dbl> <chr>                <dbl>
#> 1  2007      8.87  45.0  16.1 GRN                  28.8 
#> 2  2010      6.99  53.9  20.8 LP                   33.2 
#> 3  2013      2.98  36.3  19.8 GRN                  16.5 
#> 4  2016      3.96  33.8  24.0 GRN                   9.83
#> 5  2019      4.08  34.7  23.6 GRN                  11.2 
#> 6  2022      8.23  33.4  30.9 GRN                   2.53
#> 7  2025     10     33.8  30.5 GRN                   3.24
```

![Line chart of two measures of Labor's lead in Richmond from 2007 to
2025. The published two-candidate margin ranges from 3.0 to 10.0 points.
The gap between Labor and the third-placed candidate at the last three
falls from 33.2 points in 2010 to 2.5 points in 2022 and 3.2 points in
2025, while the published margin rises to
10.0.](figures/richmond-margins-plot-1.png)

How close was 2025? A shift of half the gap, 1.6 points, from Labor to
the Greens would have put Nolan and Elliot level on about 32.1% each,
with the Nationals on 35.7%. Labor would then have been excluded
instead, and Nolan would have needed only 56% of Labor’s preferences to
beat the Nationals. That last figure is an assumption about how Labor
voters would have numbered their ballots: the AEC never counted it.

``` r

f25 <- final_three |> filter(year == 2025)
alp <- f25$calculationvalue[f25$party == "ALP"]
grn <- f25$calculationvalue[f25$party == "GRN"]
level <- (alp + grn) / 2

c(shift_needed = (alp - grn) / 2,
  greens_and_labor_level_at = level,
  share_of_labor_prefs_greens_need = (50 - level) / level)
#>                     shift_needed        greens_and_labor_level_at share_of_labor_prefs_greens_need 
#>                           1.6200                          32.1400                           0.5557
```

## Twenty years of fragmentation

Richmond did not always look like this. In 2007 Labor won 44% of first
preferences and the Greens 15%.
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md)
gives every candidate’s first preference vote, so the whole history
takes a few lines.

``` r

fp_richmond <- map_dfr(years, \(y) {
  get_fp(y) |> filter(division == "Richmond", formal)
})

fp_share <- fp_richmond |>
  mutate(group = party_group(party)) |>
  group_by(year, group) |>
  summarise(votes = sum(total_votes), .groups = "drop_last") |>
  mutate(share = 100 * votes / sum(votes)) |>
  ungroup()

fp_share |>
  select(-votes) |>
  pivot_wider(names_from = group, values_from = share) |>
  mutate(across(-year, \(x) round(x, 1)))
#> # A tibble: 7 × 6
#>    year   ALP   GRN   NAT   OTH   LIB
#>   <dbl> <dbl> <dbl> <dbl> <dbl> <dbl>
#> 1  2007  43.8  14.9  37     4.3  NA  
#> 2  2010  39.2  16.2  21.2   4.4  19.1
#> 3  2013  33.5  17.7  37.6  11.2  NA  
#> 4  2016  31    20.4  37.6  10.9  NA  
#> 5  2019  31.7  20.3  36.9  11.1  NA  
#> 6  2022  28.8  25.3  23.3  22.6  NA  
#> 7  2025  30.4  26.5  24.6  18.6  NA
```

![Line chart of first preference vote shares in Richmond from 2007 to
2025. Labor falls from 43.8% to 30.4%. The Greens rise from 14.9% to
26.5%. The Nationals peak at 37.6% in 2013 and 2016 and fall to 24.6% in
2025.](figures/richmond-fp-plot-1.png)

## Two electorates in one

Seat totals average over very different places.
[`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md)
returns first preferences at every polling place, and
[`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md)
gives each one’s coordinates, so the two together make a map.

Early voting centres and mobile hospital teams are left off the map:
they take votes from across the electorate, so their location says
little about who voted there.

``` r

booth_fp <- get_fp_by_booth(2025, state = "NSW") |>
  filter(division == "Richmond", formal)

booth_share <- booth_fp |>
  mutate(group = party_group(party)) |>
  group_by(pollingplaceid, pollingplace, group) |>
  summarise(votes = sum(ordinaryvotes), .groups = "drop_last") |>
  mutate(total = sum(votes), share = 100 * votes / total) |>
  ungroup()

places <- get_polling_places(2025, division = "Richmond") |>
  select(pollingplaceid, pollingplacetypeid, latitude, longitude)

# Type 1 is a polling place open on the day
booth_map <- booth_share |>
  inner_join(places, by = "pollingplaceid") |>
  filter(pollingplacetypeid == 1, group %in% c("ALP", "GRN", "NAT"))

booth_map |>
  group_by(group) |>
  slice_max(share, n = 3) |>
  select(group, pollingplace, share)
#> # A tibble: 9 × 3
#> # Groups:   group [3]
#>   group pollingplace       share
#>   <chr> <chr>              <dbl>
#> 1 ALP   Skennars Head       37.3
#> 2 ALP   Banora Point        36.7
#> 3 ALP   Stokers Siding      36.3
#> 4 GRN   Wilsons Creek       57.4
#> 5 GRN   Coorabell           55.3
#> 6 GRN   Durrumbul           53.5
#> 7 NAT   Chillingham         34.0
#> 8 NAT   Ballina West        31.1
#> 9 NAT   Banora Point North  31.1
```

![Three maps of Richmond's election-day polling places in 2025, one each
for Labor, the Greens and the Nationals, shaded by that party's first
preference share. The Greens pass 50% at seven booths, all in Byron
Shire, including Mullumbimby, Bangalow and Wilsons Creek. No booth gives
Labor more than 37.3% or the Nationals more than
34.0%.](figures/richmond-map-1.png)

The contrast is stark. The Greens win more than half the vote at seven
booths, all in Byron Shire: Mullumbimby, Bangalow, Suffolk Park,
Brunswick Heads and three hinterland villages. No booth anywhere gives
Labor more than 37.3%, or the Nationals more than 34.0%: Labor holds the
seat without dominating any part of it.

The same booths can be grouped by council with a spatial join, which
turns the map into a table of the three places Richmond is made of.

``` r

library(sf)

booth_council <- booth_map |>
  st_as_sf(coords = c("longitude", "latitude"), crs = 4326) |>
  st_join(st_transform(ozmaps::abs_lga, 4326)) |>
  st_drop_geometry()

booth_council |>
  group_by(council = sub(" \\(.*", "", NAME), group) |>
  summarise(votes = sum(votes), total = sum(total), .groups = "drop") |>
  mutate(share = round(100 * votes / total, 1)) |>
  select(council, group, share) |>
  pivot_wider(names_from = group, values_from = share) |>
  arrange(desc(GRN))
#> # A tibble: 3 × 4
#>   council   ALP   GRN   NAT
#>   <chr>   <dbl> <dbl> <dbl>
#> 1 Byron    22.3  49.6  10.2
#> 2 Ballina  31.5  28.5  21.7
#> 3 Tweed    29.5  25    22.3
```

## Half of Richmond votes before polling day

Where people vote has changed as much as how.
[`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md)
splits each candidate’s vote by type: ordinary (cast in person for the
voter’s own electorate, whether at a booth or an early voting centre),
absent, provisional, declaration pre-poll and postal.
[`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md)
says which places are early voting centres, so the two together separate
polling day from early voting. Before 2010 every early vote was a
declaration vote.

``` r

booth_all <- map_dfr(years, \(y) {
  get_fp_by_booth(y, state = "NSW") |>
    filter(division == "Richmond", formal) |>
    left_join(
      get_polling_places(y) |> select(pollingplaceid, pollingplacetypeid),
      by = "pollingplaceid"
    )
})

# Type 5 is an early voting centre. Types 2 to 4 are mobile teams.
booth_split <- booth_all |>
  mutate(early  = pollingplacetypeid == 5,
         mobile = pollingplacetypeid %in% 2:4) |>
  group_by(year) |>
  summarise(early_ordinary  = sum(ordinaryvotes[early]),
            mobile_ordinary = sum(ordinaryvotes[mobile]))

vote_types <- fp_richmond |>
  group_by(year) |>
  summarise(across(c(ordinaryvotes, absentvotes, provisionalvotes,
                     prepollvotes, postalvotes), sum)) |>
  left_join(booth_split, by = "year") |>
  transmute(
    year,
    `Polling day`     = ordinaryvotes - early_ordinary - mobile_ordinary,
    `Early in person` = early_ordinary + prepollvotes,
    Postal            = postalvotes,
    Other             = absentvotes + provisionalvotes + mobile_ordinary
  ) |>
  pivot_longer(-year, names_to = "type", values_to = "votes") |>
  group_by(year) |>
  mutate(share = 100 * votes / sum(votes)) |>
  ungroup()

vote_types |>
  select(-votes) |>
  pivot_wider(names_from = type, values_from = share) |>
  mutate(across(-year, \(x) round(x, 1)))
#> # A tibble: 7 × 5
#>    year `Polling day` `Early in person` Postal Other
#>   <dbl>         <dbl>             <dbl>  <dbl> <dbl>
#> 1  2007          76.8              12.7    6.4   4.1
#> 2  2010          73.3              16.7    6.2   3.8
#> 3  2013          62.8              27.1    6.7   3.5
#> 4  2016          58.6              32.7    5.7   3  
#> 5  2019          46.4              46.6    4.1   2.9
#> 6  2022          38.9              48.7   10.8   1.6
#> 7  2025          39.5              49.7    8.5   2.4
```

![Stacked area chart of how Richmond's formal House votes were cast from
2007 to 2025. Polling-day votes fall from 76.8% to 39.5%. Early
in-person votes rise from 12.7% to 49.7%. Postal votes peak at 10.8% in
2022.](figures/richmond-vote-types-plot-1.png)

This matters for anyone working with booth data. Early voting centres
are large: in 2025 the Ballina centre alone took 11,499 formal votes,
and the five biggest took more than 41,000 between them, over a third of
the seat. Drop them and a booth-level analysis misses a large share of
the electorate; keep them in and they swamp the map. That is why they
are left off the map above but counted in every seat-level number.

``` r

booth_share |>
  filter(group == "ALP") |>
  slice_max(total, n = 5) |>
  select(pollingplace, total_formal_votes = total)
#> # A tibble: 5 × 2
#>   pollingplace              total_formal_votes
#>   <chr>                                  <dbl>
#> 1 Ballina RICHMOND PPVC                  11499
#> 2 Tweed Heads RICHMOND PPVC               9265
#> 3 Casuarina PPVC                          7548
#> 4 Murwillumbah PPVC                       6613
#> 5 Tweed Heads South PPVC                  6550
```

## Profile any seat

Each step above filtered a national file down to one seat, so the
analysis generalises. `seat_profile()` returns first preferences, the
last three and the final count for any division and year.

``` r

seat_profile <- function(seat, year) {
  dop <- get_dop(year) |>
    filter(division == seat, calculationtype == "Preference Percent",
           calculationvalue > 0)
  last <- max(dop$countnumber)

  dop |>
    filter(countnumber %in% c(0, last - 1, last)) |>
    mutate(stage = case_when(
      countnumber == 0        ~ "first_prefs",
      countnumber == last - 1 ~ "last_three",
      TRUE                    ~ "final"
    )) |>
    select(surname, party, stage, calculationvalue) |>
    pivot_wider(names_from = stage, values_from = calculationvalue) |>
    filter(!is.na(last_three)) |>
    arrange(desc(last_three))
}

seat_profile("Richmond", 2025)
#> # A tibble: 3 × 5
#>   surname party first_prefs last_three final
#>   <chr>   <chr>       <dbl>      <dbl> <dbl>
#> 1 HONE    NP           24.6       35.7    40
#> 2 ELLIOT  ALP          30.4       33.8    60
#> 3 NOLAN   GRN          26.5       30.5    NA
```

Two more seats worth running it on. In Bradfield the final count split
50.0 to 50.0; in Wills, Liberal preferences decided a Labor versus
Greens contest.

``` r

seat_profile("Bradfield", 2025)
#> # A tibble: 3 × 5
#>   surname   party first_prefs last_three final
#>   <chr>     <chr>       <dbl>      <dbl> <dbl>
#> 1 KAPTERIAN LP           38.0       41.7  50.0
#> 2 BOELE     IND          27.0       32.6  50.0
#> 3 McCALLUM  ALP          20.3       25.8  NA
seat_profile("Wills", 2025)
#> # A tibble: 3 × 5
#>   surname party first_prefs last_three final
#>   <chr>   <chr>       <dbl>      <dbl> <dbl>
#> 1 RATNAM  GRN          35.4       44.6  48.6
#> 2 KHALIL  ALP          35.6       38.9  51.4
#> 3 KIDNEY  LP           12.9       16.6  NA
```

## Functions used

| Function | Returns |
|----|----|
| `get_dop(year)` | Every count of the distribution of preferences, every seat |
| `get_fp(year)` | First preferences by candidate, split by vote type |
| `get_fp_by_booth(year, state)` | First preferences at every polling place |
| `get_polling_places(year)` | Polling place names, addresses and coordinates |
| `get_tcp(year)` | Final two-candidate result by seat |
| `get_tpp(year)` | Labor versus Coalition two-party result by seat |

Chart styling is hidden from this page to keep the analysis readable.
The full source, including every chart, is [on
GitHub](https://github.com/charlescoverdale/readaec/blob/main/vignettes/richmond-example.Rmd.orig).
