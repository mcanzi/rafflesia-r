#' Draw a chess position
#'
#' Draws the board and the pieces with ggplot2, with arrows for moves, the
#' last move and its mark, an evaluation bar and the names of the players if
#' wanted. Drawing needs ggplot2 4.0.0 or later.
#'
#' The plot has alt text for screen readers that lists the pieces, the side
#' to move, the last move, the arrows and the expected score of the bar. It
#' can be changed with [ggplot2::labs()]. The pieces were drawn for this
#' package, and the board has the colours and proportions of the one on
#' <https://mcanzi.de>.
#'
#' @param fen One position in Forsyth-Edwards Notation.
#' @param arrows A character vector of moves to draw as arrows. Moves in UCI
#'   notation, such as `"e2e4"`, are not checked against the rules, so they
#'   can show plans or threats of either side. Moves in standard algebraic
#'   notation, such as `"e4"`, must be legal in the position. Missing values
#'   are left out.
#' @param flip If `TRUE`, the board is seen from Black's side.
#' @param score White's expected score from [expected_score()], drawn as a
#'   bar to the right of the board in the colours of the pieces, light from
#'   White's side up to the score and dark above it, with the score written
#'   below in the colour of the theme's text, which
#'   `theme(geom = element_geom(ink = ))` changes for dark backgrounds. `NULL`,
#'   the default, draws no bar.
#' @param white,black The names of the players, written below and above the
#'   board from White's side, such as `"Gukesh D (2710)"`. `NULL`, the
#'   default, writes no name.
#' @param last The move that led to the position, in UCI notation, such as
#'   `"e2e4"`, whose two squares are shaded. `NULL`, the default, shades none.
#' @param mark The mark of `last`: `"!!"`, `"!"`, `"!?"`, `"?!"`, `"?"` or
#'   `"??"`, drawn in a rounded badge on the corner of the square the piece
#'   moved to, as from [judge_moves()] or `mark_pgn` from [read_pgn()]. The
#'   good marks are teal, blue and violet, the bad ones yellow, orange and
#'   red. `NULL` or `NA` draws no mark.
#' @param palette The colours of the squares, the arrows and the last move,
#'   named after a season: `"winter"`, the default, has slate blue squares,
#'   `"spring"` mauve, `"summer"` sand and `"autumn"` moss green ones. The
#'   pieces and the marks look the same in all four.
#'
#' @return A ggplot object, which can be changed with `+`.
#'
#' @examplesIf rlang::is_installed("ggplot2", version = "4.0.0")
#' fen <- "r1bqkbnr/pppp1ppp/2n5/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R w KQkq - 2 3"
#' plot_position(fen)
#'
#' plot_position(fen, arrows = c("Bb5", "a7a6"), score = expected_score(22))
#'
#' plot_position(fen, last = "b8c6", mark = "!", white = "Gukesh D", black = "Sindarov, Javokhir")
#'
#' plot_position(fen, arrows = "Bb5", last = "b8c6", palette = "autumn")
#'
#' @export
plot_position <- function(fen, arrows = NULL, flip = FALSE, score = NULL, white = NULL, black = NULL, last = NULL,
                          mark = NULL, palette = "winter") {
  check_ggplot2()
  fen <- as_vector(fen, "fen")
  check_text(fen, "one position")
  check_bool(flip)
  check_number(score, 1, least = 0, optional = TRUE)
  check_palette(palette)
  players <- read_players(white, black)
  mark <- read_marks(mark, 1)
  strictly(read_legal_position(fen))
  arrows <- read_arrows(arrows, fen)
  board <- read_board(fen)
  moved <- read_last(last, mark, board, fen)
  draw_board(board, arrows, flip, if (!is.null(score)) tibble::tibble(score = score), players, moved, palette) +
    ggplot2::labs(alt = describe_board(fen, board, arrows, score, players, moved))
}

read_last <- function(last, mark, board, fen, call = rlang::caller_env()) {
  if (is.null(last)) {
    if (!is.na(mark)) {
      rlang::abort("`mark` needs `last`, the move that it marks.", call = call)
    }
    return(NULL)
  }
  moved <- if (is_text(last) && is_uci(last)) move_squares(last)
  mover <- setdiff(c("White", "Black"), side_to_move(fen))
  if (is.null(moved) || !any(board$x == moved$x_end & board$y == moved$y_end & board$side == mover)) {
    rlang::abort(paste0(
      "`last` must be the move that led to `fen`, such as \"e2e4\", with a ", tolower(mover), " piece on the square it goes to."
    ), call = call)
  }
  tibble::tibble(move = last, moved, mark = mark)
}

read_players <- function(white, black, call = rlang::caller_env()) {
  given <- purrr::compact(list(white = white, black = black))
  unindexed(purrr::iwalk(given, \(name, side) check_text(name, "one name", arg = side, call = call)))
  if (length(given) > 0) tibble::tibble(side = stringr::str_to_title(names(given)), name = unlist(given))
}

draw_board <- function(board, arrows = NULL, flip = FALSE, score = NULL, players = NULL, moved = NULL,
                       season = "winter") {
  upright <- if (flip) -1 else 1
  colours <- board_colours(season)
  shapes <- board |>
    dplyr::mutate(order = dplyr::row_number()) |>
    dplyr::inner_join(pieces, by = "piece", suffix = c("", "_shape"), relationship = "many-to-many") |>
    dplyr::mutate(
      x = x + (x_shape - 0.5) * piece_size * upright,
      y = y + (y_shape - 0.5) * piece_size * upright,
      fill = colours[paste(side, part, sep = "_")],
      shape = order * 100 + layer
    )
  bar_x <- 4.5 + upright * (4 + bar_gap + c(0, bar_width))
  corner <- if (flip) 8L else 1L
  inside <- 0.5 - coordinate_gap
  coordinates <- dplyr::bind_rows(
    tibble::tibble(x = corner, y = 1:8, label = as.character(1:8), across = -1, up = 1),
    tibble::tibble(x = 1:8, y = corner, label = letters[1:8], across = 1, up = -1)
  ) |>
    dplyr::mutate(
      colour = colours[paste0("on_", shade_of(x, y))],
      x = x + across * inside * upright,
      y = y + up * inside * upright,
      hjust = (across + 1) / 2,
      vjust = (up + 1) / 2
    )
  label <- \(data, ..., size = 2.6, fontface = "bold") {
    ggplot2::geom_text(
      ggplot2::aes(x, y, label = label, hjust = hjust, vjust = vjust, ...),
      data = data, size = size, fontface = fontface, inherit.aes = FALSE
    )
  }
  names_drawn <- if (!is.null(players)) {
    label(
      dplyr::mutate(
        players,
        x = 4.5 - upright * 4,
        y = dplyr::if_else(side == "White", 0.5 - bar_gap, 8.5 + bar_gap),
        hjust = 0,
        vjust = dplyr::if_else(side == "White", 1 + upright, 1 - upright) / 2,
        label = name
      ),
      size = 3.4, fontface = "plain"
    )
  }
  outlined <- \(data) {
    ggplot2::geom_rect(
      ggplot2::aes(xmin = xmin, xmax = xmax, ymin = ymin, ymax = ymax, fill = fill),
      data = data, colour = colours[["outline"]], linewidth = 0.4, inherit.aes = FALSE
    )
  }
  bar <- if (!is.null(score)) {
    list(
      outlined(split_at_score(
        dplyr::mutate(score, xmin = min(bar_x), xmax = max(bar_x)), score$score, 0.5, 8.5,
        c(White = colours[["White_body"]], Black = colours[["Black_body"]])
      )),
      label(dplyr::mutate(
        score, x = mean(bar_x), y = 4.5 - upright * (4 + bar_gap), label = format_score(score), hjust = 0.5, vjust = 1
      ))
    )
  }
  last_move <- if (!is.null(moved)) {
    squares <- dplyr::bind_rows(
      dplyr::select(moved, dplyr::any_of("frame"), x, y),
      dplyr::select(moved, dplyr::any_of("frame"), x = x_end, y = y_end)
    )
    width <- palette_number("mark-width")
    height <- palette_number("mark-height")
    ring <- palette_number("mark-ring")
    inward <- if (flip) pmax else pmin
    marked <- moved |>
      dplyr::filter(!is.na(mark)) |>
      dplyr::mutate(
        badge = dplyr::row_number(),
        x = inward(x_end + upright * palette_number("mark-shift"), 4.5 + upright * (4 - width / 2 - ring)),
        y = inward(y_end + upright * palette_number("mark-shift"), 4.5 + upright * (4 - height / 2 - ring)),
        fill = unname(palette[paste0("mark-", mark_field(mark, "role"))])
      )
    glyphs <- marked |>
      dplyr::inner_join(mark_glyphs(), by = "mark", relationship = "many-to-many") |>
      dplyr::mutate(colour = colours[["mark_ink"]])
    list(
      shaded = ggplot2::geom_tile(
        data = squares, fill = colours[["moved"]], alpha = palette_number("board-last-alpha"), width = 1, height = 1
      ),
      badges = ggplot2::layer(
        geom = mark_geom(), stat = "identity", position = "identity", data = glyphs, inherit.aes = FALSE,
        mapping = ggplot2::aes(x, y, label = label, along = along, fill = fill, colour = colour, group = badge)
      )
    )
  }
  drawn_arrows <- if (!is.null(arrows)) {
    ggplot2::geom_polygon(
      ggplot2::aes(group = arrow),
      data = arrow_shapes(arrows), fill = colours[["arrow"]], alpha = palette_number("board-arrow-alpha"), colour = NA
    )
  }
  along <- \(scale) scale(transform = if (flip) "reverse" else "identity")
  top <- if (is.null(players)) 8 else 20
  bottom <- if (!is.null(players)) 20 else if (!is.null(score)) 18 else 8

  ggplot2::ggplot(tibble::tibble(x = rep(1:8, 8), y = rep(1:8, each = 8)), ggplot2::aes(x, y)) +
    ggplot2::geom_tile(ggplot2::aes(fill = colours[shade_of(x, y)])) +
    last_move$shaded +
    ggplot2::geom_polygon(ggplot2::aes(group = shape, fill = fill), data = shapes) +
    label(coordinates, colour = colour) +
    drawn_arrows +
    outlined(tibble::tibble(xmin = 0.5, xmax = 8.5, ymin = 0.5, ymax = 8.5, fill = NA_character_)) +
    last_move$badges +
    bar +
    names_drawn +
    ggplot2::scale_fill_identity() +
    ggplot2::scale_colour_identity() +
    along(ggplot2::scale_x_continuous) +
    along(ggplot2::scale_y_continuous) +
    ggplot2::coord_fixed(expand = FALSE, clip = "off") +
    ggplot2::theme_void() +
    ggplot2::theme(
      plot.title = ggplot2::element_text(margin = ggplot2::margin(b = 8)),
      plot.margin = ggplot2::margin(top, 8, bottom, 8)
    )
}

piece_size <- 0.82

coordinate_gap <- 0.05

bar_gap <- 0.12

bar_width <- 0.3

palette_address <- "https://mcanzi.de/css/palette.css"

read_variables <- function(css, selector) {
  body <- stringr::str_match(paste(css, collapse = "\n"), paste0(selector, "\\s*\\{([^}]*)\\}"))[, 2]
  found <- stringr::str_match_all(body, "--([\\w-]+)\\s*:\\s*([^;]+)(?:;|$)")[[1]]
  rlang::set_names(stringr::str_trim(found[, 3]), found[, 2])
}

palette_of <- function(css) {
  found <- read_variables(css, ":root")
  found[stringr::str_detect(names(found), "^(mark|piece|board-arrow|board-last)-|^floor$")]
}

season_boards_of <- function(css) {
  others <- rlang::set_names(c("spring", "summer", "autumn"))
  selectors <- c(winter = ":root", purrr::map_chr(others, \(season) paste0(":root\\[data-season=\"?", season, "\"?\\]")))
  mixed <- read_variables(css, ":root\\[data-season\\]:not\\(\\[data-season=\"?winter\"?\\]\\)")["understory"]
  share <- as.numeric(stringr::str_match(mixed, "^color-mix\\(in srgb, var\\(--floor\\) (\\d+)%, var\\(--vine\\)\\)$")[, 2]) / 100
  purrr::map(selectors, \(selector) {
    found <- read_variables(css, selector)
    c(
      rlang::set_names(found[c("board-light", "board-dark", "board-arrow", "board-last")], c("light", "dark", "arrow", "moved")),
      around = dplyr::coalesce(found["understory"], mix_colours(found["floor"], found["vine"], share))[[1]]
    )
  })
}

mix_colours <- function(first, second, share) {
  if (anyNA(c(first, second, share))) {
    return(NA_character_)
  }
  mixed <- grDevices::col2rgb(first) * share + grDevices::col2rgb(second) * (1 - share)
  tolower(grDevices::rgb(t(round(mixed)), maxColorValue = 255))
}

check_palette <- function(palette, call = rlang::caller_env()) {
  check_one_of(palette, names(season_boards), call = call)
}

palette_number <- function(name) {
  as.numeric(stringr::str_split_1(palette[[name]], " "))
}

mark_geom <- function() {
  ggplot2::ggproto(
    NULL, ggplot2::Geom,
    required_aes = c("x", "y", "label", "along", "fill", "colour"),
    draw_panel = function(data, panel_params, coord) {
      at <- coord$transform(data, panel_params)
      step <- coord$transform(dplyr::mutate(data, x = x + 1, y = y + 1), panel_params)
      grid::gTree(at = at, wide = abs(step$x - at$x)[1], high = abs(step$y - at$y)[1], cl = "rafflesia_marks")
    }
  )
}

#' @exportS3Method grid::makeContent
makeContent.rafflesia_marks <- function(x) {
  at <- x$at
  side <- grid::convertWidth(grid::unit(x$wide, "npc"), "pt", valueOnly = TRUE)
  size <- palette_number("mark-size")
  npc <- \(value) grid::unit(value, "npc")
  badges <- at[!duplicated(at$group), ]
  boxes <- purrr::map(seq_len(nrow(badges)), \(i) {
    grid::roundrectGrob(
      npc(badges$x[i]), npc(badges$y[i]), npc(palette_number("mark-width") * x$wide), npc(palette_number("mark-height") * x$high),
      r = grid::unit(palette_number("mark-radius") * side, "pt"),
      gp = grid::gpar(fill = badges$fill[i], col = badges$colour[i], lwd = palette_number("mark-ring") * side * 96 / 72.27)
    )
  })
  signs <- grid::textGrob(
    at$label, npc(at$x + at$along / 100 * size * x$wide), npc(at$y - palette_number("mark-baseline") * size * x$high),
    vjust = 0, gp = grid::gpar(col = at$colour, fontsize = size * side, fontface = "bold")
  )
  grid::setChildren(x, do.call(grid::gList, c(boxes, list(signs))))
}

arrow_shapes <- function(arrows) {
  shaft <- palette_number("board-arrow-shaft") / 2
  head <- palette_number("board-arrow-head") / 2
  tip <- palette_number("board-arrow-tip")
  neck <- tip + palette_number("board-arrow-head-length")
  outline <- tibble::tibble(
    at = c("start", "neck", "neck", "tip", "neck", "neck", "start"),
    across = c(-shaft, -shaft, -head, 0, head, shaft, shaft)
  )
  arrows |>
    dplyr::mutate(
      arrow = dplyr::row_number(), length = sqrt((x_end - x)^2 + (y_end - y)^2), ux = (x_end - x) / length,
      uy = (y_end - y) / length
    ) |>
    dplyr::filter(length > 0) |>
    dplyr::cross_join(outline) |>
    dplyr::mutate(
      along = dplyr::case_when(at == "start" ~ 0, at == "neck" ~ length - neck, .default = length - tip),
      x = x + along * ux - across * uy,
      y = y + along * uy + across * ux
    )
}

piece_names <- c(k = "king", q = "queen", r = "rook", b = "bishop", n = "knight", p = "pawn")

board_colours <- function(season = "winter") {
  rim <- palette[["piece-ink"]]
  white <- palette[["piece-white"]]
  shade <- palette[["piece-white-shade"]]
  c(
    season_boards[[season]],
    mark_ink = palette[["mark-ink"]], outline = rim, on_light = rim, on_dark = white,
    White_rim = rim, White_body = white, White_shade = shade, White_detail = shade,
    Black_rim = rim, Black_body = palette[["piece-black"]], Black_shade = rim, Black_detail = rim
  )
}

mark_glyphs <- function() {
  purrr::map2(move_marks$mark, move_marks$role, \(mark, role) {
    tibble::tibble(mark = mark, label = stringr::str_split_1(mark, ""), along = palette_number(paste0("mark-", role, "-at")))
  }) |>
    purrr::list_rbind()
}

draw_colour <- "#b3b5a6"

side_colours <- function() {
  pieces <- board_colours()
  c(White = pieces[["White_body"]], "1-0" = pieces[["White_body"]], "1/2-1/2" = draw_colour, "0-1" = pieces[["Black_rim"]], Black = pieces[["Black_rim"]])
}

split_at_score <- function(data, score, low = 0, high = 1, colours = side_colours()) {
  at <- low + (high - low) * score
  dplyr::bind_rows(
    White = dplyr::mutate(data, ymin = !!low, ymax = !!at),
    Black = dplyr::mutate(data, ymin = !!at, ymax = !!high),
    .id = "side"
  ) |>
    dplyr::mutate(fill = unname(colours[side]))
}

format_score <- function(score) {
  sprintf("%.2f", score)
}

shade_of <- function(x, y) {
  dplyr::if_else((x + y) %% 2 == 0, "dark", "light")
}

read_board <- function(fen) {
  tibble::tibble(square = 1:64, letter = read_position(fen)$board, x = rep(1:8, 8), y = rep(8:1, each = 8)) |>
    dplyr::filter(letter != " ") |>
    dplyr::mutate(
      piece = stringr::str_to_lower(letter),
      side = dplyr::if_else(letter == piece, "Black", "White")
    )
}

side_to_move <- function(fen) {
  dplyr::if_else(fen_field(fen, 2) == "w", "White", "Black")
}

towards_white <- function(side) {
  dplyr::if_else(side == "White", 1, -1)
}

read_arrows <- function(arrows, fen, call = rlang::caller_env()) {
  arrows <- if (is.null(arrows)) character() else as_vector(arrows, "arrows", call = call)
  arrows <- arrows[!is.na(arrows)]
  uci <- purrr::map_chr(arrows, \(arrow) {
    if (is_uci(arrow)) {
      return(arrow)
    }
    played <- tryCatch(replay_legal(fen, arrow)$uci, rafflesia_unreadable = \(problem) NA)
    if (length(played) == 1) played else NA
  })
  wrong <- arrows[is.na(uci)]
  if (length(wrong) > 0) {
    rlang::abort(
      c(
        "`arrows` must be moves such as \"e2e4\", or legal moves such as \"e4\".",
        x = paste0("Not a move: ", toString(wrong, width = 80))
      ),
      call = call
    )
  }
  tibble::tibble(move = arrows, move_squares(uci))
}

move_squares <- function(uci) {
  place <- \(at, values) match(stringr::str_sub(uci, at, at), values)
  tibble::tibble(x = place(1, letters), y = place(2, 1:8), x_end = place(3, letters), y_end = place(4, 1:8))
}

describe_board <- function(fen, board, arrows, score = NULL, players = NULL, moved = NULL) {
  sides <- purrr::map_chr(c("White", "Black"), \(colour) {
    own <- board |>
      dplyr::filter(side == colour) |>
      dplyr::arrange(match(piece, names(piece_names)), x, y)
    paste0(colour, ": ", paste0(piece_names[own$piece], " ", letters[own$x], own$y, collapse = ", "), ".")
  })
  paste(c(
    "A chess position.",
    if (!is.null(players)) paste0(paste(players$side, "is", players$name, collapse = " and "), "."),
    sides,
    if (!is.null(moved)) {
      named <- mark_field(moved$mark, "name")
      paste0("The last move was ", moved$move, if (!is.na(named)) paste0(", marked ", moved$mark, " as a ", named), ".")
    },
    paste(side_to_move(fen), "is to move."),
    if (nrow(arrows) > 0) paste0("Arrows: ", toString(arrows$move), "."),
    if (!is.null(score)) paste0("Evaluation bar: White's expected score is ", format_score(score), ".")
  ), collapse = " ")
}
