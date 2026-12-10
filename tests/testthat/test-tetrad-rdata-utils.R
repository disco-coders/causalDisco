test_that("r_data_to_tetrad numeric", {
  skip_if_no_tetrad()
  # Create numeric vectors
  var1 <- c(1.2, 2.3, 3.1, 4.5)
  var2 <- c(5.1, 6.2, 7.3, 8.4)

  # Create data frame
  my_df <- data.frame(var1, var2)

  tetrad_data <- rdata_to_tetrad(my_df)
  expect_equal(class(tetrad_data)[1], "jobjRef")
})

test_that("rdata_to_tetrad factor", {
  skip_if_no_tetrad()
  # Create vectors
  color <- factor(c("red", "blue", "red", "green"))
  shape <- factor(c("circle", "square", "triangle", "circle"))

  # Create data frame
  my_df <- data.frame(color, shape)

  tetrad_data <- rdata_to_tetrad(my_df)
  expect_equal(class(tetrad_data)[1], "jobjRef")
})

test_that("rdata_to_tetrad codes NA in factors as Tetrad's missing value", {
  skip_if_no_tetrad()
  my_df <- data.frame(
    color = factor(c("red", NA, "blue", "red")),
    x = c(1.5, 2.5, NA, 4.5)
  )

  tetrad_data <- rdata_to_tetrad(my_df)
  expect_equal(
    rJava::.jcall(tetrad_data, "I", "getInt", 1L, 0L),
    -99L
  )
  expect_true(rJava::.jcall(tetrad_data, "Z", "existsMissingValue"))

  back <- tetrad_data_to_rdata(tetrad_data)
  expect_equal(which(is.na(back$color)), 2L)
  expect_equal(as.integer(back$color[-2]), as.integer(my_df$color[-2]))
  expect_equal(which(is.na(back$x)), 3L)
})
