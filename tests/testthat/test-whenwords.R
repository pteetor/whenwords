library(testthat)
library(yaml)

# Load the function to be tested
source("../../R/whenwords.R")

# Read the test cases from the YAML file
test_cases <- read_yaml("../../tests.yaml")

# Iterate over the test cases for the timeago function
for (test in test_cases$timeago) {
  test_that(test$name, {
    # Call the function with the input from the test case
    result <- timeago(test$input$timestamp, test$input$reference)
    # Assert that the result is the same as the expected output
    expect_equal(result, test$output)
  })
}

# Iterate over the test cases for the duration function
for (test in test_cases$duration) {
  test_that(test$name, {
    if (!is.null(test$error) && test$error) {
      expect_error(duration(test$input$seconds, test$input$options))
    } else {
      # Call the function with the input from the test case
      result <- duration(test$input$seconds, test$input$options)
      # Assert that the result is the same as the expected output
      expect_equal(result, test$output)
    }
  })
}

# Iterate over the test cases for the parse_duration function
for (test in test_cases$parse_duration) {
  test_that(test$name, {
    if (!is.null(test$error) && test$error) {
      expect_error(parse_duration(test$input))
    } else {
      # Call the function with the input from the test case
      result <- parse_duration(test$input)
      # Assert that the result is the same as the expected output
      expect_equal(result, test$output)
    }
  })
}

# Iterate over the test cases for the human_date function
for (test in test_cases$human_date) {
  test_that(test$name, {
    # Call the function with the input from the test case
    result <- human_date(test$input$timestamp, test$input$reference)
    # Assert that the result is the same as the expected output
    expect_equal(result, test$output)
  })
}

# Iterate over the test cases for the date_range function
for (test in test_cases$date_range) {
  test_that(test$name, {
    # Call the function with the input from the test case
    result <- date_range(test$input$start, test$input$end)
    # Assert that the result is the same as the expected output
    expect_equal(result, test$output)
  })
}
