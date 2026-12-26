square_names <- paste0(letters[1:8], rep(8:1, each = 8))

other_side <- c(w = "b", b = "w")

men <- list(
  w = c(P = "P", N = "N", B = "B", R = "R", Q = "Q", K = "K"),
  b = c(P = "p", N = "n", B = "b", R = "r", Q = "q", K = "k")
)

lines_from <- function(steps, most = 7) {
  purrr::map(1:64, \(square) {
    lines <- purrr::map(steps, \(step) {
      file <- (square - 1) %% 8 + step[1] * seq_len(most)
      row <- (square - 1) %/% 8 + step[2] * seq_len(most)
      as.integer(8 * row + file + 1)[file %in% 0:7 & row %in% 0:7]
    })
    lines[lengths(lines) > 0]
  })
}

straight <- list(c(1, 0), c(-1, 0), c(0, 1), c(0, -1))

diagonal <- list(c(1, 1), c(1, -1), c(-1, 1), c(-1, -1))

knight_steps <- list(c(1, 2), c(2, 1), c(2, -1), c(1, -2), c(-1, -2), c(-2, -1), c(-2, 1), c(-1, 2))

piece_lines <- list(
  N = lines_from(knight_steps, 1),
  B = lines_from(diagonal),
  R = lines_from(straight),
  Q = lines_from(c(straight, diagonal)),
  K = lines_from(c(straight, diagonal), 1)
)

reach <- purrr::map(piece_lines, \(squares) purrr::map(squares, unlist))

line_between <- purrr::map(piece_lines, \(squares) {
  t(vapply(squares, \(lines) replace(integer(64), unlist(lines), rep(seq_along(lines), lengths(lines))), integer(64)))
})

beside <- purrr::map(lines_from(straight[1:2], 1), unlist)

pawn_step <- c(w = -8L, b = 8L)

pawn_home <- list(w = 49:56, b = 9:16)

pawn_captures <- purrr::map(
  list(w = diagonal[c(2, 4)], b = diagonal[c(1, 3)]),
  \(steps) purrr::map(lines_from(steps, 1), unlist)
)

last_rows <- c(1:8, 57:64)

king_home <- c(w = 61L, b = 5L)

lost_rights <- replace(character(64), c(1, 5, 8, 57, 61, 64), c("q", "kq", "k", "Q", "KQ", "K"))

unreadable <- function(...) {
  stop(errorCondition(paste0(...), class = "rafflesia_unreadable"))
}

refuse_position <- function(fen) {
  unreadable("Not a chess position: ", fen)
}

strictly <- function(work, call = rlang::caller_env()) {
  tryCatch(work, rafflesia_unreadable = \(problem) rlang::abort(conditionMessage(problem), call = call))
}

read_position <- function(fen) {
  fields <- split_moves(fen)
  rows <- fields[1]
  for (width in 1:8) {
    rows <- gsub(width, strrep(" ", width), rows, fixed = TRUE)
  }
  rows <- strsplit(rows, "/", fixed = TRUE)[[1]]
  board <- unlist(strsplit(rows, ""))
  if (length(rows) != 8 || any(nchar(rows) != 8) || !all(board %in% c(men$w, men$b, " ")) || !fields[2] %in% names(men)) {
    refuse_position(fen)
  }
  counter <- \(text, least) if (grepl("^\\d{1,9}$", text)) max(as.integer(text), least) else least
  list(
    board = board,
    side = fields[2],
    rights = if (length(fields) > 2) fields[3] else "-",
    passant = if (length(fields) > 3) fields[4] else "-",
    half = counter(fields[5], 0L),
    full = counter(fields[6], 1L)
  )
}

read_legal_position <- function(fen) {
  position <- read_position(fen)
  board <- position$board
  if (sum(board == "K") != 1 || sum(board == "k") != 1 || any(board[last_rows] %in% c("P", "p")) ||
    !grepl("^(-|[KQkq]{1,4})$", position$rights) || !grepl("^(-|[a-h][36])$", position$passant)) {
    refuse_position(fen)
  }
  if (is_attacked(board, match(men[[other_side[[position$side]]]][["K"]], board), position$side)) {
    unreadable("The side that has just moved is in check: ", fen)
  }
  watch_king(position)
}

write_fens <- function(positions) {
  rows <- vapply(positions, \(position) paste(position$board, collapse = ""), "")
  rows <- gsub("(.{8})(?=.)", "\\1/", rows, perl = TRUE)
  for (width in 8:1) {
    rows <- gsub(strrep(" ", width), width, rows, fixed = TRUE)
  }
  field <- \(name) vapply(positions, \(position) as.character(position[[name]]), "")
  paste(rows, field("side"), field("rights"), field("passant"), field("half"), field("full"))
}

is_aimed_at <- function(board, square, kind, by) {
  if (!any(by %in% board[reach[[kind]][[square]]])) {
    return(FALSE)
  }
  for (line in piece_lines[[kind]][[square]]) {
    met <- board[line]
    if (met[met != " "][1] %in% by) {
      return(TRUE)
    }
  }
  FALSE
}

is_attacked <- function(board, square, by) {
  own <- men[[by]]
  own[["P"]] %in% board[pawn_captures[[other_side[[by]]]][[square]]] ||
    own[["N"]] %in% board[reach$N[[square]]] ||
    own[["K"]] %in% board[reach$K[[square]]] ||
    is_aimed_at(board, square, "R", own[c("R", "Q")]) ||
    is_aimed_at(board, square, "B", own[c("B", "Q")])
}

watch_king <- function(position) {
  position$king <- match(men[[position$side]][["K"]], position$board)
  position$checked <- is_attacked(position$board, position$king, other_side[[position$side]])
  position
}

move_piece <- function(board, from, to, promotion = "") {
  piece <- board[from]
  if (piece %in% c("P", "p") && (to - from) %% 8 != 0 && board[to] == " ") {
    board[from - (from - 1) %% 8 + (to - 1) %% 8] <- " "
  }
  if (piece %in% c("K", "k") && from %in% king_home && abs(to - from) == 2) {
    corner <- if (to > from) to + 1 else to - 2
    board[(from + to) / 2] <- board[corner]
    board[corner] <- " "
  }
  board[from] <- " "
  board[to] <- if (promotion == "") piece else if (piece %in% men$w) toupper(promotion) else promotion
  board
}

make_move <- function(position, from, to, promotion = "") {
  pawn <- position$board[from] %in% c("P", "p")
  position$half <- if (pawn || position$board[to] != " ") 0L else position$half + 1L
  position$full <- position$full + (position$side == "b")
  position$board <- move_piece(position$board, from, to, promotion)
  position$side <- other_side[[position$side]]
  lost <- paste0(lost_rights[from], lost_rights[to])
  if (lost != "") {
    kept <- gsub(paste0("[", lost, "]"), "", position$rights)
    position$rights <- if (kept == "") "-" else kept
  }
  takeable <- pawn && abs(to - from) == 16 && men[[position$side]][["P"]] %in% position$board[beside[[to]]]
  position$passant <- if (takeable) square_names[(from + to) / 2] else "-"
  position
}

pawn_targets <- function(position, from) {
  board <- position$board
  step <- pawn_step[[position$side]]
  enemy <- men[[other_side[[position$side]]]]
  forward <- c(from + step, if (from %in% pawn_home[[position$side]]) from + 2L * step)
  aside <- pawn_captures[[position$side]][[from]]
  passant <- square_names[aside] == position$passant & board[aside] == " " & board[aside - step] == enemy[["P"]]
  c(forward[cumsum(board[forward] != " ") == 0], aside[board[aside] %in% enemy | passant])
}

line_targets <- function(board, lines, enemy) {
  unlist(lapply(lines, \(line) {
    met <- which(board[line] != " ")[1]
    if (is.na(met)) line else if (board[line[met]] %in% enemy) line[seq_len(met)] else line[seq_len(met - 1)]
  }))
}

castling_targets <- function(position) {
  home <- king_home[[position$side]]
  if (position$king != home || position$checked) {
    return(integer())
  }
  own <- men[[position$side]]
  allowed <- \(right, between, corner) {
    grepl(own[[right]], position$rights, fixed = TRUE) && position$board[corner] == own[["R"]] &&
      all(position$board[between] == " ") &&
      !is_attacked(position$board, between[1], other_side[[position$side]]) &&
      !is_attacked(position$board, between[2], other_side[[position$side]])
  }
  c(if (allowed("K", home + 1:2, home + 3L)) home + 2L, if (allowed("Q", home - 1:3, home - 4L)) home - 2L)
}

legal_targets <- function(position, from, wanted = NULL) {
  board <- position$board
  enemy <- other_side[[position$side]]
  kind <- toupper(board[from])
  if (kind == "P") {
    to <- pawn_targets(position, from)
  } else {
    lines <- piece_lines[[kind]][[from]]
    to <- line_targets(board, if (is.null(wanted)) lines else lines[line_between[[kind]][from, wanted]], men[[enemy]])
  }
  if (kind == "K") {
    to <- c(to, castling_targets(position))
  }
  if (!is.null(wanted)) {
    to <- to[to == wanted]
  }
  if (position$checked || kind == "K" || line_between$Q[position$king, from] > 0 || kind == "P" && position$passant != "-") {
    to <- to[vapply(to, \(square) {
      !is_attacked(move_piece(board, from, square), if (kind == "K") square else position$king, enemy)
    }, NA)]
  }
  to
}

can_reach <- function(position, from, to) {
  vapply(from, \(square) length(legal_targets(position, square, to)) > 0, NA)
}

own_squares <- function(position) {
  which(position$board %in% men[[position$side]])
}

promotes <- function(position, from, to) {
  toupper(position$board[from]) == "P" & to %in% last_rows
}

list_moves <- function(position) {
  moves <- lapply(own_squares(position), \(from) {
    to <- legal_targets(position, from)
    pieces <- if (any(promotes(position, from, to))) c("q", "r", "b", "n") else ""
    paste0(square_names[from], rep(square_names[to], each = length(pieces)), pieces, recycle0 = TRUE)
  })
  as.character(unlist(moves))
}

is_over <- function(position) {
  for (from in c(position$king, own_squares(position))) {
    if (length(legal_targets(position, from)) > 0) {
      return(FALSE)
    }
  }
  TRUE
}

read_moves <- function(tokens) {
  uci <- is_uci(tokens)
  plain <- gsub("0", "O", sub("[+#!?]+$", "", tokens), fixed = TRUE)
  san <- stringr::str_match(plain, "^([KQRBN])?([a-h])?([1-8])?x?([a-h][1-8])(?:=?([QRBN]))?$")
  san[is.na(san)] <- ""
  list(
    from = replace(match(substr(tokens, 1, 2), square_names), !uci, NA),
    to = match(replace(san[, 5], uci, substr(tokens[uci], 3, 4)), square_names),
    promotion = replace(tolower(san[, 6]), uci, substr(tokens[uci], 5, 5)),
    piece = replace(san[, 2], san[, 2] == "", "P"),
    file = match(san[, 3], letters),
    row = 9L - as.integer(san[, 4]),
    castle = c("O-O" = 2L, "O-O-O" = -2L)[plain]
  )
}

find_move <- function(position, move) {
  if (!is.na(move$castle)) {
    from <- position$king
    to <- from + move$castle
    legal <- to %in% castling_targets(position)
    return(if (legal) list(from = from, to = to, promotion = ""))
  }
  if (is.na(move$to)) {
    return(NULL)
  }
  if (is.na(move$from)) {
    from <- which(position$board == men[[position$side]][[move$piece]])
    from <- from[is.na(move$file) | (from - 1) %% 8 + 1 == move$file]
    from <- from[is.na(move$row) | (from - 1) %/% 8 + 1 == move$row]
  } else {
    from <- intersect(move$from, own_squares(position))
  }
  from <- from[promotes(position, from, move$to) == (move$promotion != "")]
  from <- from[can_reach(position, from, move$to)]
  if (length(from) == 1) list(from = from, to = move$to, promotion = move$promotion)
}

write_san <- function(position, from, to, promotion) {
  board <- position$board
  kind <- toupper(board[from])
  if (kind == "K" && abs(to - from) == 2) {
    return(if (to > from) "O-O" else "O-O-O")
  }
  origin <- square_names[from]
  target <- square_names[to]
  if (kind == "P") {
    taking <- if ((to - from) %% 8 != 0) paste0(substr(origin, 1, 1), "x")
    return(paste0(taking, target, if (promotion != "") paste0("=", toupper(promotion))))
  }
  rivals <- which(board == board[from] & 1:64 != from)
  rivals <- square_names[rivals[can_reach(position, rivals, to)]]
  by_file <- any(substr(rivals, 1, 1) == substr(origin, 1, 1))
  by_row <- any(substr(rivals, 2, 2) == substr(origin, 2, 2))
  which_one <- if (length(rivals) == 0) "" else if (!by_file) substr(origin, 1, 1) else if (!by_row) substr(origin, 2, 2) else origin
  paste0(kind, which_one, if (board[to] != " ") "x", target)
}

replay_legal <- function(fen, moves) {
  position <- read_legal_position(fen)
  tokens <- split_moves(moves)
  read <- read_moves(tokens)
  positions <- vector("list", length(tokens) + 1)
  positions[[1]] <- position
  from <- to <- integer(length(tokens))
  promotion <- san <- character(length(tokens))
  for (i in seq_along(tokens)) {
    move <- find_move(position, lapply(read, `[[`, i))
    if (is.null(move)) {
      unreadable("Not a legal move: ", tokens[i], ", half move ", i)
    }
    from[i] <- move$from
    to[i] <- move$to
    promotion[i] <- move$promotion
    text <- write_san(position, move$from, move$to, move$promotion)
    position <- watch_king(make_move(position, move$from, move$to, move$promotion))
    san[i] <- paste0(text, if (position$checked) if (is_over(position)) "#" else "+")
    positions[[i + 1]] <- position
  }
  list(fens = write_fens(positions), uci = paste0(square_names[from], square_names[to], promotion), san = san, last = position)
}

replay_as_written <- function(fen, moves) {
  position <- read_position(fen)
  for (token in split_moves(moves)) {
    if (!is_uci(token)) {
      unreadable("Not a move in UCI notation: ", token)
    }
    from <- match(substr(token, 1, 2), square_names)
    if (position$board[from] == " ") {
      unreadable("No piece on ", substr(token, 1, 2), " for ", token)
    }
    position <- make_move(position, from, match(substr(token, 3, 4), square_names), substr(token, 5, 5))
  }
  write_fens(list(position))
}
