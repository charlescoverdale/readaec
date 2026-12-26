# Clear the local AEC data cache

Deletes the files that readaec has saved on this computer. The next call
downloads them again.

## Usage

``` r
clear_cache()
```

## Value

Invisibly returns `NULL`. Called for its side effect of deleting saved
files.

## Details

A saved file is used for 30 days and then downloaded again. Set
`options(readaec.cache_ttl = )` to a different number of hours to change
this, or pass `refresh = TRUE` to any download function to force a fresh
copy. The folder can be changed with `options(readaec.cache_dir = )`.

In a folder set with `options(readaec.cache_dir = )`, only files that
readaec downloaded are deleted. Anything else there is left alone.

Think before clearing the cache while the AEC's results site is offline:
the saved copies are what the package falls back on.

## Examples

``` r
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
clear_cache()
#> Cleared 0 cached files.
options(op)
```
