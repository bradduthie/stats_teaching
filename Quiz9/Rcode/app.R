library(shiny)

# ---------- Numeric answer helpers ----------
count_sigfigs <- function(x) {
  x <- sub("^[+-]", "", x)
  if (grepl("\\.", x)) {
    digits <- gsub("\\.", "", x)
    digits <- sub("^0+", "", digits)
    return(nchar(digits))
  }
  nchar(sub("^0+", "", x))
}
count_decimals <- function(x) {
  if (!grepl("\\.", x)) return(0L)
  nchar(sub("^.*\\.", "", x))
}
format_sigfig <- function(x, sigfigs) {
  rounded <- signif(x, sigfigs)
  out <- format(rounded, scientific = FALSE, trim = TRUE)
  current <- count_sigfigs(out)
  if (current >= sigfigs) return(out)
  zeros <- paste(rep("0", sigfigs - current), collapse = "")
  if (grepl("\\.", out)) paste0(out, zeros) else paste0(out, ".", zeros)
}
format_numeric_answer <- function(q) {
  if (!is.null(q$answer_display)) return(q$answer_display)
  if (!is.null(q$decimals)) return(sprintf(paste0("%.", q$decimals, "f"), q$correct))
  if (!is.null(q$min_decimals)) return(format(q$correct, scientific = FALSE, trim = TRUE, nsmall = q$min_decimals))
  if (!is.null(q$sigfigs)) return(format_sigfig(q$correct, q$sigfigs))
  as.character(q$correct)
}
parse_numeric <- function(x) {
  if (is.null(x) || length(x) != 1 || is.na(x)) return(NULL)
  x <- trimws(x)
  if (x == "") return(NULL)
  list(original = x, value = suppressWarnings(as.numeric(gsub(",", "", x, fixed = TRUE))))
}
check_numeric <- function(x, q) {
  parsed <- parse_numeric(x)
  empty <- list(correct = FALSE, close = FALSE, value = "Not answered", note = "No answer provided.")
  if (is.null(parsed)) return(empty)
  display_value <- parsed$original
  number <- parsed$value
  if (!is.finite(number)) return(list(correct = FALSE, close = FALSE, value = display_value, note = "Please enter a valid number."))
  if (!is.null(q$integer) && q$integer && grepl("\\.", parsed$original)) {
    return(list(correct = FALSE, close = FALSE, value = display_value, note = "Report your answer as an integer, with no decimal point."))
  }
  precision_ok <- TRUE
  precision_note <- NULL
  if (!is.null(q$decimals)) {
    actual <- count_decimals(parsed$original)
    precision_ok <- actual == q$decimals
    precision_note <- paste0("Report your answer to exactly ", q$decimals, " decimal place", if (q$decimals == 1) "" else "s", ".")
  } else if (!is.null(q$min_decimals)) {
    actual <- count_decimals(parsed$original)
    precision_ok <- actual >= q$min_decimals
    precision_note <- paste0("Report your answer to at least ", q$min_decimals, " decimal place", if (q$min_decimals == 1) "" else "s", ".")
  } else if (!is.null(q$sigfigs)) {
    actual <- count_sigfigs(parsed$original)
    precision_ok <- actual == q$sigfigs
    precision_note <- paste0("Report your answer to exactly ", q$sigfigs, " significant figure", if (q$sigfigs == 1) "" else "s", ".")
  }
  tolerance <- if (is.null(q$tolerance)) 0 else q$tolerance
  if (!is.null(q$lower) && !is.null(q$upper)) {
    within <- number >= q$lower - tolerance - 1e-12 && number <= q$upper + tolerance + 1e-12
  } else {
    epsilon <- 1e-12 * max(1, abs(q$correct))
    within <- abs(number - q$correct) <= tolerance + epsilon
  }
  if (within && precision_ok) return(list(correct = TRUE, close = FALSE, value = display_value, note = NULL))
  if (within && !precision_ok) return(list(correct = FALSE, close = TRUE, value = display_value, note = precision_note))
  note <- "The numerical value is outside the accepted answer or margin of error."
  if (!precision_ok) note <- paste(note, precision_note)
  list(correct = FALSE, close = FALSE, value = display_value, note = note)
}
get_correct_display <- function(q) {
  if (q$type == "numeric") return(format_numeric_answer(q))
  if (q$type == "numeric_pair") return(paste(vapply(q$fields, function(field) paste0(field$label, ": ", format_numeric_answer(field)), character(1)), collapse = "; "))
  paste(q$correct, collapse = ", ")
}
check_question <- function(q, answer) {
  if (q$type == "numeric") {
    checked <- check_numeric(answer, q)
    return(list(correct = checked$correct, close = checked$close, user = checked$value, note = checked$note, correct_answer = get_correct_display(q)))
  }
  if (q$type == "numeric_pair") {
    checked <- lapply(q$fields, function(field) check_numeric(if (is.null(answer)) NULL else answer[[field$id]], field))
    return(list(correct = all(vapply(checked, `[[`, logical(1), "correct")), close = any(vapply(checked, `[[`, logical(1), "close")),
      user = paste(vapply(seq_along(q$fields), function(i) paste0(q$fields[[i]]$label, ": ", checked[[i]]$value), character(1)), collapse = "; "),
      note = paste(vapply(seq_along(q$fields), function(i) if (is.null(checked[[i]]$note)) "" else paste0(q$fields[[i]]$label, ": ", checked[[i]]$note), character(1)), collapse = " "),
      correct_answer = get_correct_display(q)))
  }
  if (q$type == "single") {
    if (is.null(answer) || length(answer) != 1 || is.na(answer) || answer == "") {
      return(list(correct = FALSE, close = FALSE, user = "Not answered", note = "No answer provided.", correct_answer = get_correct_display(q)))
    }
    correct <- identical(as.character(answer), q$correct)
    note <- NULL
    if (!correct && !is.null(q$explanations) && answer %in% names(q$explanations)) note <- q$explanations[[answer]]
    return(list(correct = correct, close = FALSE, user = answer, note = note, correct_answer = get_correct_display(q)))
  }
  if (q$type == "multiple") {
    answer <- if (is.null(answer)) character(0) else as.character(answer)
    correct <- length(answer) > 0 && setequal(answer, q$correct)
    notes <- character(0)
    if (length(answer) == 0) notes <- "No answer provided."
    wrong <- setdiff(answer, q$correct)
    missing <- setdiff(q$correct, answer)
    if (length(wrong)) notes <- c(notes, paste("Incorrectly selected:", paste(wrong, collapse = "; ")))
    if (length(missing)) notes <- c(notes, paste("Missing:", paste(missing, collapse = "; ")))
    return(list(correct = correct, close = FALSE, user = if (length(answer)) paste(answer, collapse = "; ") else "Not answered",
                note = if (length(notes)) paste(notes, collapse = " ") else NULL, correct_answer = get_correct_display(q)))
  }
  stop("Unknown question type: ", q$type)
}

# ---------- Quiz content ----------
questions <- list(
  list(
    id = "q1", type = "numeric", correct = 9.65, tolerance = 0.02, min_decimals = 2,
    text = "Assume that Plant_height is normally distributed. Run a linear regression to predict change in Plant_height given a change in Altitude. What percentage of variation in the dependent variable is explained by the model? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = paste0(
      "To run the linear regression in jamovi, go to the <strong>Analyses</strong> tab and choose <strong>Regression → Linear Regression</strong>. Put <strong>Plant_height</strong> in the <strong>Dependent Variable</strong> box and <strong>Altitude</strong> in the <strong>Covariates</strong> box. Under <strong>Model Fit</strong>, make sure that <strong>R²</strong> is selected. The <strong>Model Fit Measures</strong> table in the results panel is:",
      "<table class=\"data-table\"><thead><tr><th>Model</th><th>R</th><th>R²</th></tr></thead><tbody><tr><td>1</td><td>0.31065</td><td>0.09650</td></tr></tbody></table>",
      "The R² value of 0.09650 is the <em>proportion</em> of the variation in Plant_height explained by the regression model. The question asks for a percentage, so multiply this proportion by 100: $0.09650 \\times 100 = 9.65\\%$. Thus, the model containing Altitude explains 9.65% of the observed variation in Plant_height. The accepted absolute margin is 0.02 around 9.65."
    )
  ),
  list(
    id = "q2", type = "numeric", correct = -0.0417, tolerance = 0.002, min_decimals = 3,
    text = "Using the same linear model predicting Plant_height from Altitude, what is the slope of the regression line? Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = paste0(
      "Use the same regression as in Question 1: in jamovi, choose <strong>Analyses → Regression → Linear Regression</strong>, put <strong>Plant_height</strong> in <strong>Dependent Variable</strong>, and put <strong>Altitude</strong> in <strong>Covariates</strong>. In the results panel, find the <strong>Model Coefficients - Plant_height</strong> table. The slope is the value in the <strong>Estimate</strong> column and the <strong>Altitude</strong> row.",
      "<table class=\"data-table\"><thead><tr><th>Predictor</th><th>Estimate</th><th>SE</th><th>t</th><th>p</th></tr></thead><tbody><tr><td>Intercept</td><td>18.84517</td><td>2.26807</td><td>8.30891</td><td>&lt; .00001</td></tr><tr><td>Altitude</td><td>-0.04168</td><td>0.00906</td><td>-4.59870</td><td>&lt; .00001</td></tr></tbody></table>",
      "The Altitude estimate is <strong>-0.04168</strong>, which is -0.0417 when reported to four decimal places. This is the slope of the fitted line: for each one-metre increase in altitude, predicted Plant_height decreases by approximately 0.04168 cm, holding the model unchanged. The accepted absolute margin is 0.002 around -0.0417."
    )
  ),
  list(
    id = "q3", type = "single",
    text = "Now run a linear regression with Latitude as the independent variable and Root_radius as the dependent variable. What can you conclude about the model coefficients?",
    options = c("Both the intercept and the slope are significantly different from zero", "The intercept is significantly different from zero, but the slope is not significantly different from zero", "The intercept is not significantly different from zero, but the slope is significantly different from zero", "Neither the slope nor the intercept is significantly different from zero"),
    correct = "The intercept is significantly different from zero, but the slope is not significantly different from zero",
    explanation = paste0(
      "In jamovi, go to <strong>Analyses → Regression → Linear Regression</strong>. Put <strong>Root_radius</strong> in the <strong>Dependent Variable</strong> box and <strong>Latitude</strong> in the <strong>Covariates</strong> box. The results panel then shows the <strong>Model Coefficients - Root_radius</strong> table:",
      "<table class=\"data-table\"><thead><tr><th>Predictor</th><th>Estimate</th><th>SE</th><th>t</th><th>p</th></tr></thead><tbody><tr><td>Intercept</td><td>0.49498</td><td>0.03333</td><td>14.85161</td><td>&lt; .00001</td></tr><tr><td>Latitude</td><td>0.00079</td><td>0.00062</td><td>1.28691</td><td>0.19963</td></tr></tbody></table>",
      "The p-values in the final column test the null hypothesis that each corresponding coefficient equals zero. For the intercept, p &lt; 0.00001, so p &lt; 0.05 and we reject the null hypothesis that the intercept is zero. For the Latitude slope, p = 0.19963, so p &gt; 0.05 and we do <strong>not</strong> reject the null hypothesis that the slope is zero. Therefore, the intercept is significantly different from zero, but the slope is not significantly different from zero. In this simple regression, there is not statistically significant evidence at the 0.05 level that Root_radius changes linearly with Latitude."
    )
  ),
  list(
    id = "q4", type = "numeric", correct = 8.0084, tolerance = 0.02, min_decimals = 2,
    text = "Use the same regression as in Questions 1 and 2, with Altitude as the independent variable and Plant_height as the dependent variable. Predict Plant_height at an altitude of 260 metres. Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = paste0(
      "Fit the same model in jamovi by selecting <strong>Analyses → Regression → Linear Regression</strong>, putting <strong>Plant_height</strong> in <strong>Dependent Variable</strong>, and putting <strong>Altitude</strong> in <strong>Covariates</strong>. Use the estimates in the <strong>Model Coefficients - Plant_height</strong> table:",
      "<table class=\"data-table\"><thead><tr><th>Predictor</th><th>Estimate</th><th>SE</th><th>t</th><th>p</th></tr></thead><tbody><tr><td>Intercept</td><td>18.84517</td><td>2.26807</td><td>8.30891</td><td>&lt; .00001</td></tr><tr><td>Altitude</td><td>-0.04168</td><td>0.00906</td><td>-4.59870</td><td>&lt; .00001</td></tr></tbody></table>",
      "The table gives the rounded intercept $b_0 = 18.84517$ and slope $b_1 = -0.04168$. The fitted simple-regression equation is $\\widehat{Plant\\_height} = b_0 + b_1(Altitude)$. Substituting an altitude of $x = 260$ metres gives $\\widehat{Plant\\_height} = 18.84517 + (-0.04168 \\times 260) = 18.84517 - 10.8368 = 8.00837$ cm. This is <strong>8.0084</strong> when rounded to four decimal places. If jamovi or another program calculates directly from the full-precision fitted coefficients rather than the five-decimal table values, the prediction is 8.008837..., or <strong>8.0088</strong> to four decimal places. Both results are within the accepted absolute margin of 0.02 around 8.0084; the small difference comes only from rounding the coefficients before substitution."
    )
  ),
  list(
    id = "q5", type = "numeric", correct = -0.4168, tolerance = 0.02, min_decimals = 2,
    text = "Again using the regression of Plant_height on Altitude, suppose that you hike 10 metres higher. How much change in Plant_height would you predict? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = paste0(
      "From the Model Coefficients table in Question 2, the estimated slope for Altitude is -0.04168. A regression slope is the predicted change in the dependent variable for a one-unit increase in the independent variable. Here, increasing Altitude by 1 metre is associated with a predicted change of -0.04168 cm in Plant_height.",
      "<br><br>For a 10-metre increase, multiply the slope by 10: $\\Delta \\widehat{Plant\\_height} = -0.04168 \\times 10 = -0.4168$ cm. The intercept is not needed for a change in prediction because it cancels when the two predicted values are subtracted. The negative sign means that predicted plant height <strong>decreases</strong> by 0.4168 cm at the end of the hike. The accepted absolute margin is 0.02 around -0.4168."
    )
  ),
  list(
    id = "q6", type = "single",
    text = "Plot a fitted regression line with Altitude as the independent variable and Leaf_Area as the dependent variable. For which altitude would you be most uncertain about predicting Leaf_Area, and why?",
    options = c("240 m because this would be extrapolating outside the measurement range of the data", "250 m because this would be extrapolating outside the measurement range of the data", "260 m because this would be extrapolating outside the measurement range of the data", "280 m because this would be extrapolating outside the measurement range of the data", "240 m because this would be interpolating too much within the measurement range of the data", "250 m because this would be interpolating too much within the measurement range of the data", "260 m because this would be interpolating too much within the measurement range of the data", "280 m because this would be interpolating too much within the measurement range of the data"),
    correct = "280 m because this would be extrapolating outside the measurement range of the data",
    explanation = paste0(
      "To inspect the fitted relationship, use a scatterplot with <strong>Altitude</strong> on the x-axis and <strong>Leaf_Area</strong> on the y-axis, and add the linear regression fit. In jamovi, this can be done through <strong>Exploration → Scatterplot</strong> by assigning Altitude to <strong>X-Axis</strong>, Leaf_Area to <strong>Y-Axis</strong>, and selecting the linear regression line.",
      "<br><br>The plotted altitudes extend only over roughly 230–270 metres; more exactly, the dataset ranges from 237.805 to 262.475 metres. A prediction at <strong>280 metres</strong> lies above every observed altitude, so it requires <strong>extrapolation</strong> beyond the measurement range of the data. We do not have observations at 280 metres to verify that the fitted linear relationship continues that far, making this the most uncertain prediction among the choices. By contrast, 240, 250, and 260 metres all lie within the observed range, so those predictions are <strong>interpolation</strong>, not extrapolation. Interpolation within the data range is not, by itself, a reason to prefer the options claiming that it creates 'too much' uncertainty."
    )
  ),
  list(
    id = "q7", type = "multiple",
    text = "Now suppose that you want to run a simple linear regression to predict Leaf_dry_matter from Latitude. Which of the following assumptions would you be violating? <strong>Check all that apply.</strong>",
    options = c("The relationship between the independent and dependent variables is linear", "For all values of the independent variable, the variance of the residuals is identical", "The adjusted coefficient of determination (adjusted R-squared) does not exceed the unadjusted coefficient of determination", "The residuals are normally distributed around the regression line", "None, because regression assumptions only apply to multiple linear regression, not simple linear regression"),
    correct = c("For all values of the independent variable, the variance of the residuals is identical", "The residuals are normally distributed around the regression line"),
    explanation = paste0(
      "The regression assumptions to consider include accurate measurement of the independent variable, a linear relationship, constant residual variance (homoscedasticity), and residuals that are normally distributed around the regression line. Accurate measurement cannot be checked from these output tables and must be assumed from the data-collection process. The remaining assumptions can be examined with the fitted model and plots.",
      "<br><br>First check <strong>residual normality</strong>. In jamovi, go to <strong>Analyses → Regression → Linear Regression</strong>, put <strong>Leaf_dry_matter</strong> in <strong>Dependent Variable</strong> and <strong>Latitude</strong> in <strong>Covariates</strong>, then select <strong>Normality test</strong> under <strong>Assumption Checks</strong>. The output is:",
      "<table class=\"data-table\"><caption>Normality Test (Shapiro-Wilk)</caption><thead><tr><th>Statistic</th><th>p</th></tr></thead><tbody><tr><td>0.97506</td><td>0.00125</td></tr></tbody></table>",
      "The Shapiro–Wilk p-value is 0.00125. Because p &lt; 0.05, reject the null hypothesis of normally distributed residuals. Thus, running this regression would violate the assumption that <strong>the residuals</strong> are normally distributed around the regression line. This assumption concerns the residuals, not a requirement that Latitude itself be normally distributed.",
      "<br><br>Next, use <strong>Exploration → Scatterplot</strong> with Latitude on the x-axis and Leaf_dry_matter on the y-axis to inspect linearity and the spread around the fitted line. The relationship appears approximately linear, so the linearity assumption is not the problem here. However, the spread of the observations and residuals around the line increases as Latitude increases. Therefore, residual variance is not identical for all values of the independent variable: the model violates <strong>homoscedasticity</strong>. Select both constant residual variance and normally distributed residuals as the violated assumptions.",
      "<br><br>The statement comparing adjusted and unadjusted R² is not a regression assumption, so it should not be selected. Regression assumptions also apply to <strong>simple</strong> linear regression, not only to multiple linear regression, so the final 'None' option is incorrect."
    )
  ),
  list(
    id = "q8", type = "numeric", correct = 65.37, tolerance = 0.1, min_decimals = 1,
    text = "Run a multiple linear regression with Root_radius as the dependent variable and Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus as independent variables. Report the <strong>percentage</strong> of variation in Root_radius explained by the model, adjusted for the number of independent variables. Report your answer to <strong>at least 1 decimal place</strong>.",
    explanation = paste0(
      "To run the multiple linear regression in jamovi, go to <strong>Analyses → Regression → Linear Regression</strong>. Put <strong>Root_radius</strong> in <strong>Dependent Variable</strong>, and put <strong>Leaf_Carbon</strong>, <strong>Leaf_Nitrogen</strong>, and <strong>Leaf_Phosphorus</strong> together in <strong>Covariates</strong>. Under <strong>Model Fit</strong>, select <strong>Adjusted R²</strong>. The <strong>Model Fit Measures</strong> table is:",
      "<table class=\"data-table\"><thead><tr><th>Model</th><th>R</th><th>R²</th><th>Adjusted R²</th></tr></thead><tbody><tr><td>1</td><td>0.81174</td><td>0.65893</td><td>0.65370</td></tr></tbody></table>",
      "Adjusted R² modifies the ordinary R² to account for the number of independent variables, avoiding the spurious improvement in model fit that can occur simply by adding predictors. The requested adjusted proportion is therefore <strong>0.65370</strong>, not the unadjusted R² of 0.65893. Convert it to a percentage by multiplying by 100: $0.65370 \\times 100 = 65.37\\%$. Thus, after adjustment for the number of predictors, the model explains 65.37% of the variation in Root_radius. The accepted absolute margin is 0.1 around 65.37."
    )
  ),
  list(
    id = "q9", type = "multiple",
    text = "Using the same multiple regression as in Question 8, which coefficients are significant? <strong>Check all that apply.</strong>",
    options = c("The intercept", "Leaf_Carbon", "Leaf_Nitrogen", "Leaf_Phosphorus", "None of the above coefficients are significant"),
    correct = c("The intercept", "Leaf_Carbon", "Leaf_Nitrogen", "Leaf_Phosphorus"),
    explanation = paste0(
      "Keep the same multiple regression from Question 8 in jamovi, with Root_radius as the dependent variable and Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus as covariates. Examine the p-values in the <strong>Model Coefficients - Root_radius</strong> table:",
      "<table class=\"data-table\"><thead><tr><th>Predictor</th><th>Estimate</th><th>SE</th><th>t</th><th>p</th></tr></thead><tbody><tr><td>Intercept</td><td>0.29303</td><td>0.01712</td><td>17.12132</td><td>&lt; .00001</td></tr><tr><td>Leaf_Carbon</td><td>0.00608</td><td>0.00038</td><td>16.04773</td><td>&lt; .00001</td></tr><tr><td>Leaf_Nitrogen</td><td>-0.00723</td><td>0.00129</td><td>-5.62095</td><td>&lt; .00001</td></tr><tr><td>Leaf_Phosphorus</td><td>-0.01811</td><td>0.00179</td><td>-10.14467</td><td>&lt; .00001</td></tr></tbody></table>",
      "Each p-value tests the null hypothesis that its corresponding coefficient equals zero, conditional on the other terms in this multiple-regression model. Every p-value is less than 0.05, so we reject the null hypothesis for the intercept and for all three predictor coefficients. In other words, the intercept, Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus coefficients are all statistically significant. Select <strong>all four</strong> of those boxes and do not select 'None of the above coefficients are significant'."
    )
  ),
  list(
    id = "q10", type = "numeric", correct = 0.528, tolerance = 0.001, min_decimals = 3,
    text = "Again using the multiple regression from Question 8, predict Root_radius for a Sedum plant with Leaf_Carbon = 44%, Leaf_Nitrogen = 2%, and Leaf_Phosphorus = 1%. Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = paste0(
      "Use the estimates from the multiple-regression <strong>Model Coefficients - Root_radius</strong> table. Rounded as displayed in the output, these are an intercept of 0.29303, a Leaf_Carbon coefficient of 0.00608, a Leaf_Nitrogen coefficient of -0.00723, and a Leaf_Phosphorus coefficient of -0.01811. The fitted prediction equation is therefore:",
      "<br><br>$\\widehat{Root\\_radius} = 0.29303 + (0.00608 \\times Leaf\\_Carbon) + (-0.00723 \\times Leaf\\_Nitrogen) + (-0.01811 \\times Leaf\\_Phosphorus)$.",
      "<br><br>Substitute the three values from the question, using 44, 2, and 1 because the predictor measurements are expressed in percentage units:",
      "<br><br>$\\widehat{Root\\_radius} = 0.29303 + (0.00608 \\times 44) + (-0.00723 \\times 2) + (-0.01811 \\times 1)$.",
      "<br><br>Apply the order of operations by multiplying each predictor by its coefficient before adding: $\\widehat{Root\\_radius} = 0.29303 + 0.26752 - 0.01446 - 0.01811 = 0.52798$ mm. Rounded to three decimal places, this is <strong>0.528</strong>.",
      "<br><br>Using the full-precision coefficients instead of the rounded table values gives 0.528016..., which also rounds to <strong>0.528</strong>. The tiny difference between 0.52798 and 0.528016 is caused by coefficient rounding. The accepted absolute margin is 0.001 around 0.528."
    )
  )
)

# ---------- Public stats-book links ----------
stats_chapter <- function(number, label = NULL) {
  if (is.null(label)) label <- paste("Chapter", number)
  tags$a(href = paste0("https://bradduthie.github.io/stats/Chapter_", number, ".html"),
         label, target = "_blank", rel = "noopener noreferrer")
}

# ---------- UI ----------
ui <- fluidPage(
  tags$head(
    tags$script(HTML("window.MathJax = {tex: {inlineMath: [['$', '$']]}};")),
    tags$script(src = "https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-chtml.js", async = NA),
    tags$style(HTML("
      body { font-family: Helvetica, Arial, sans-serif; font-size: 18pt; background: #282828; color: #d3d3d3; }
      #quiz-container, #results-container { max-width: 1100px; margin: auto; padding: 0 15px; }
      h1, h2, h3, h4, h5, h6 { color: #fff; } h1 { font-size: 30pt; } h3, h4 { font-size: 24pt; }
      a { color: #8aa5ff; } .well { background: #3c3c3c; border: 1px solid #555; border-radius: 8px; padding: 24px; }
      .question-text { margin-bottom: 30px; line-height: 1.45; } .question-text p:last-child { margin-bottom: 0; }
      .radio, .checkbox { margin: 12px 0; line-height: 1.4; } .radio label, .checkbox label { color: #d3d3d3; font-weight: normal; }
      .btn-primary { background: #6488ea; border-color: #4a6cb3; color: #fff; } .btn-primary:hover, .btn-primary:focus { background: #4a6cb3; border-color: #35508a; }
      .form-control { background: #555; color: #fff; border-color: #777; font-size: 20pt; height: 60px; padding: 10px 15px; max-width: 420px; }
      .form-control:focus { background: #666; color: #fff; border-color: #8aa5ff; } .numeric-field { margin: 15px 0; }
      .data-table { border-collapse: collapse; margin: 15px 0 25px; width: 100%; } .data-table th, .data-table td { border: 1px solid #777; padding: 8px 12px; text-align: left; }
      .data-table th { background: #4a4a4a; color: #fff; } .feedback-note { font-weight: bold; }
      details { margin: 12px 0; } summary { cursor: pointer; font-weight: bold; } li { margin-bottom: 5px; }
      @media (max-width: 700px) { body { font-size: 15pt; } .well { padding: 16px; } }
    ")),
    tags$script(HTML("
      function typesetQuizMath() { if (window.MathJax && window.MathJax.typesetPromise) { window.MathJax.typesetPromise().catch(function(err) { console.error(err.message); }); } }
      $(document).on('shiny:value', function() { setTimeout(typesetQuizMath, 100); });
      $(document).ready(function() { setTimeout(typesetQuizMath, 500); });
    "))
  ),
  div(
    id = "quiz-container", titlePanel("Statistics Quiz 9"),
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers simple and multiple linear regression. See ",
             stats_chapter(32, "Chapter 32: Simple linear regression"), ", ",
             stats_chapter(33, "Chapter 33: Multiple regression"), ", and ",
             stats_chapter(34, "Chapter 34: Using regression"), " in the stats book."),
      tags$p("The genus Sedum (family Crassulaceae) includes over 600 species of flowering plants. Download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz9/Sedum_traits.csv", "Sedum_traits.csv", download = "Sedum_traits.csv")),
             " dataset, which contains trait measurements from S. acre, S. album, and S. sexangulare in the UK."),
      tags$details(tags$summary("Show the dataset columns"),
        tags$ol(
          tags$li("Plant"), tags$li("Species"), tags$li("Habitat"), tags$li("Leaf_Area (mm²)"),
          tags$li("Leaf_Thickness (cm)"), tags$li("Seed_dry_mass (μg)"), tags$li("Root_radius (mm)"),
          tags$li("Leaf_Carbon (%)"), tags$li("Leaf_Nitrogen (%)"), tags$li("Leaf_Phosphorus (%)"),
          tags$li("Plant_height (cm)"), tags$li("Leaf_dry_matter (leaf dry mass per unit leaf fresh mass)"),
          tags$li("Altitude (m)"), tags$li("Latitude")
        )),
      tags$p("There is no time limit, and you can revise and resubmit your answers.")
    ),
    uiOutput("quiz_ui"), actionButton("submit", "Submit Answers", class = "btn-primary btn-lg"), br(), br()
  ),
  div(id = "results-container", uiOutput("results"))
)

question_ui <- function(q, number) {
  input <- switch(q$type,
    single = radioButtons(q$id, NULL, choices = setNames(q$options, q$options), selected = character(0)),
    multiple = checkboxGroupInput(q$id, NULL, choices = setNames(q$options, q$options), selected = NULL),
    numeric = textInput(q$id, NULL, value = "", placeholder = "Enter number"),
    numeric_pair = tagList(lapply(q$fields, function(field) div(class = "numeric-field", textInput(paste(q$id, field$id, sep = "_"), field$label, value = "", placeholder = "Enter number")))),
    stop("Unknown question type: ", q$type))
  wellPanel(h4(paste0("Question ", number)), div(class = "question-text", HTML(q$text)), input)
}
server <- function(input, output, session) {
  output$quiz_ui <- renderUI({ tagList(lapply(seq_along(questions), function(i) question_ui(questions[[i]], i))) })
  results <- reactiveVal(NULL)
  observeEvent(input$submit, {
    feedback <- lapply(questions, function(q) {
      answer <- if (q$type == "numeric_pair") {
        setNames(lapply(q$fields, function(field) input[[paste(q$id, field$id, sep = "_")]]), vapply(q$fields, `[[`, character(1), "id"))
      } else input[[q$id]]
      check_question(q, answer)
    })
    results(list(total = sum(vapply(feedback, `[[`, logical(1), "correct")), out_of = length(questions), feedback = feedback))
  })
  output$results <- renderUI({
    req(results())
    res <- results()
    panels <- lapply(seq_along(questions), function(i) {
      q <- questions[[i]]
      fb <- res$feedback[[i]]
      status <- if (fb$correct) "Correct" else if (fb$close) "Close – check the requested format" else "Incorrect"
      colour <- if (fb$correct) "#8bc34a" else if (fb$close) "#ffb74d" else "#e57373"
      wellPanel(h4(paste("Question", i, "–", status), style = paste0("color:", colour)),
        div(class = "question-text", HTML(q$text)), p(strong("Your answer: "), fb$user),
        if (!is.null(fb$note) && nzchar(trimws(fb$note))) p(class = "feedback-note", fb$note),
        if (!fb$correct) p(strong("Correct answer: "), fb$correct_answer),
        p(strong("Explanation: "), HTML(q$explanation)))
    })
    tagList(h3(paste("Your score:", res$total, "out of", res$out_of)), panels)
  })
}

shinyApp(ui, server)
