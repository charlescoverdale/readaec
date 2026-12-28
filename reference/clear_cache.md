# Delete the saved AEC files

Deletes the files that readaec has saved on this computer. The next call
downloads them again.

## Usage

``` r
clear_cache()
```

## Value

Nothing. It says how many files were deleted.

## Details

A saved file is used for 30 days and then downloaded again. Set
`options(readaec.cache_ttl = )` to a different number of hours to change
this, or pass `refresh = TRUE` to any function that downloads to get a
new copy now. The folder can be changed with
`options(readaec.cache_dir = )`. In a folder of your own, only files
that readaec downloaded are deleted.

Think before deleting them while the AEC's results site is offline: the
saved copies are what the package falls back on.

## Examples

``` r
op <- options(readaec.cache_dir = file.path(tempdir(), "readaec"))
clear_cache()
#> Deleted 0 saved files.
options(op)
```
