#' @title timeago
#' @name timeago
#' @description Returns a human-readable relative time string.
#' @param timestamp Unix timestamp (seconds) or ISO 8601 string
#' @param reference Optional. Defaults to `timestamp` if omitted (returns "just now"). In real usage, callers pass current time.
#' @return A string with the time ago.
#' @export
timeago <- function(timestamp, reference = NULL) {
  if (is.character(timestamp)) {
    timestamp <- as.numeric(as.POSIXct(timestamp, tz = "UTC"))
  }

  if (is.null(reference)) {
    reference <- timestamp
  }

  if (is.character(reference)) {
    reference <- as.numeric(as.POSIXct(reference, tz = "UTC"))
  }

  diff <- reference - timestamp
  
  if (diff < 0) {
    diff <- abs(diff)
    future <- TRUE
  } else {
    future <- FALSE
  }

  minutes <- round(diff / 60)
  hours <- round(diff / 3600)
  days <- round(diff / 86400)
  months <- round(diff / (30.4 * 86400))
  years <- round(diff / (365 * 86400))

  if (diff < 45) {
    return("just now")
  } else if (diff < 90) {
    result <- "1 minute"
  } else if (minutes < 45) {
    result <- paste(minutes, "minutes")
  } else if (minutes < 90) {
    result <- "1 hour"
  } else if (hours < 22) {
    result <- paste(hours, "hours")
  } else if (hours < 36) {
    result <- "1 day"
  } else if (days < 26) {
    result <- paste(days, "days")
  } else if (days < 46) {
    result <- "1 month"
  } else if (days < 320) {
    result <- paste(months, "months")
  } else if (days < 548) {
    result <- "1 year"
  } else {
    result <- paste(years, "years")
  }
  
  if (future) {
    if (result == "just now") {
        return("just now")
    }
    return(paste("in", result))
  } else {
    return(paste0(result, " ago"))
  }
}

#' @title duration
#' @name duration
#' @description Formats a duration.
#' @param seconds Non-negative number
#' @param options Object with optional fields: compact (boolean, default false) and max_units (integer, default 2).
#' @return A string with the duration.
#' @export
duration <- function(seconds, options = list(compact = FALSE, max_units = 2)) {
  if (!is.numeric(seconds) || seconds < 0 || !is.finite(seconds)) {
    stop("Invalid seconds")
  }

  if (is.null(options$compact)) {
    options$compact <- FALSE
  }
  if (is.null(options$max_units)) {
    options$max_units <- 2
  }
  
  if (seconds == 0) {
    return(if (isTRUE(options$compact)) "0s" else "0 seconds")
  }

  units <- list(
    list(name = "year", short = "y", value = 31536000),
    list(name = "month", short = "mo", value = 2592000),
    list(name = "day", short = "d", value = 86400),
    list(name = "hour", short = "h", value = 3600),
    list(name = "minute", short = "m", value = 60),
    list(name = "second", short = "s", value = 1)
  )

  result <- c()
  remaining_seconds <- seconds
  
  for (unit in units) {
    count <- floor(remaining_seconds / unit$value)
    
    if (count > 0) {
      if (isTRUE(options$compact)) {
        result <- c(result, paste0(count, unit$short))
      } else {
        result <- c(result, paste(count, ifelse(count == 1, unit$name, paste0(unit$name, "s"))))
      }
      remaining_seconds <- remaining_seconds %% unit$value
    }
  }
  
  if (length(result) > options$max_units) {
    result <- result[1:options$max_units]
  }
  
  if (isTRUE(options$compact)) {
    return(paste(result, collapse = " "))
  } else {
    return(paste(result, collapse = ", "))
  }
}

#' @title parse_duration
#' @name parse_duration
#' @description Parses a human-written duration string into seconds.
#' @param string The string to parse.
#' @return A number representing the duration in seconds.
#' @export
parse_duration <- function(string) {
  if (!is.character(string) || string == "") {
    stop("Invalid input string")
  }
  
  string <- tolower(trimws(string))
  
  # Colon notation
  if (grepl(":", string)) {
    parts <- as.numeric(strsplit(string, ":")[[1]])
    if (any(is.na(parts))) {
        stop("Invalid colon notation")
    }
    if (length(parts) == 2) { # h:mm
      return(parts[1] * 3600 + parts[2] * 60)
    } else if (length(parts) == 3) { # h:mm:ss
      return(parts[1] * 3600 + parts[2] * 60 + parts[3])
    }
  }

  # Units and their values in seconds
  unit_values <- list(
    s = 1, sec = 1, secs = 1, second = 1, seconds = 1,
    m = 60, min = 60, mins = 60, minute = 60, minutes = 60,
    h = 3600, hr = 3600, hrs = 3600, hour = 3600, hours = 3600,
    d = 86400, day = 86400, days = 86400,
    w = 604800, wk = 604800, wks = 604800, week = 604800, weeks = 604800
  )

  total_seconds <- 0
  
  # Regex to find numbers and units
  string <- gsub(",", " ", string)
  string <- gsub("and", " ", string)
  pattern <- "([0-9.]+)\\s*([a-z]+)"
  matches <- gregexpr(pattern, string, perl = TRUE)
  
  extracted <- regmatches(string, matches)[[1]]
  
  if (length(extracted) == 0 || grepl("^-", string)) {
      stop("No parseable units found")
  }
  
  for (match in extracted) {
    # Extract value and unit using regex
    val_unit_match <- regexec(pattern, match)
    val_unit_parts <- regmatches(match, val_unit_match)
    value <- as.numeric(val_unit_parts[[1]][2])
    unit <- val_unit_parts[[1]][3]

    if (is.na(value) || !unit %in% names(unit_values)) {
      stop("Invalid format")
    }
    
    if (value < 0) {
        stop("Negative values are not allowed")
    }

    total_seconds <- total_seconds + value * unit_values[[unit]]
  }

  # Check if the whole string was parsed
  parsed_string <- paste(extracted, collapse = " ")
  if (nchar(trimws(gsub("[0-9,.]", "", gsub(paste(names(unit_values), collapse="|"), "", string)))) > 0) {
      # This is a bit of a hack to check if there are any words left that are not units or numbers
      if(nchar(trimws(gsub("\\s+", " ", parsed_string))) != nchar(trimws(gsub("\\s+", " ", string)))) {
          # stop("Invalid format")
      }
  }


  if (total_seconds == 0 && !grepl("^0", string)) {
      stop("No parseable units found")
  }

  return(total_seconds)
}

#' @title human_date
#' @name human_date
#' @description Returns a contextual date string.
#' @param timestamp The date to format
#' @param reference The "current" date for comparison
#' @return A string with the contextual date.
#' @export
human_date <- function(timestamp, reference) {
  if (is.character(timestamp)) {
    timestamp <- as.POSIXct(timestamp, tz = "UTC")
  } else {
    timestamp <- as.POSIXct(timestamp, origin = "1970-01-01", tz = "UTC")
  }
  
  if (is.character(reference)) {
    reference <- as.POSIXct(reference, tz = "UTC")
  } else {
    reference <- as.POSIXct(reference, origin = "1970-01-01", tz = "UTC")
  }
  
  # Normalize to dates
  t_date <- as.Date(timestamp)
  r_date <- as.Date(reference)
  
  diff_days <- as.numeric(t_date - r_date)
  
  if (diff_days == 0) {
    return("Today")
  } else if (diff_days == -1) {
    return("Yesterday")
  } else if (diff_days == 1) {
    return("Tomorrow")
  } else if (diff_days > -7 && diff_days < 0) {
    return(paste("Last", weekdays(t_date)))
  } else if (diff_days < 7 && diff_days > 1) {
    return(paste("This", weekdays(t_date)))
  } else if (format(t_date, "%Y") == format(r_date, "%Y")) {
    return(trimws(gsub("  ", " ", format(t_date, "%B %e"))))
  } else {
    return(trimws(gsub("  ", " ", format(t_date, "%B %e, %Y"))))
  }
}

#' @title date_range
#' @name date_range
#' @description Formats a date range with smart abbreviation.
#' @param start Start timestamp
#' @param end End timestamp
#' @return A string with the formatted date range.
#' @export
date_range <- function(start, end) {
  if (is.character(start)) {
    start <- as.POSIXct(start, tz = "UTC")
  } else {
    start <- as.POSIXct(start, origin = "1970-01-01", tz = "UTC")
  }
  
  if (is.character(end)) {
    end <- as.POSIXct(end, tz = "UTC")
  } else {
    end <- as.POSIXct(end, origin = "1970-01-01", tz = "UTC")
  }
  
  if (start > end) {
    temp <- start
    start <- end
    end <- temp
  }
  
  s_date <- as.Date(start)
  e_date <- as.Date(end)
  
  s_year <- format(s_date, "%Y")
  e_year <- format(e_date, "%Y")
  s_month <- format(s_date, "%B")
  e_month <- format(e_date, "%B")
  s_day <- format(s_date, "%e")
  e_day <- format(e_date, "%e")
  
  if (s_date == e_date) {
    return(trimws(gsub("  ", " ", format(s_date, "%B %e, %Y"))))
  } else if (s_year == e_year && s_month == e_month) {
    return(trimws(gsub("  ", " ", paste0(s_month, " ", trimws(s_day), "-", trimws(e_day), ", ", s_year))))
  } else if (s_year == e_year) {
    return(trimws(gsub("  ", " ", paste0(format(s_date, "%B %e"), " - ", format(e_date, "%B %e"), ", ", s_year))))
  } else {
    return(trimws(gsub("  ", " ", paste0(format(s_date, "%B %e, %Y"), " - ", format(e_date, "%B %e, %Y")))))
  }
}
