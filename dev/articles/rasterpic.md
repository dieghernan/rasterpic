# Get started

Getting started with **rasterpic** is straightforward: you need an image
file (`png`, `jpeg`/`jpg` or `tiff`/`tif`) and an object of a supported
spatial class, such as those from the **sf**, **terra** or **stars**
packages.

## Basic usage

This example geotags an image using the shape of Austria:

``` r

library(sf)
library(terra)
library(rasterpic)

# Load plotting packages.
library(tidyterra)
library(ggplot2)

# Set the spatial object and image.
x <- read_sf(system.file("gpkg/austria.gpkg", package = "rasterpic"))
img <- system.file("img/vertical.png", package = "rasterpic")

# Geotag the image.
default <- rasterpic_img(x, img)

autoplot(default) +
  geom_sf(data = x)
```

![Map with longitude on the horizontal axis and latitude on the vertical
axis. A portrait photograph of a one-way sign is centered behind the
gray silhouette of Austria. The photograph extends above and below the
country to preserve its proportions.
](rasterpic_files/figure-html/fig-setup-1.png)

Figure 1: Image geotagged with the coordinates of Austria.

## Options

[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)
provides options for expansion, alignment, cropping and masking.

### Expansion

Set `expand` to a fraction of the shorter dimension of the bounding box.
For example, if the box is 10 units wide and 20 units tall, `expand = 1`
adds 10 units on each side:

``` r

expand <- rasterpic_img(x, img, expand = 1)

autoplot(expand) +
  geom_sf(data = x)
```

![Map with longitude on the horizontal axis and latitude on the vertical
axis. A portrait photograph of a one-way sign is centered behind the
gray silhouette of Austria. The expanded photograph extends beyond the
country on all four sides.
](rasterpic_files/figure-html/fig-expand-1.png)

Figure 2: Example image expansion.

### Alignment

The `halign` and `valign` arguments control the alignment of the image
relative to the spatial extent:

``` r

bottom <- rasterpic_img(x, img, valign = 0)

autoplot(bottom) +
  geom_sf(data = x)
```

![Map with longitude on the horizontal axis and latitude on the vertical
axis. A portrait photograph of a one-way sign sits behind the gray
silhouette of Austria. The bottom edge of the photograph aligns with the
southern edge of the country, leaving the extra image height above it.
](rasterpic_files/figure-html/fig-bottom-1.png)

Figure 3: Example image alignment.

### Crop and mask

Set `crop = TRUE` to crop the raster to the bounding box of `x`,
including any expansion. Set `mask = TRUE` to keep the image inside the
geometry. To keep the image outside the geometry, use `inverse = TRUE`
together with `mask = TRUE`. The following examples combine cropping
with each type of mask:

``` r

mask <- rasterpic_img(x, img, crop = TRUE, mask = TRUE)

autoplot(mask)

maskinverse <- rasterpic_img(x, img, crop = TRUE, mask = TRUE, inverse = TRUE)

autoplot(maskinverse)
```

![Map with longitude and latitude axes. A photograph of a one-way sign
is visible only inside the silhouette of Austria, with the area outside
the country left blank. ](rasterpic_files/figure-html/fig-mask-1.png)

Figure 4: Example masked image.

![Map with longitude and latitude axes. A photograph of a one-way sign
fills the rectangular extent around Austria, while the country
silhouette is blank. The inverse mask retains the image outside the
country. ](rasterpic_files/figure-html/fig-mask-2.png)

Figure 5: Example inversely masked image.

## Supported spatial input classes

[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)
supports the following spatial input classes:

- **sf** classes: `sf`, `sfc`, `sfg` and `bbox`.
- **terra** classes: `SpatRaster`, `SpatVector` and `SpatExtent`.
- **stars** class: `stars`.
- A numeric coordinate vector of the form `c(xmin, ymin, xmax, ymax)`.

[`rasterpic_img()`](https://dieghernan.github.io/rasterpic/dev/reference/rasterpic_img.md)
is an S3 generic. All supported inputs provide a bounding box. For `sf`,
`sfc`, `sfg` and `SpatVector` inputs, you can also set `mask = TRUE` to
keep the part of the image inside the geometry.

## Supported image formats

**rasterpic** can read the following image formats:

- PNG files (`png`).
- JPEG files (`jpeg`/`jpg`).
- TIFF files (`tiff`/`tif`).
