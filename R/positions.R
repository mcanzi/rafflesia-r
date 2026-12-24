positions_of <- function(fen, call = rlang::caller_env()) {
  tibble::tibble(fen = as_vector(fen, "fen", call = call))
}

with_moves <- function(fen, moves, call = rlang::caller_env()) {
  fen <- positions_of(fen, call)$fen
  moves <- as_moves(moves, call)
  if (length(fen) != length(moves) && length(fen) != 1 && length(moves) != 1) {
    rlang::abort(c(
      "`moves` must have one element for each position.",
      x = paste0("There are ", length(fen), " positions and ", length(moves), " sequences of moves."),
      i = "Write the moves of one position in one string, such as \"e2e4 e7e5\"."
    ), call = call)
  }
  tibble::tibble(fen = fen, moves = moves)
}

ask_each <- function(positions, ask, ..., missing = NULL, what = c(positions = "Row"), outcome = "are `NA` in the result",
                     labels = seq_len(nrow(positions))) {
  distinct <- vctrs::vec_unique(positions)
  each <- vctrs::vec_match(positions, distinct)
  found <- unindexed(purrr::pmap(
    unname(as.list(distinct)),
    \(...) if (!anyNA(c(...))) tryCatch(ask(...), rafflesia_unreadable = identity),
    ...,
    .progress = paste("Going through", names(what))
  ))
  problems <- purrr::map_chr(found, \(x) if (inherits(x, "rafflesia_unreadable")) conditionMessage(x) else NA)
  warn_unread(problems[each], what, outcome, labels)
  found[!is.na(problems) | purrr::map_lgl(found, is.null)] <- list(missing)
  found[each]
}

play_moves <- function(positions, replay = replay_legal, ...) {
  unread <- list(fens = NA_character_, uci = NA_character_, san = NA_character_)
  found <- ask_each(positions, replay, missing = unread, ...)
  purrr::map(rlang::set_names(names(unread)), \(field) purrr::map(found, field))
}

warn_unread <- function(errors, what, outcome, labels, shown = 5) {
  unread <- which(!is.na(errors))
  if (length(unread) == 0) {
    return(invisible())
  }
  rows <- utils::head(unread, shown)
  rlang::warn(c(
    paste0(length(unread), " of ", length(errors), " ", names(what), " could not be read and ", outcome, "."),
    rlang::set_names(paste0(what, " ", labels[rows], ": ", stringr::str_trunc(errors[rows], 120)), "x"),
    if (length(unread) > shown) {
      c(i = paste0("The other ", tolower(what), "s are ", toString(labels[unread[-seq_len(shown)]], width = 200), "."))
    }
  ))
}
