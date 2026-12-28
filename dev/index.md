# rasterpic

**rasterpic** places an image on a map using the bounding box of a
spatial object or a numeric coordinate vector. It returns a **terra**
`SpatRaster` object (see
[`?terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)).

Note

This package is stable and maintained on a best-effort basis. I
prioritize maintaining **CRAN** compatibility, fixing bugs and
preventing regressions over adding new features.

## Installation

Check the documentation for the development version at
<https://dieghernan.github.io/rasterpic/dev/>.

You can install the development version of **rasterpic** with:

``` r

# install.packages("pak")
pak::pak("dieghernan/rasterpic")
```

Alternatively, you can install **rasterpic** using
[**r-universe**](https://dieghernan.r-universe.dev/rasterpic):

``` r

# Install rasterpic in R.
install.packages(
  "rasterpic",
  repos = c(
    "https://dieghernan.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

## Usage

[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)
can geotag an image using several spatial input classes:

- **sf** classes: `sf`, `sfc`, `sfg` and `bbox`.
- **terra** classes: `SpatRaster`, `SpatVector` and `SpatExtent`.
- **stars** class: `stars`.
- A numeric coordinate vector of the form `c(xmin, ymin, xmax, ymax)`.

[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)
is an S3 generic. All supported inputs provide a bounding box. For `sf`,
`sfc`, `sfg` and `SpatVector` inputs, you can also set `mask = TRUE` to
keep the part of the image inside the geometry.

This example uses an **sf** object:

``` r

library(rasterpic)
library(sf)
library(terra)

# Use the flag of the United Kingdom.
img <- system.file("img/UK_flag.png", package = "rasterpic")
uk <- read_sf(system.file("gpkg/UK.gpkg", package = "rasterpic"))

class(uk)
#> [1] "sf"         "tbl_df"     "tbl"        "data.frame"

# Geotag the image.
uk_flag <- rasterpic_img(uk, img)

uk_flag
#> class       : SpatRaster
#> size        : 400, 800, 3  (nrow, ncol, nlyr)
#> resolution  : 5398.319, 5398.319  (x, y)
#> extent      : -2542183, 1776472, 6430573, 8589900  (xmin, xmax, ymin, ymax)
#> coord. ref. : WGS 84 / Pseudo-Mercator (EPSG:3857)
#> source(s)   : memory
#> colors rgb  : 1, 2, 3
#> names       :   r,   g,   b
#> min values  :   0,  14,  35
#> max values  : 255, 255, 255

# Plot with ggplot2 and tidyterra.
library(tidyterra)
library(ggplot2)

autoplot(uk_flag) +
  geom_sf(data = uk, color = alpha("blue", 0.5))
```

![Example using rasterpic with the UK
flag.](reference/figures/README-example-basic-1.png)

You can also adjust the expansion, alignment, cropping and masking
options:

``` r

# Align, crop and mask the image.
uk_flag2 <- rasterpic_img(uk, img, halign = 0.2, crop = TRUE, mask = TRUE)

autoplot(uk_flag2) +
  geom_sf(data = uk, fill = NA)
```

![UK flag masked to the country shape using
rasterpic.](reference/figures/README-align-crop-mask-1.png)

## Supported image formats

**rasterpic** can read the following image formats:

- PNG files (`png`).
- JPEG files (`jpeg`/`jpg`).
- TIFF files (`tiff`/`tif`).

## Contributing

Report bugs in the [issue
tracker](https://github.com/dieghernan/rasterpic/issues) and see the
[contributing
guide](https://dieghernan.github.io/rasterpic/CONTRIBUTING.html) before
proposing changes.

## Citation

Hernangómez D (2026). *rasterpic: Convert Images to Spatially Referenced
SpatRaster Objects*.
[doi:10.32614/CRAN.package.rasterpic](https://doi.org/10.32614/CRAN.package.rasterpic).
<https://dieghernan.github.io/rasterpic/>.

A **BibTeX** entry for **LaTeX** users is:

``` R
@Manual{R-rasterpic,
  title = {{rasterpic}: Convert Images to Spatially Referenced {SpatRaster} Objects},
  doi = {10.32614/CRAN.package.rasterpic},
  author = {Diego Hernangómez},
  year = {2026},
  version = {1.0.0.9000},
  url = {https://dieghernan.github.io/rasterpic/},
  abstract = {Convert digital images to spatially referenced SpatRaster objects, as defined by the terra package, using coordinates from supported spatial input classes. Supported inputs include numeric coordinate vectors and objects from the sf, terra and stars packages. The main function is an S3 generic, allowing other packages to extend support to additional spatial classes.},
}
```
