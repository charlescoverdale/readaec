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
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/license/MIT)

Australian federal election results in R, from the Australian Electoral
Commission (AEC): every seat and every polling place, 2004 to 2025.

## Australia publishes every vote. The files do not quite match.

Voting is compulsory in Australia, so an election is close to a census
of political opinion: in 2025, 16.4 million people voted, 91 per cent of
those enrolled. The AEC publishes how they voted in every seat, and at
each of about 7,000 polling places down to the local school hall, with
its address and coordinates.

Voters number the candidates in order of preference, so there are three
results to tell apart:

- **First preferences**: who each voter put first
- **Two-candidate**: the last two candidates standing, once everyone
  else’s votes have passed to the next preference marked. This decides
  the seat
- **Two-party**: the same, but always between Labor and the Coalition
  (the Liberal and National parties), so that every seat can be compared

The AEC gives each of these as a CSV file. The trouble starts when you
put two of them together:

- **The address does not say which election it is.** Each sits under an
  internal number: 31496 is 2025
- **The swing changes sides.** The two-party file gives the swing to
  Labor in 2025 and the swing to the Coalition in 2022, under the same
  column name
- **Parties change code.** The Greens in Victoria are `GRN` in the file
  of votes and `GVIC` in the file of candidates
- **Seats change name and shape.** Batman became Cooper in 2019.
  Boundaries move too, and the plain change in votes can then mislead
- **Spoiled ballots look like a candidate.** They have a row of their
  own, with the surname “Informal”

`readaec` finds the files, saves them on your computer, and returns
tables that mean the same thing in every year.

## How is this different from what already exists?

You can download the files yourself. For one table that looks like this:

``` r

# Without readaec
site <- "https://results.aec.gov.au/31496/Website/Downloads/"            # 31496 means 2025
tpp <- read.csv(paste0(site, "HouseTppByDivisionDownload-31496.csv"), skip = 1)
# ... shorten the names, work out whose swing it is, find the number of the
# next election, repeat ...

# With readaec
tpp <- get_tpp(2025)
```

Other packages cover federal elections too, and each of these is the
better choice for its own question:

- [ausPH](https://CRAN.R-project.org/package=ausPH), by Pat Leslie,
  reads the Parliamentary Handbook. It has the two-candidate result in
  every seat since 1919, and the careers of everyone who has sat in
  parliament. It has no first preferences, two-party votes or polling
  places
- [scgElectionsAU](https://github.com/politica-ai/scgElectionsAU), by
  Sarah Gall, downloads many more of the AEC’s files: the Senate,
  by-elections, the 2023 referendum, flows of preferences and political
  donations. It is on GitHub, not on CRAN, and leaves the direction of
  the swing and the codes for parties as they are in the files
- [eechidna](https://github.com/jforbes14/eechidna), by Jeremy Forbes
  and co-authors, bundles results from 2001 to 2022 with census data for
  each seat. It left CRAN in October 2023 and can be installed from
  GitHub

`readaec` covers the House of Representatives, plus the list of
candidates for the Senate. For the House it has every type of count and
every polling place, and does the matching up: one direction for the
swing, one code for each party, and seats followed through changes of
name.

## Installation

``` r

install.packages("readaec")

# Or install the development version from GitHub
# install.packages("pak")
pak::pak("charlescoverdale/readaec")
```

This page describes the development version. Some results and column
names differ from version 0.2.1 on CRAN: see the [change
log](https://charlescoverdale.github.io/readaec/news/).

## Examples

Each example adds a piece to one question: how did Australia vote in
2025?

### 1. Who won?

``` r

library(readaec)

members <- get_members_elected(2025)
sort(table(members$party), decreasing = TRUE)
#> 
#> ALP  LP LNP IND  NP GRN KAP XEN 
#>  94  18  16  10   9   1   1   1

# Labor's share of the national two-party vote
tpp <- get_tpp(2025)
100 * sum(tpp$alp_votes) / sum(tpp$total_votes)
#> [1] 55.21692
```

Labor won 94 of the 150 seats. The Coalition won 43: Liberals (`LP`),
Nationals (`NP`) and Queensland’s Liberal National Party (`LNP`). The
other 13 went to independents and small parties.

### 2. Are the major parties losing their hold?

``` r

shares <- sapply(subset(list_elections(), has_downloads)$year, function(year) {
  votes <- subset(get_fp(year), formal)        # leave out spoiled ballots
  side <- ifelse(votes$party == "ALP", "Labor",
                 ifelse(votes$party %in% c("LP", "NP", "LNP", "LNQ", "CLP"), "Coalition", "Everyone else"))
  c(year = year, 100 * tapply(votes$total_votes, side, sum) / sum(votes$total_votes))
})
shares <- as.data.frame(t(shares))

colours <- c(Labor = "#c8322b", Coalition = "#1f4e79", `Everyone else` = "#8a7a1f")
par(mar = c(2.5, 4, 2.5, 1), las = 1, bty = "l")
matplot(shares$year, shares[names(colours)], type = "o", pch = 16, lty = 1, lwd = 2, col = colours,
        ylim = c(0, 50), yaxs = "i", xaxt = "n", xlab = "", ylab = "Per cent")
axis(1, shares$year)
text(2005.6, c(37.5, 48.5, 11.5), names(colours), col = colours, font = 2)
title("Share of first preference votes", adj = 0, font.main = 1)
```

![Line chart of the share of first preference votes at each federal
election from 2004 to 2025. The Coalition and Labor both fall over the
period, while the share for everyone else more than doubles and passes
the Coalition in 2025.](reference/figures/README-parties-1.png)

In 2004, 16 per cent of formal votes put someone other than Labor or the
Coalition first. In 2025 it was 34 per cent, and for the first time in
these files that was more than the Coalition’s share.

### 3. Which seats moved, and which only got new boundaries?

``` r

swing <- get_swing(2022, 2025)
table(swing$seat_changed)
#> 
#> FALSE  TRUE 
#>   129    20

columns <- c("division", "state", "alp_swing", "aec_alp_swing", "winner_from", "winner_to")
swing[swing$division %in% c("Braddon", "Riverina", "Melbourne"), columns]
#> # A tibble: 3 × 6
#>   division  state alp_swing aec_alp_swing winner_from winner_to
#>   <chr>     <chr>     <dbl>         <dbl> <chr>       <chr>    
#> 1 Braddon   TAS       15.2          15.2  LP          ALP      
#> 2 Melbourne VIC       -3.94          0.88 GRN         ALP      
#> 3 Riverina  NSW        2.23         -2.91 NP          NP
```

`alp_swing` is the plain change in Labor’s two-party share.
`aec_alp_swing` is the AEC’s figure, which allows for new boundaries.
Braddon, in Tasmania, moved the most, and both agree. In Riverina the
plain change says that Labor gained 2.2 points, when on the same
boundaries it lost 2.9. The two disagree about the direction in 8 seats.

### 4. How can the runner-up win?

``` r

fp <- subset(get_fp(2025), division == "Bradfield" & formal)
fp$share <- 100 * fp$total_votes / sum(fp$total_votes)
head(fp[order(-fp$share), c("surname", "party", "total_votes", "share")], 3)
#> # A tibble: 3 × 4
#>   surname   party total_votes share
#>   <chr>     <chr>       <dbl> <dbl>
#> 1 KAPTERIAN LP          42676  38.0
#> 2 BOELE     IND         30309  27.0
#> 3 McCALLUM  ALP         22768  20.3

final <- subset(get_tcp(2025), division == "Bradfield")
final[c("surname", "party", "ordinaryvotes", "postalvotes", "total_votes", "elected")]
#> # A tibble: 2 × 6
#>   surname   party ordinaryvotes postalvotes total_votes elected
#>   <chr>     <chr>         <dbl>       <dbl>       <dbl> <chr>  
#> 1 KAPTERIAN LP            45043        7931       56088 N      
#> 2 BOELE     IND           46815        6142       56114 Y
```

On preferences. In Bradfield, on Sydney’s north shore, the Liberal
Gisele Kapterian was 12,367 votes ahead on first preferences. Once the
votes for the other 6 candidates had passed to the voters’ next choices,
the independent Nicolette Boele won by 26, the closest result in the
country. Boele led by 1,772 among votes cast in person at polling
places, and Kapterian by 1,789 among postal votes. In 15 of the 150
seats the winner was not the candidate with the most first preferences.

### 5. Where did those votes come from?

``` r

booths <- subset(get_tcp_by_booth(2025), division == "Bradfield")
votes <- tapply(booths$ordinaryvotes, list(booths$pollingplaceid, booths$surname), sum)

places <- get_polling_places(2025, division = "Bradfield")
places <- cbind(places, votes[as.character(places$pollingplaceid), ])
# Leave out hospital teams, which have no coordinates, and places south of the seat
places <- subset(places, latitude > -33.83 & latitude < -33.69)

ahead <- c("Kapterian", "Tied", "Boele")[2 + sign(places$BOELE - places$KAPTERIAN)]
colours <- c(Boele = "#1b8a83", Kapterian = "#1f4e79", Tied = "grey60")
par(mar = c(4, 5, 2.5, 1), las = 1, bty = "l")
plot(places$longitude, places$latitude, asp = 1.2, pch = 21, col = "white", bg = colours[ahead],
     cex = sqrt(places$BOELE + places$KAPTERIAN) / 14, xlab = "Longitude", ylab = "")
mtext("Latitude", side = 2, line = 4, las = 0)
text(c(151.095, 151.169, 151.165, 151.212), c(-33.7105, -33.7305, -33.7495, -33.796),
     c("Wahroonga", "St Ives", "Gordon", "Willoughby"), adj = 0)
legend("topright", names(colours), pch = 21, pt.bg = colours, col = "white", pt.cex = 2, bty = "n")
title("Who led at each polling place in Bradfield, 2025", adj = 0, font.main = 1)
```

![Map of polling places in Bradfield in 2025. Each circle is sized by
the number of votes and coloured by which of the last two candidates led
there, with one tie. Boele led at most places in the south, around
Chatswood and Artarmon, and Kapterian at most places in the north,
around St Ives and Wahroonga.](reference/figures/README-map-1.png)

Each circle is a polling place, sized by its votes. The largest are
early voting centres. Boele led at 30 of the 34 places from Gordon
southwards, and Kapterian at 13 of the 21 to the north, where one more
was a tie. Postal votes are not on the map: they belong to the seat as a
whole, not to any polling place.

## Functions

### Results by seat

| Function | Description |
|----|----|
| [`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md) | First preference votes for every candidate, by type of vote |
| [`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md) | Votes for the last two candidates, which decide the seat |
| [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md) | Votes for Labor and for the Coalition, with the swing |
| [`get_swing()`](https://charlescoverdale.github.io/readaec/reference/get_swing.md) | The change between any two elections, and the seats that changed hands |
| [`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md) | Who won |
| [`get_candidates()`](https://charlescoverdale.github.io/readaec/reference/get_candidates.md) | Who stood, for the House or the Senate |
| [`get_turnout()`](https://charlescoverdale.github.io/readaec/reference/get_turnout.md) | How many were enrolled and how many voted |

### Results by polling place

| Function | Description |
|----|----|
| [`get_fp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_fp_by_booth.md) | First preference votes, for all states or some |
| [`get_tcp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tcp_by_booth.md) | Votes for the last two candidates |
| [`get_tpp_by_booth()`](https://charlescoverdale.github.io/readaec/reference/get_tpp_by_booth.md) | Votes for Labor and for the Coalition, with the swing |
| [`get_polling_places()`](https://charlescoverdale.github.io/readaec/reference/get_polling_places.md) | Name, address and coordinates |

### Elections covered and saved files

| Function | Description |
|----|----|
| [`list_elections()`](https://charlescoverdale.github.io/readaec/reference/list_elections.md) | The elections, their dates and the AEC’s numbers for them |
| [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md) | Delete the saved files |

### Good to know

- **When the AEC’s results site is down**, as it was in late December
  2026, every file turns into the AEC’s home page. `readaec` notices,
  and never saves that page. If you have a saved copy of the file, it is
  used, however old, with a warning that gives its date. If not, you get
  an error that says what could not be downloaded. The Internet Archive
  has copies of most files, and this line reads them instead:
  `options(readaec.base_url = "https://web.archive.org/web/2026id_/https://results.aec.gov.au")`
- **Files are saved** in `tools::R_user_dir("readaec", "cache")` and
  downloaded again after 30 days. During a count, `refresh = TRUE` gets
  the latest.
  [`?readaec`](https://charlescoverdale.github.io/readaec/reference/readaec-package.md)
  has the settings
- **Polling places hold about 80 per cent of the vote** in 2025. Postal,
  absent and other declaration votes are counted for the whole seat, so
  use
  [`get_fp()`](https://charlescoverdale.github.io/readaec/reference/get_fp.md),
  [`get_tcp()`](https://charlescoverdale.github.io/readaec/reference/get_tcp.md)
  and
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md)
  for totals
- **Leave out informal votes** before working out a share:
  `subset(get_fp(2025), formal)`
- **A two-party lead is not a win.**
  [`get_tpp()`](https://charlescoverdale.github.io/readaec/reference/get_tpp.md)
  sets Labor against the Coalition even in seats that an independent or
  the Greens won. The winner is in
  [`get_members_elected()`](https://charlescoverdale.github.io/readaec/reference/get_members_elected.md)
- **By-elections are not included.** Members elected are those chosen on
  the day of the general election
- **2004 has less.** Polling places have no coordinates, and the files
  do not say who held each seat before

## Academic references

- Goot, M. (2016). The transformation of Australian electoral analysis:
  the two-party preferred vote, origins, impacts, and critics.
  *Australian Journal of Politics & History*, 62(1), 59-86.
  [doi:10.1111/ajph.12208](https://doi.org/10.1111/ajph.12208). Where
  the two-party vote comes from, how it changed the way elections are
  read, and the criticisms made of it.
- Hayman, P. and Sheppard, J. (2026). Independents and minor parties. In
  *Landslide: The 2025 Australian Federal Election*, 321-339. ANU Press.
  [doi:10.22459/l.2026.15](https://doi.org/10.22459/l.2026.15). How
  candidates outside the major parties fared in 2025, and how they
  shaped the campaign.
- Forbes, J., Cook, D. and Hyndman, R. J. (2020). Spatial modelling of
  the two-party preferred vote in Australian federal elections:
  2001-2016. *Australian & New Zealand Journal of Statistics*, 62(2),
  168-185. [doi:10.1111/anzs.12292](https://doi.org/10.1111/anzs.12292).
  Which features of a seat’s population go with its two-party vote,
  allowing for neighbouring seats being alike.
- Fowler, A. (2013). Electoral and policy consequences of voter turnout:
  evidence from compulsory voting in Australia. *Quarterly Journal of
  Political Science*, 8(2), 159-182.
  [doi:10.1561/100.00012055](https://doi.org/10.1561/100.00012055).
  Finds that making voting compulsory raised turnout and Labor’s share
  of the vote.

## Related packages

| Package | What it adds |
|----|----|
| [ausPH](https://CRAN.R-project.org/package=ausPH) | Members, ministers, parties and two-candidate results from the Parliamentary Handbook |
| [scgElectionsAU](https://github.com/politica-ai/scgElectionsAU) | More of the AEC’s files: Senate, by-elections, the 2023 referendum, flows of preferences and donations |
| [eechidna](https://github.com/jforbes14/eechidna) | Results from 2001 to 2022 with census data for each seat |
| [strayr](https://github.com/runapp-aus/strayr) | Boundaries of electoral divisions, from the Australian Bureau of Statistics, for maps |
| [ozmaps](https://CRAN.R-project.org/package=ozmaps) | Simplified maps of Australia, including electoral divisions |
| [scrutineer](https://github.com/charlescoverdale/scrutineer) | Contests between three or four candidates, and margins that allow for them |
| [ausbudget](https://github.com/charlescoverdale/ausbudget) | Australian Government budget papers as tables |

## Licence

The package is under the MIT licence. The results are the AEC’s,
published under the [Creative Commons Attribution 4.0 International
Licence](https://www.aec.gov.au/footer/Copyright.htm). The AEC asks to
be credited as “© Commonwealth of Australia” with the year. This package
is not connected with the AEC or endorsed by it.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/readaec/issues).

## Keywords

Australia, federal election, Australian Electoral Commission, AEC, House
of Representatives, first preferences, two-party preferred,
two-candidate preferred, polling places, swing, turnout
