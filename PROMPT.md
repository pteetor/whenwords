# whenwords

This directory is an R package.
The package, however, contains no code yet.
The package functions are described in the file `SPEC.md`,
and the unit tests are described in`tests.yaml`.
The descriptions are "language agnostic" in the sense that
they are not specific to R;
in fact, they often describe things using other languages.

You will write the R code for the package according to `SPEC.md` and `tests.yaml`.

1. Read SPEC.md for complete behavior specification
2. Parse tests.yaml and generate unit tests.
3. Implement all five functions: timeago, duration, parse_duration, 
   human_date, date_range
4. Run tests until all pass

All tests.yaml test cases must pass. See SPEC.md "Testing" section 
for test generation examples.

Export the key functions and include roxygen documentation for them.

Remember that the code files must be written to the `R` directory
with a file extension of `.R`, following R package conventions.

For the unit tests, use the `testthat` package.
