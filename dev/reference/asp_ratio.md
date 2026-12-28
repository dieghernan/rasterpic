# Compute the aspect ratio of spatial input

For a `SpatRaster`, divide the number of columns by the number of rows.
For other inputs, divide the bounding box width by its height.

## Usage

``` r
asp_ratio(x)
```

## Arguments

- x:

  A
  [`SpatRaster`](https://rspatial.github.io/terra/reference/rast.html),
  an [`sf`](https://r-spatial.github.io/sf/reference/sf.html) or
  [`sfc`](https://r-spatial.github.io/sf/reference/sfc.html) object or a
  numeric vector of length 4 with coordinates
  `c(xmin, ymin, xmax, ymax)`, as created by
  [`sf::st_bbox()`](https://r-spatial.github.io/sf/reference/st_bbox.html).

## Value

A [`numeric`](https://rdrr.io/r/base/numeric.html) scalar giving the
aspect ratio.

## See also

Other image geotagging tools:
[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)

## Examples

``` r
# \donttest{
library(terra)

x <- rast(system.file("tiff/elev.tiff", package = "rasterpic"))
plot(x)

asp_ratio(x)
#> [1] 2.34375
# }
```
