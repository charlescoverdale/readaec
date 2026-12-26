# readaec: Australian federal election results

Downloads results from the Australian Electoral Commission (AEC) and
returns them as tables with the same column names for every election:
the House of Representatives and Senate from 2004, by-elections from
2008 and the 2023 referendum.

## Source

The data are the AEC's, published under the Creative Commons Attribution
4.0 International Licence:
<https://www.aec.gov.au/footer/Copyright.htm>. The AEC asks to be
credited as the author. This package is not connected with the AEC or
endorsed by it.

## Column names

The columns that say where and who have one name in every table:
`state`, `division`, `division_id`, `pollingplace`, `pollingplaceid`,
`candidateid`, `surname`, `given_name`, `party` and `party_name`. So
tables can be stacked across elections or joined to each other. The AEC
gives candidates new numbers at each election, and gives some divisions
a new number when their boundaries change, so join on numbers within an
election and on names across them.

## When the AEC's results site is offline

The AEC sometimes takes its results site offline and sends every visitor
to its home page, as it did in late December 2026. The functions then
use a copy saved earlier, however old, and say so. Without one they stop
with an error.

The Internet Archive holds copies of most of the files. To read from
there instead:

    options(readaec.base_url = "https://web.archive.org/web/2026id_/https://results.aec.gov.au")

Set the option back to `NULL` afterwards. Archived files are the AEC's
as they stood on the day they were copied.

## Options

- `readaec.cache_dir`:

  Folder for saved files. The default is the one from
  `tools::R_user_dir("readaec", "cache")`. See
  [`clear_cache()`](https://charlescoverdale.github.io/readaec/reference/clear_cache.md).

- `readaec.cache_ttl`:

  Hours before a saved file is downloaded again. The default is 720,
  which is 30 days.

- `readaec.base_url`:

  Address the files are downloaded from.

## See also

Useful links:

- <https://charlescoverdale.github.io/readaec/>

- <https://github.com/charlescoverdale/readaec>

- Report bugs at <https://github.com/charlescoverdale/readaec/issues>

## Author

**Maintainer**: Charles Coverdale <charlesfcoverdale@gmail.com>
([ORCID](https://orcid.org/0009-0005-0405-6153))

Authors:

- Charles Coverdale <charlesfcoverdale@gmail.com>
  ([ORCID](https://orcid.org/0009-0005-0405-6153))
