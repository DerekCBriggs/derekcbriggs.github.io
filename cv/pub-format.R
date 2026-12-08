# Shared publication formatting helpers.
# Sourced by cv/cv.qmd and research.qmd so both pages format entries from
# cv/data/publications.yaml identically. Edit citation style here only.

# Escape HTML special chars in plain strings
esc <- function(x) {
  if (is.null(x)) return("")
  x <- as.character(x)
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  x
}

# Sort key: integer years normal; "in press" / "in preparation" float to top.
year_sort_key <- function(y) {
  if (is.numeric(y)) return(as.numeric(y))
  if (identical(y, "in press")) return(9999)
  if (identical(y, "in preparation")) return(9998)
  suppressWarnings(as.numeric(y))
}

# Build "volume(issue), pages" tail used for journal articles & commentaries.
vol_tail <- function(p) {
  out <- ""
  if (!is.null(p$volume)) {
    out <- esc(p$volume)
    if (!is.null(p$issue)) out <- paste0(out, "(", esc(p$issue), ")")
  }
  if (!is.null(p$pages)) {
    out <- if (nchar(out)) paste0(out, ", ", esc(p$pages)) else esc(p$pages)
  }
  if (nchar(out)) paste0(", ", out) else ""
}

# Build "Location: Publisher" string.
loc_pub <- function(p) {
  if (is.null(p$publisher) && is.null(p$location)) return("")
  if (!is.null(p$location) && !is.null(p$publisher)) {
    sprintf("%s: %s", esc(p$location), esc(p$publisher))
  } else if (!is.null(p$publisher)) {
    esc(p$publisher)
  } else {
    esc(p$location)
  }
}

title_html <- function(p) esc(p$title)

# "." after title unless title already ends with ? or ! (avoids "?." double punct).
title_end <- function(p) {
  last <- substr(p$title, nchar(p$title), nchar(p$title))
  if (last %in% c("?", "!", ".")) "" else "."
}

# Linking: DOI preferred, else URL. Both get .pub-doi class.
link_html <- function(p) {
  if (!is.null(p$doi)) {
    sprintf(' <a href="https://doi.org/%s" class="pub-doi">https://doi.org/%s</a>',
            esc(p$doi), esc(p$doi))
  } else if (!is.null(p$url)) {
    sprintf(' <a href="%s" class="pub-doi">%s</a>', esc(p$url), esc(p$url))
  } else ""
}

# Per-category body.
format_pub <- function(p) {
  year_str <- as.character(p$year)
  t <- title_html(p)
  te <- title_end(p)
  a <- esc(p$authors)

  body <- switch(p$category,
    "book" = {
      lp <- loc_pub(p)
      sprintf("%s (%s). <em>%s</em>%s%s",
              a, year_str, t, te,
              if (nchar(lp)) paste0(" ", lp, ".") else "")
    },

    "journal-article" = {
      venue <- if (!is.null(p$venue)) sprintf(" <em>%s</em>%s.", esc(p$venue), vol_tail(p)) else ""
      sprintf("%s (%s). %s%s%s", a, year_str, t, te, venue)
    },

    "commentary" = {
      if (!is.null(p$editors)) {
        book <- if (!is.null(p$venue)) sprintf(" In %s, <em>%s</em>.", esc(p$editors), esc(p$venue)) else ""
        lp <- loc_pub(p); lp_str <- if (nchar(lp)) paste0(" ", lp, ".") else ""
        sprintf("%s (%s). %s%s%s%s", a, year_str, t, te, book, lp_str)
      } else {
        venue <- if (!is.null(p$venue)) sprintf(" <em>%s</em>%s.", esc(p$venue), vol_tail(p)) else ""
        sprintf("%s (%s). %s%s%s", a, year_str, t, te, venue)
      }
    },

    "book-chapter" = {
      ed <- if (!is.null(p$editors)) paste0(" In ", esc(p$editors), ",") else " In"
      book <- if (!is.null(p$venue)) sprintf(" <em>%s</em>", esc(p$venue)) else ""
      pp <- if (!is.null(p$pages)) sprintf(" (pp. %s)", esc(p$pages)) else ""
      lp <- loc_pub(p); lp_str <- if (nchar(lp)) paste0(" ", lp, ".") else ""
      sprintf("%s (%s). %s%s%s%s%s.%s",
              a, year_str, t, te, ed, book, pp, lp_str)
    },

    "report" = {
      venue <- if (!is.null(p$venue)) esc(p$venue) else ""
      loc <- if (!is.null(p$location)) esc(p$location) else ""
      tail <- if (nchar(loc) && nchar(venue)) sprintf(" %s: %s.", loc, venue)
              else if (nchar(venue)) sprintf(" %s.", venue)
              else if (nchar(loc))   sprintf(" %s.", loc)
              else ""
      sprintf("%s (%s). <em>%s</em>%s%s", a, year_str, t, te, tail)
    },

    "blog" = {
      venue <- if (!is.null(p$venue)) sprintf(" <em>%s</em>.", esc(p$venue)) else ""
      sprintf("%s (%s). %s%s%s", a, year_str, t, te, venue)
    },

    "in-progress" = {
      status <- if (!is.null(p$status)) sprintf(" (%s)", esc(p$status)) else ""
      venue <- if (!is.null(p$venue)) sprintf(" %s.", esc(p$venue)) else ""
      sprintf("%s%s. %s%s%s", a, status, t, te, venue)
    },

    sprintf("%s (%s). %s%s", a, year_str, t, te)
  )

  if (!is.null(p$note)) body <- paste0(body, " ", esc(p$note), ".")
  body <- paste0(body, link_html(p))

  sprintf('<div class="pub-entry">%s</div>', body)
}
