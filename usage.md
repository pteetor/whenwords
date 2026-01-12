# whenwords for R

Human-friendly time formatting and parsing.

## Installation

To use the `whenwords` package, you can load the functions directly from the `R/whenwords.R` file:

```R
source("R/whenwords.R")
```

## Quick start

```R
# timeago
timeago(1704067110, reference = 1704067200)
#> [1] "2 minutes ago"

# duration
duration(3661)
#> [1] "1 hour, 1 minute"

# parse_duration
parse_duration("2h 30m")
#> [1] 9000

# human_date
human_date(1705276800, reference = 1705276800)
#> [1] "Today"

# date_range
date_range(1705276800, 1705363200)
#> [1] "January 15-16, 2024"
```

## Functions

### timeago(timestamp, reference?) → string

Returns a human-readable relative time string.

- `timestamp`: Unix timestamp (seconds) or ISO 8601 string
- `reference`: Optional. Defaults to `timestamp` if omitted (returns "just now").

Examples:
```R
timeago(1704067110, reference = 1704067200)
#> [1] "2 minutes ago"
timeago(1704067230, reference = 1704067200)
#> [1] "just now"
```

### duration(seconds, options?) → string

Formats a duration.

- `seconds`: Non-negative number
- `options`: Object with optional fields: `compact` (boolean, default `FALSE`) and `max_units` (integer, default 2).

Examples:
```R
duration(3661)
#> [1] "1 hour, 1 minute"
duration(3661, options = list(compact = TRUE))
#> [1] "1h 1m"
```

### parse_duration(string) → number

Parses a human-written duration string into seconds.

- `string`: The string to parse.

Examples:
```R
parse_duration("2h 30m")
#> [1] 9000
parse_duration("1.5 hours")
#> [1] 5400
```

### human_date(timestamp, reference?) → string

Returns a contextual date string.

- `timestamp`: The date to format
- `reference`: The "current" date for comparison

Examples:
```R
human_date(1705276800, reference = 1705276800)
#> [1] "Today"
human_date(1705190400, reference = 1705276800)
#> [1] "Yesterday"
```

### date_range(start, end) → string

Formats a date range with smart abbreviation.

- `start`: Start timestamp
- `end`: End timestamp

Examples:
```R
date_range(1705276800, 1705363200)
#> [1] "January 15-16, 2024"
date_range(1705276800, 1707955200)
#> [1] "January 15 - February 15, 2024"
```

## Error handling

The functions will stop and return an error for invalid inputs.

## Accepted types

The `timeago`, `human_date`, and `date_range` functions accept timestamps as Unix seconds (numeric) or ISO 8601 strings.
