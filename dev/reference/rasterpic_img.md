# Geotag an image as a `SpatRaster`

Geotag an image and return a
[`SpatRaster`](https://rspatial.github.io/terra/reference/rast.html)
using coordinates from a supported spatial input class.

`rasterpic_img()` is an S3 generic. See **S3 methods** for supported
input classes.

## Usage

``` r
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
)

# Default S3 method
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
)

# S3 method for class 'sf'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
)

# S3 method for class 'sfc'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
)

# S3 method for class 'sfg'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE,
  crs = NULL
)

# S3 method for class 'stars'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
)

# S3 method for class 'bbox'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
)

# S3 method for class 'numeric'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
)

# S3 method for class 'SpatRaster'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
)

# S3 method for class 'SpatVector'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
)

# S3 method for class 'SpatExtent'
rasterpic_img(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
)
```

## Arguments

- x:

  A spatial object or a numeric vector of four finite coordinates in
  `c(xmin, ymin, xmax, ymax)` order, with `xmax > xmin` and
  `ymax > ymin`. See **S3 methods** for supported classes.

- img:

  A local image path or an HTTP or HTTPS URL, for example
  `"https://i.imgur.com/6yHmlwT.jpeg"`. Use a lowercase file extension
  (`png`, `jpg`, `jpeg`, `tif` or `tiff`).

- halign:

  A number between `0` and `1` giving the horizontal alignment of `img`
  relative to `x`. `0` aligns `img` with the left edge of `x`, `1`
  aligns it with the right edge and `0.5` centers it horizontally.

- valign:

  A number between `0` and `1` giving the vertical alignment of `img`
  relative to `x`. `0` aligns `img` with the bottom edge of `x`, `1`
  aligns it with the top edge and `0.5` centers it vertically.

- expand:

  A nonnegative expansion factor for the bounding box of `x`. Each side
  is extended by `expand` times the shorter dimension of the bounding
  box. `0` adds no expansion. See **Details**.

- crop:

  Logical. Should the raster be cropped to the (expanded) bounding box
  of `x`? See **Details**.

- ...:

  Further arguments passed to methods.

- mask:

  Logical for vector methods. Should the raster be
  [masked](https://rspatial.github.io/terra/reference/mask.html) to the
  shape of `x`? See **Details**.

- inverse:

  Logical. Only used when `mask = TRUE`. If `TRUE`, areas covered by `x`
  are masked instead of areas outside `x`.

- crs:

  Character string describing a CRS. This parameter only applies when
  `x` is a
  [`SpatExtent`](https://rspatial.github.io/terra/reference/ext.html),
  [`sfg`](https://r-spatial.github.io/sf/reference/st.html),
  [`bbox`](https://r-spatial.github.io/sf/reference/st_bbox.html) or a
  numeric coordinate vector. For `bbox` objects, `crs` supplies a
  missing CRS. An existing CRS takes precedence. See the **CRS**
  section.

## Value

A [`SpatRaster`](https://rspatial.github.io/terra/reference/rast.html)
object containing the image layers of `img`:

- For images with at least three layers, the first three layers are
  named `"r"`, `"g"` and `"b"`. The fourth layer, if present, is named
  `"alpha"`. These names reflect layer positions.

- The result preserves any existing [RGB
  specification](https://rspatial.github.io/terra/reference/RGB.html).
  If the image lacks one, the result uses layers 1, 2 and 3 for red,
  green and blue, respectively.

- Images with fewer than three layers trigger a warning and return a
  raster without an RGB specification.

## Details

[`vignette("rasterpic", package = "rasterpic")`](https://dieghernan.github.io/rasterpic/dev/articles/rasterpic.md)
explains the effect of parameters `halign`, `valign`, `expand`, `crop`
and `mask` with examples.

### S3 methods

All methods share the parameters, return value and examples documented
on this page. [rasterpic](https://CRAN.R-project.org/package=rasterpic)
groups them by input behavior:

- Vector methods for the [sf](https://CRAN.R-project.org/package=sf)
  classes [`sf`](https://r-spatial.github.io/sf/reference/sf.html),
  [`sfc`](https://r-spatial.github.io/sf/reference/sfc.html) and
  [`sfg`](https://r-spatial.github.io/sf/reference/st.html) and the
  [terra](https://CRAN.R-project.org/package=terra) class
  [`SpatVector`](https://rspatial.github.io/terra/reference/vect.html)
  can mask the image to the input shape.

- Extent-like methods for
  [`bbox`](https://r-spatial.github.io/sf/reference/st_bbox.html),
  numeric coordinate vectors, the
  [stars](https://CRAN.R-project.org/package=stars) class
  [`stars`](https://r-spatial.github.io/stars/reference/st_as_stars.html)
  and the [terra](https://CRAN.R-project.org/package=terra) classes
  [`SpatRaster`](https://rspatial.github.io/terra/reference/rast.html)
  and
  [`SpatExtent`](https://rspatial.github.io/terra/reference/ext.html)
  use the input bounding box.

- The default method reports unsupported classes. Other packages can
  provide methods for additional spatial classes.

### CRS

This function preserves the CRS of `x` when applicable. Use a projected
CRS for best results. If the CRS is geographic, the function issues a
warning and treats longitude and latitude as planar coordinates.

`crs` can be in WKT format, as an `"authority:number"` code such as
`"EPSG:4326"` or as a PROJ-string such as `"+proj=utm +zone=12"`. It can
also be retrieved with:

- [`sf::st_crs(25830)$wkt`](https://r-spatial.github.io/sf/reference/st_crs.html).

- [`terra::crs()`](https://rspatial.github.io/terra/reference/crs.html).

- [`tidyterra::pull_crs()`](https://dieghernan.github.io/tidyterra/reference/pull_crs.html).

See the **Value** and **Notes** sections in
[`terra::crs()`](https://rspatial.github.io/terra/reference/crs.html).

## See also

[`vignette("rasterpic", package = "rasterpic")`](https://dieghernan.github.io/rasterpic/dev/articles/rasterpic.md)
for examples.

From [sf](https://CRAN.R-project.org/package=sf):

- [`sf::st_crs()`](https://r-spatial.github.io/sf/reference/st_crs.html).

- [`sf::st_bbox()`](https://r-spatial.github.io/sf/reference/st_bbox.html).

- [`vignette("sf1", package = "sf")`](https://r-spatial.github.io/sf/articles/sf1.html)
  to understand how [sf](https://CRAN.R-project.org/package=sf)
  organizes R objects.

From [stars](https://CRAN.R-project.org/package=stars):

- [`stars::st_as_stars()`](https://r-spatial.github.io/stars/reference/st_as_stars.html).

From [terra](https://CRAN.R-project.org/package=terra):

- [`terra::vect()`](https://rspatial.github.io/terra/reference/vect.html),
  [`terra::rast()`](https://rspatial.github.io/terra/reference/rast.html)
  and
  [`terra::ext()`](https://rspatial.github.io/terra/reference/ext.html).

- [`terra::mask()`](https://rspatial.github.io/terra/reference/mask.html).

- [`terra::crs()`](https://rspatial.github.io/terra/reference/crs.html).

- [`terra::RGB()`](https://rspatial.github.io/terra/reference/RGB.html).

For plotting:

- [`terra::plot()`](https://rspatial.github.io/terra/reference/plot.html)
  and
  [`terra::plotRGB()`](https://rspatial.github.io/terra/reference/plotRGB.html).

- [`tidyterra::autoplot.SpatRaster()`](https://dieghernan.github.io/tidyterra/reference/autoplot.Spat.html)
  and
  [`tidyterra::geom_spatraster_rgb()`](https://dieghernan.github.io/tidyterra/reference/geom_spatraster_rgb.html)
  with [ggplot2](https://CRAN.R-project.org/package=ggplot2).

- [tmap](https://CRAN.R-project.org/package=tmap),
  [mapsf](https://CRAN.R-project.org/package=mapsf) and
  [maptiles](https://CRAN.R-project.org/package=maptiles).

Other image geotagging tools:
[`asp_ratio()`](https://dieghernan.github.io/rasterpic/dev/reference/asp_ratio.md)

## Examples

``` r
# \donttest{
library(sf)
#> Linking to GEOS 3.14.1, GDAL 3.12.2, PROJ 9.7.1; sf_use_s2() is TRUE
library(terra)
library(ggplot2)
library(tidyterra)
#> 
#> Attaching package: ‘tidyterra’
#> The following object is masked from ‘package:stats’:
#> 
#>     filter

x_path <- system.file("gpkg/UK.gpkg", package = "rasterpic")
x <- st_read(x_path, quiet = TRUE)
img <- system.file("img/vertical.png", package = "rasterpic")

# Use the default configuration.
ex1 <- rasterpic_img(x, img)

ex1
#> class       : SpatRaster
#> size        : 333, 250, 3  (nrow, ncol, nlyr)
#> resolution  : 6484.467, 6484.467  (x, y)
#> extent      : -1193414, 427703.2, 6430573, 8589900  (xmin, xmax, ymin, ymax)
#> coord. ref. : WGS 84 / Pseudo-Mercator (EPSG:3857)
#> source(s)   : memory
#> colors rgb  : 1, 2, 3
#> names       :   r,   g,   b
#> min values  :  15,   8,   4
#> max values  : 254, 255, 254

autoplot(ex1) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5)


# Expand the bounding box.
ex2 <- rasterpic_img(x, img, expand = 0.5)

autoplot(ex2) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5)


# Align the image to the left edge.
ex3 <- rasterpic_img(x, img, halign = 0)

autoplot(ex3) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
  labs(title = "Align")


# Crop to the bounding box.
ex4 <- rasterpic_img(x, img, crop = TRUE)

autoplot(ex4) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
  labs(title = "Crop")


# Mask to the vector shape.
ex5 <- rasterpic_img(x, img, mask = TRUE)

autoplot(ex5) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
  labs(title = "Mask")


# Mask inside the vector shape.
ex6 <- rasterpic_img(x, img, mask = TRUE, inverse = TRUE)

autoplot(ex6) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
  labs(title = "Mask Inverse")


# Combine cropping and inverse masking.
ex7 <- rasterpic_img(x, img, crop = TRUE, mask = TRUE, inverse = TRUE)

autoplot(ex7) +
  geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
  labs(title = "Combine")

# }
```
