#' Geotag an image as a `SpatRaster`
#'
#' @description
#' Geotag an image and return a [`SpatRaster`][terra::rast] using coordinates
#' from a supported spatial input class.
#'
#' `rasterpic_img()` is an S3 generic. See **S3 methods** for supported input
#' classes.
#'
#' @details
#' `vignette("rasterpic", package = "rasterpic")` explains the effect of
#' parameters `halign`, `valign`, `expand`, `crop` and `mask` with examples.
#'
#' ## S3 methods
#'
#' All methods share the parameters, return value and examples documented on
#' this page. \CRANpkg{rasterpic} groups them by input behavior:
#'
#' - Vector methods for the \CRANpkg{sf} classes [`sf`][sf::st_sf],
#'   [`sfc`][sf::st_sfc] and [`sfg`][sf::st] and the \CRANpkg{terra} class
#'   [`SpatVector`][terra::vect] can mask the image to the input shape.
#' - Extent-like methods for [`bbox`][sf::st_bbox], numeric coordinate vectors,
#'   the \CRANpkg{stars} class [`stars`][stars::st_as_stars] and the
#'   \CRANpkg{terra} classes [`SpatRaster`][terra::rast] and
#'   [`SpatExtent`][terra::ext] use the input bounding box.
#' - The default method reports unsupported classes. Other packages can provide
#'   methods for additional spatial classes.
#'
#' ## CRS
#'
#' This function preserves the CRS of `x` when applicable. Use a projected CRS
#' for best results. If the CRS is geographic, the function issues a warning
#' and treats longitude and latitude as planar coordinates.
#'
#' `crs` can be in WKT format, as an `"authority:number"` code such as
#' `"EPSG:4326"` or as a PROJ-string such as `"+proj=utm +zone=12"`. It can also
#' be retrieved with:
#'
#' - [`sf::st_crs(25830)$wkt`][sf::st_crs()].
#' - [terra::crs()].
#' - [tidyterra::pull_crs()].
#'
#' See the **Value** and **Notes** sections in [terra::crs()].
#'
#' @param x A spatial object or a numeric vector of four finite coordinates in
#'   `c(xmin, ymin, xmax, ymax)` order, with `xmax > xmin` and `ymax > ymin`.
#'   See **S3 methods** for supported classes.
#'
#' @param img A local image path or an HTTP or HTTPS URL, for example
#'   `"https://i.imgur.com/6yHmlwT.jpeg"`. Use a lowercase file extension
#'   (`png`, `jpg`, `jpeg`, `tif` or `tiff`).
#'
#' @param halign A number between `0` and `1` giving the horizontal alignment of
#'   `img` relative to `x`. `0` aligns `img` with the left edge of `x`, `1`
#'   aligns it with the right edge and `0.5` centers it horizontally.
#'
#' @param valign A number between `0` and `1` giving the vertical alignment of
#'   `img` relative to `x`. `0` aligns `img` with the bottom edge of `x`, `1`
#'   aligns it with the top edge and `0.5` centers it vertically.
#'
#' @param expand A nonnegative expansion factor for the bounding box of `x`.
#'   Each side is extended by `expand` times the shorter dimension of the
#'   bounding box. `0` adds no expansion. See **Details**.
#'
#' @param crop Logical. Should the raster be cropped to the (expanded) bounding
#'   box of `x`? See **Details**.
#'
#' @param mask Logical for vector methods. Should the raster be
#'   [masked][terra::mask] to the shape of `x`? See **Details**.
#'
#' @param inverse Logical. Only used when `mask = TRUE`. If `TRUE`, areas
#'   covered by `x` are masked instead of areas outside `x`.
#'
#' @param crs Character string describing a CRS. This parameter only applies
#'   when `x` is a [`SpatExtent`][terra::ext], [`sfg`][sf::st],
#'   [`bbox`][sf::st_bbox] or a numeric coordinate vector. For `bbox` objects,
#'   `crs` supplies a missing CRS. An existing CRS takes precedence. See the
#'   **CRS** section.
#'
#' @param ... Further arguments passed to methods.
#'
#' @returns
#' A [`SpatRaster`][terra::rast] object containing the image layers of `img`:
#'
#' - For images with at least three layers, the first three layers are named
#'   `"r"`, `"g"` and `"b"`. The fourth layer, if present, is named `"alpha"`.
#'   These names reflect layer positions.
#' - The result preserves any existing [RGB specification][terra::RGB]. If
#'   the image lacks one, the result uses layers 1, 2 and 3 for red, green
#'   and blue, respectively.
#' - Images with fewer than three layers trigger a warning and return a raster
#'   without an RGB specification.
#'
#' @seealso
#' `vignette("rasterpic", package = "rasterpic")` for examples.
#'
#' From \CRANpkg{sf}:
#'
#' - [sf::st_crs()].
#' - [sf::st_bbox()].
#' - `vignette("sf1", package = "sf")` to understand how \CRANpkg{sf} organizes
#'   \R objects.
#'
#' From \CRANpkg{stars}:
#'
#' - [stars::st_as_stars()].
#'
#' From \CRANpkg{terra}:
#'
#' - [terra::vect()], [terra::rast()] and [terra::ext()].
#' - [terra::mask()].
#' - [terra::crs()].
#' - [terra::RGB()].
#'
#' For plotting:
#'
#' - [terra::plot()] and [terra::plotRGB()].
#' - [tidyterra::autoplot.SpatRaster()] and
#'   [tidyterra::geom_spatraster_rgb()] with \CRANpkg{ggplot2}.
#' - \CRANpkg{tmap}, \CRANpkg{mapsf} and \CRANpkg{maptiles}.
#'
#' @family geotagging
#' @encoding UTF-8
#' @export
#'
#' @examples
#' \donttest{
#' library(sf)
#' library(terra)
#' library(ggplot2)
#' library(tidyterra)
#'
#' x_path <- system.file("gpkg/UK.gpkg", package = "rasterpic")
#' x <- st_read(x_path, quiet = TRUE)
#' img <- system.file("img/vertical.png", package = "rasterpic")
#'
#' # Use the default configuration.
#' ex1 <- rasterpic_img(x, img)
#'
#' ex1
#'
#' autoplot(ex1) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5)
#'
#' # Expand the bounding box.
#' ex2 <- rasterpic_img(x, img, expand = 0.5)
#'
#' autoplot(ex2) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5)
#'
#' # Align the image to the left edge.
#' ex3 <- rasterpic_img(x, img, halign = 0)
#'
#' autoplot(ex3) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
#'   labs(title = "Align")
#'
#' # Crop to the bounding box.
#' ex4 <- rasterpic_img(x, img, crop = TRUE)
#'
#' autoplot(ex4) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
#'   labs(title = "Crop")
#'
#' # Mask to the vector shape.
#' ex5 <- rasterpic_img(x, img, mask = TRUE)
#'
#' autoplot(ex5) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
#'   labs(title = "Mask")
#'
#' # Mask inside the vector shape.
#' ex6 <- rasterpic_img(x, img, mask = TRUE, inverse = TRUE)
#'
#' autoplot(ex6) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
#'   labs(title = "Mask Inverse")
#'
#' # Combine cropping and inverse masking.
#' ex7 <- rasterpic_img(x, img, crop = TRUE, mask = TRUE, inverse = TRUE)
#'
#' autoplot(ex7) +
#'   geom_sf(data = x, fill = NA, color = "white", linewidth = 0.5) +
#'   labs(title = "Combine")
#' }
rasterpic_img <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
) {
  UseMethod("rasterpic_img")
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.default <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
) {
  # Report unsupported S3 classes.
  class_name <- paste0(class(x), collapse = ".") # nolint
  cli::cli_abort(paste0(
    "S3 method {.fun rasterpic_img} is not implemented for",
    " {.cls {class_name}} objects."
  ))
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.sf <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
) {
  crs <- sf::st_crs(x)

  x <- terra::vect(x)

  if (is.na(crs)) {
    terra::crs(x) <- ""
  }

  rasterpic_img(
    x,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    mask = mask,
    inverse = inverse
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.sfc <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
) {
  x <- sf::st_as_sf(x)

  rasterpic_img(
    x,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    mask = mask,
    inverse = inverse
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.sfg <- function(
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
) {
  rpic_check_crs(crs, call = call("rasterpic_img"))

  if (any(is.null(crs), is.na(crs))) {
    crs <- NA
  }
  x <- sf::st_sfc(x)
  x <- sf::st_sf(x)
  sf::st_crs(x) <- crs
  rasterpic_img(
    x,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    mask = mask,
    inverse = inverse
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.stars <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
) {
  box <- unname(sf::st_bbox(x))
  crs <- sf::st_crs(x)$wkt

  rasterpic_img_impl(
    box = box,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    crs = crs
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.bbox <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
) {
  rpic_check_crs(crs, call = call("rasterpic_img"))

  x <- sf::st_as_sfc(x)

  crs_orig <- sf::st_crs(x)
  if (is.na(crs_orig)) {
    sf::st_crs(x) <- unique(c(crs, NA))[1]
  }

  rasterpic_img(
    x,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.numeric <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
) {
  rpic_check_bbox(x, "x", call = call("rasterpic_img"))

  rasterpic_img_impl(
    box = x,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    crs = crs
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.SpatRaster <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...
) {
  processed <- rpic_input_spat(x)

  box <- processed$box
  crs <- processed$crs

  rasterpic_img_impl(
    box = box,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    crs = crs
  )
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.SpatVector <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  mask = FALSE,
  inverse = FALSE
) {
  call <- call("rasterpic_img")
  rpic_check_bool(mask, "mask", call = call)
  rpic_check_bool(inverse, "inverse", call = call)

  processed <- rpic_input_spat(x)

  box <- processed$box
  x <- processed$x
  crs <- processed$crs

  new_rast <- rasterpic_img_impl(
    box = box,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    crs = crs
  )

  # Mask the raster when requested. ----

  if (mask) {
    # Match the vector CRS to the output raster.
    terra::crs(x) <- terra::crs(new_rast)
    new_rast <- terra::mask(new_rast, x, inverse = inverse)
  }

  add_rgb_channels(new_rast)
}

#' @rdname rasterpic_img
#' @export
rasterpic_img.SpatExtent <- function(
  x,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  ...,
  crs = NULL
) {
  box <- c(terra::xmin(x), terra::ymin(x), terra::xmax(x), terra::ymax(x))

  rasterpic_img_impl(
    box = box,
    img = img,
    halign = halign,
    valign = valign,
    expand = expand,
    crop = crop,
    crs = crs
  )
}

#' Read and position an image for the [rasterpic_img()] methods
#'
#' @inheritParams rpic_expand_box
#' @inheritParams rasterpic_img
#' @param ... Unused.
#' @returns A georeferenced `SpatRaster`, optionally cropped to the expanded
#'   bounding box before any vector mask is applied.
#' @noRd
rasterpic_img_impl <- function(
  box,
  img,
  halign = 0.5,
  valign = 0.5,
  expand = 0,
  crop = FALSE,
  crs = NULL,
  ...
) {
  call <- call("rasterpic_img")

  # Validate inputs.
  rpic_check_img(img, call = call)
  rpic_check_unit_interval(halign, "halign", call = call)
  rpic_check_unit_interval(valign, "valign", call = call)
  rpic_check_expand(expand, call = call)
  rpic_check_bool(crop, "crop", call = call)
  rpic_check_crs(crs, call = call)

  # Normalize missing CRS values.
  crs <- rpic_crs(crs)

  if (!nzchar(crs)) {
    cli::cli_alert_info("No CRS was supplied via {.arg crs}.")
  } else if (terra::is.lonlat(crs, warn = FALSE)) {
    cli::cli_warn(
      "{.arg x} uses geographic coordinates. Treating them as planar."
    )
  }

  # A. Read the `img` file. ----
  rast <- rpic_read(img, crs, call = call)

  # Warn when the image does not have the expected number of layers.
  if (terra::nlyr(rast) < 3) {
    n_layers <- terra::nlyr(rast) # nolint
    cli::cli_warn(paste0(
      "The file supplied to {.arg img} has {.val {n_layers}} layer{?s}, not ",
      "{.val {3}} or {.val {4}}. The result will not have an RGB specification."
    ))
  }

  # B. Geotag the image. ----
  placement <- rpic_place_extent(
    box = box,
    rast = rast,
    halign = halign,
    valign = valign,
    expand = expand
  )

  # Copy the raster before updating its extent.
  new_rast <- rast
  terra::ext(new_rast) <- terra::ext(placement$ext)

  # C. Optionally crop. ----
  new_rast <- rpic_crop(crop, placement$box_marg, new_rast)

  add_rgb_channels(new_rast)
}

#' Set image layer names and supply a missing RGB specification
#'
#' @param new_rast A `SpatRaster` containing the image layers.
#' @returns A `SpatRaster` with the first three layers named `r`, `g` and `b`
#'   and the fourth named `alpha` if present. Rasters with fewer than three
#'   layers pass through unchanged.
#' @noRd
add_rgb_channels <- function(new_rast) {
  # Assign RGB if there are at least 3 layers and no RGB specification.
  if (terra::nlyr(new_rast) >= 3) {
    if (!terra::has.RGB(new_rast)) {
      terra::RGB(new_rast) <- c(1, 2, 3)
    }

    # Rename RGB channels.
    nms <- names(new_rast)
    nms[c(1, 2, 3)] <- c("r", "g", "b")

    if (length(nms) >= 4) {
      nms[4] <- "alpha"
    }
    names(new_rast) <- nms
  }

  new_rast
}
