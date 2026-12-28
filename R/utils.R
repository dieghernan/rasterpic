#' Crop a placed raster to the expanded bounding box
#'
#' @param crop Whether to crop the raster.
#' @param box_marg Expanded bounds in `c(xmin, ymin, xmax, ymax)` order.
#' @param new_rast A placed `SpatRaster`.
#' @returns The cropped raster if `crop` is true or the input raster otherwise.
#' @noRd
rpic_crop <- function(crop, box_marg, new_rast) {
  if (crop) {
    crop_extent <- terra::ext(box_marg[c(1, 3, 2, 4)])
    new_rast <- terra::crop(new_rast, crop_extent)
  }

  new_rast
}

#' Read an image and assign the target CRS
#'
#' @param img A local image path or an HTTP or HTTPS URL.
#' @param crs The target coordinate reference system (CRS).
#' @param call The call to show in error messages.
#' @returns A `SpatRaster` with the supplied CRS.
#' @noRd
rpic_read <- function(img, crs = NA, call = NULL) {
  img <- rpic_local_img(img, call = call)
  rpic_check_img_ext(img, call = call)

  ext <- tools::file_ext(img)

  if (ext == "png") {
    rast <- rpic_read_png(img)
  } else {
    rast <- rpic_read_raster_img(img)
  }

  terra::crs(rast) <- crs
  rast
}

#' Resolve an image path or download a remote image
#'
#' @inheritParams rpic_read
#' @returns The existing local path or the path to a temporary download.
#' @noRd
rpic_local_img <- function(img, call = NULL) {
  if (grepl("^http:|^https:", img)) {
    tmp <- tempfile(fileext = paste0(".", tools::file_ext(img)))

    download_result <- tryCatch(
      rpic_download_file(img, tmp, quiet = TRUE, mode = "wb"),
      warning = identity,
      error = identity
    )

    if (inherits(download_result, "condition")) {
      cli::cli_abort(
        "Cannot download {.arg img} from {.url {img}}.",
        parent = download_result,
        call = call
      )
    }

    if (isTRUE(download_result != 0)) {
      cli::cli_abort(
        "Cannot download {.arg img} from {.url {img}}.",
        call = call
      )
    }

    # Use the downloaded file path for `img`.
    img <- tmp
  }

  if (!file.exists(img)) {
    cli::cli_abort(
      "File {.file {img}} supplied to {.arg img} does not exist.",
      call = call
    )
  }

  img
}

#' Download an image with [utils::download.file()]
#'
#' @param url The source URL.
#' @param destfile The local destination path.
#' @param quiet Whether to suppress download progress.
#' @param mode The mode used to open the destination file.
#' @param ... Additional arguments passed to [utils::download.file()].
#' @returns The download status code. Zero indicates success.
#' @noRd
rpic_download_file <- function(url, destfile, quiet = TRUE, mode = "wb", ...) {
  utils::download.file(url, destfile, quiet = quiet, mode = mode, ...)
}

#' Check the image file extension
#'
#' @param img A local file path with a supported lowercase extension.
#' @inheritParams rpic_read
#' @returns An invisible `NULL` on success. Invalid extensions trigger an error.
#' @noRd
rpic_check_img_ext <- function(img, call = NULL) {
  ext <- tools::file_ext(img)
  supported_ext <- c("png", "jpg", "jpeg", "tif", "tiff")

  if (!ext %in% supported_ext) {
    cli::cli_abort(
      c(
        "Unsupported {.arg img} extension {.val {ext}}.",
        "i" = paste0("{.arg img} must use one of: ", "{.val {supported_ext}}.")
      ),
      call = call
    )
  }
}

#' Read a PNG image and scale channel values to the range 0 to 255
#'
#' @param img A local PNG file path.
#' @returns A `SpatRaster` with `NA` for fully transparent RGBA pixels.
#' @noRd
rpic_read_png <- function(img) {
  pngfile <- png::readPNG(img) * 255

  # Set all channels to `NA` for fully transparent RGBA pixels.
  if (all(dim(pngfile)[3] == 4, !is.na(dim(pngfile)[3]))) {
    nrow <- dim(pngfile)[1]

    for (i in seq_len(nrow)) {
      row <- pngfile[i, , ]
      alpha <- row[, 4] == 0
      row[alpha, ] <- NA
      pngfile[i, , ] <- row
    }
  }

  suppressWarnings(terra::rast(pngfile))
}

#' Read a JPEG or TIFF image with [terra::rast()]
#'
#' @param img A local JPEG or TIFF file path.
#' @returns A `SpatRaster` with the image layers.
#' @noRd
rpic_read_raster_img <- function(img) {
  suppressWarnings(terra::rast(img, noflip = TRUE))
}

#' Extract the bounding box and CRS from a spatial object
#'
#' @param x A `SpatVector` or `SpatRaster`.
#' @returns A list containing `x`, its bounding box in
#'   `c(xmin, ymin, xmax, ymax)` order and its CRS as a string.
#' @noRd
rpic_input_spat <- function(x) {
  box <- c(terra::xmin(x), terra::ymin(x), terra::xmax(x), terra::ymax(x))
  list(x = x, box = box, crs = terra::crs(x))
}

#' Normalize a missing CRS
#'
#' @param crs A CRS string, `NULL` or `NA`.
#' @returns An empty string for a missing CRS or the supplied string otherwise.
#' @noRd
rpic_crs <- function(crs) {
  if (any(is.null(crs), is.na(crs))) {
    return("")
  }

  crs
}

#' Check that the image path or URL is a single nonempty string
#'
#' @param x The value to check.
#' @inheritParams rpic_read
#' @returns An invisible `NULL` on success. Invalid inputs trigger an error.
#' @noRd
rpic_check_img <- function(x, call = NULL) {
  if (!is.character(x) || length(x) != 1 || is.na(x) || !nzchar(x)) {
    cli::cli_abort(
      paste0(
        "{.arg img} must be a single nonempty string containing a file path ",
        "or URL."
      ),
      call = call
    )
  }
}

#' Check that a flag is either `TRUE` or `FALSE`
#'
#' @param arg The argument name to use in error messages.
#' @inheritParams rpic_check_img
#' @inherit rpic_check_img return
#' @noRd
rpic_check_bool <- function(x, arg, call = NULL) {
  if (!is.logical(x) || length(x) != 1 || is.na(x)) {
    cli::cli_abort(
      "{.arg {arg}} must be {.val {TRUE}} or {.val {FALSE}}.",
      call = call
    )
  }
}

#' Check that the expansion factor is a single finite nonnegative number
#'
#' @inheritParams rpic_check_img
#' @inherit rpic_check_img return
#' @noRd
rpic_check_expand <- function(x, call = NULL) {
  is_real <- is.double(x) || is.integer(x)

  if (!is_real || length(x) != 1 || is.na(x) || !is.finite(x) || x < 0) {
    cli::cli_abort(
      paste0(
        "{.arg expand} must be a single finite number greater than or equal ",
        "to {.val {0}}."
      ),
      call = call
    )
  }
}

#' Check that the CRS is a single string, `NULL` or a missing value
#'
#' @inheritParams rpic_check_img
#' @inherit rpic_check_img return
#' @noRd
rpic_check_crs <- function(x, call = NULL) {
  is_missing <- length(x) == 1 && is.na(x)

  if (!is.null(x) && !is_missing && (!is.character(x) || length(x) != 1)) {
    cli::cli_abort(
      "{.arg crs} must be {.code NULL}, {.code NA} or a single string.",
      call = call
    )
  }
}

#' Check that an alignment value is a single number between 0 and 1 inclusive
#'
#' @inheritParams rpic_check_bool
#' @inherit rpic_check_img return
#' @noRd
rpic_check_unit_interval <- function(x, arg, call = NULL) {
  is_real <- is.double(x) || is.integer(x)

  if (!is_real || length(x) != 1 || is.na(x)) {
    cli::cli_abort(
      paste0(
        "{.arg {arg}} must be a single number from {.val {0}} to ",
        "{.val {1}}, inclusive."
      ),
      call = call
    )
  }

  if (x < 0 || x > 1) {
    cli::cli_abort(
      paste0(
        "{.arg {arg}} must be from {.val {0}} to {.val {1}}, ",
        "inclusive."
      ),
      call = call
    )
  }
}

#' Check that a bounding box has four finite coordinates in the correct order
#'
#' @inheritParams rpic_check_bool
#' @inherit rpic_check_img return
#' @noRd
rpic_check_bbox <- function(x, arg, call = NULL) {
  is_real <- is.double(x) || is.integer(x)

  if (!is_real || length(x) != 4) {
    cli::cli_abort(
      c(
        "{.arg {arg}} must be a numeric vector of length 4.",
        "i" = paste0(
          "Use {.code c(xmin, ymin, xmax, ymax)} order for bounding box ",
          "coordinates."
        )
      ),
      call = call
    )
  }

  if (!all(is.finite(x))) {
    cli::cli_abort(
      "{.arg {arg}} must contain finite bounding box coordinates.",
      call = call
    )
  }

  if (x[3] <= x[1] || x[4] <= x[2]) {
    cli::cli_abort(
      paste0(
        "{.arg {arg}} must be ordered as {.code c(xmin, ymin, xmax, ymax)} ",
        "with {.var xmax} > {.var xmin} and {.var ymax} > {.var ymin}."
      ),
      call = call
    )
  }
}

#' Expand each side of a bounding box by a fraction of its shorter dimension
#'
#' @param box A numeric vector in `c(xmin, ymin, xmax, ymax)` order.
#' @inheritParams rasterpic_img
#' @returns The expanded bounding box in the same coordinate order.
#' @noRd
rpic_expand_box <- function(box, expand) {
  innermarg <- min((box[3] - box[1]), (box[4] - box[2])) * expand
  box + c(rep(-innermarg, 2), rep(innermarg, 2))
}

#' Cover the expanded bounding box while preserving the image aspect ratio
#'
#' @inheritParams rpic_expand_box
#' @inheritParams rasterpic_img
#' @param rast The `SpatRaster` to position.
#' @returns A list with the expanded bounding box (`box_marg`) in
#'   `c(xmin, ymin, xmax, ymax)` order and the image extent (`ext`) in
#'   `c(xmin, xmax, ymin, ymax)` order for [terra::ext()].
#' @noRd
rpic_place_extent <- function(
  box,
  rast,
  halign = 0.5,
  valign = 0.5,
  expand = 0
) {
  box_marg <- rpic_expand_box(box, expand)

  ratio_raster <- asp_ratio(rast)
  ratio_x <- asp_ratio(box_marg)

  w <- box_marg[3] - box_marg[1]
  h <- box_marg[4] - box_marg[2]

  if (ratio_x <= ratio_raster) {
    new_h <- h
    y_init <- box_marg[2]

    new_w <- h * ratio_raster
    x_init <- box_marg[1] - halign * (new_w - w)
  } else {
    new_w <- w
    x_init <- box_marg[1]

    new_h <- w / ratio_raster
    y_init <- box_marg[2] - valign * (new_h - h)
  }

  list(
    box_marg = box_marg,
    ext = c(x_init, x_init + new_w, y_init, y_init + new_h)
  )
}
