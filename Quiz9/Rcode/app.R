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

# ---------- Quiz content: Week 10 (Canvas; presented as Quiz 9 after the skipped week) ----------
questions <- list(
  list(
    id = "q1", type = "numeric", correct = 9.65, tolerance = 0.02, min_decimals = 2,
    text = "Assume that Plant_height is normally distributed. Run a linear regression to predict change in Plant_height given a change in Altitude. What percentage of variation in the dependent variable is explained by the model? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "In Jamovi's Linear Regression, put Plant_height in Dependent Variable and Altitude in Covariates, then request R² under Model Fit. The output gives R² = 0.09650. Convert this proportion to a percentage: $0.09650 \\times 100 = 9.65\\%$. Canvas allows an absolute margin of 0.02 around 9.65."
  ),
  list(
    id = "q2", type = "numeric", correct = -0.0417, tolerance = 0.002, min_decimals = 3,
    text = "Using the same linear model predicting Plant_height from Altitude, what is the slope of the regression line? Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = "Read the Altitude row in the Model Coefficients table. The slope estimate is −0.04168, meaning that predicted Plant_height decreases by about 0.04168 cm for every one-metre increase in altitude. Canvas allows an absolute margin of 0.002 around −0.0417."
  ),
  list(
    id = "q3", type = "single",
    text = "Now run a linear regression with Latitude as the independent variable and Root_radius as the dependent variable. What can you conclude about the model coefficients?",
    options = c("Both the intercept and the slope are significantly different from zero", "The intercept is significantly different from zero, but the slope is not significantly different from zero", "The intercept is not significantly different from zero, but the slope is significantly different from zero", "Neither the slope nor the intercept is significantly different from zero"),
    correct = "The intercept is significantly different from zero, but the slope is not significantly different from zero",
    explanation = "For Root_radius regressed on Latitude, the intercept is 0.49498 with p < 0.00001, while the Latitude slope is 0.00079 with p = 0.19963. Reject a zero intercept, but do not reject a zero slope because the slope's p-value exceeds 0.05."
  ),
  list(
    id = "q4", type = "numeric", correct = 8.0084, tolerance = 0.02, min_decimals = 2,
    text = "Use the same regression as in Questions 1 and 2, with Altitude as the independent variable and Plant_height as the dependent variable. Predict Plant_height at an altitude of 260 metres. Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "Using the rounded coefficients from the Canvas output, $\\widehat{Plant\\_height} = 18.84517 - 0.04168(260) = 8.00837$, which rounds to 8.0084. A prediction from the full-precision fitted coefficients is 8.0088 and is also well within Canvas's absolute margin of 0.02."
  ),
  list(
    id = "q5", type = "numeric", correct = -0.4168, tolerance = 0.02, min_decimals = 2,
    text = "Again using the regression of Plant_height on Altitude, suppose that you hike 10 metres higher. How much change in Plant_height would you predict? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "The slope gives the predicted change for a one-metre increase. For ten metres, multiply it by ten: $-0.04168 \\times 10 = -0.4168$ cm. The negative sign means that predicted plant height decreases. Canvas allows an absolute margin of 0.02."
  ),
  list(
    id = "q6", type = "single",
    text = "Plot a fitted regression line with Altitude as the independent variable and Leaf_Area as the dependent variable. For which altitude would you be most uncertain about predicting Leaf_Area, and why?",
    options = c("240 m because this would be extrapolating outside the measurement range of the data", "250 m because this would be extrapolating outside the measurement range of the data", "260 m because this would be extrapolating outside the measurement range of the data", "280 m because this would be extrapolating outside the measurement range of the data", "240 m because this would be interpolating too much within the measurement range of the data", "250 m because this would be interpolating too much within the measurement range of the data", "260 m because this would be interpolating too much within the measurement range of the data", "280 m because this would be interpolating too much within the measurement range of the data"),
    correct = "280 m because this would be extrapolating outside the measurement range of the data",
    explanation = "The observed altitudes run from approximately 238 to 262 metres. Of the choices, 280 m is outside that measurement range, so prediction there requires extrapolation and is most uncertain. The other values lie within the observed range and involve interpolation."
  ),
  list(
    id = "q7", type = "multiple",
    text = "Now suppose that you want to run a simple linear regression to predict Leaf_dry_matter from Latitude. Which of the following assumptions would you be violating? <strong>Check all that apply.</strong>",
    options = c("The relationship between the independent and dependent variables is linear", "For all values of the independent variable, the variance of the residuals is identical", "The adjusted coefficient of determination (adjusted R-squared) does not exceed the unadjusted coefficient of determination", "The residuals are normally distributed around the regression line", "None, because regression assumptions only apply to multiple linear regression, not simple linear regression"),
    correct = c("For all values of the independent variable, the variance of the residuals is identical", "The residuals are normally distributed around the regression line"),
    explanation = "The residual Shapiro–Wilk test gives p = 0.00125, so reject normally distributed residuals. A scatterplot also shows that residual variance increases with Latitude, violating homoscedasticity. The relationship appears approximately linear. The relationship between adjusted and unadjusted R² is not a regression assumption, and regression assumptions apply to simple as well as multiple regression. The fourth option corrects the Canvas PDF's erroneous reference to normality of the independent variable; the assumption concerns the residuals."
  ),
  list(
    id = "q8", type = "numeric", correct = 65.37, tolerance = 0.1, min_decimals = 1,
    text = "Run a multiple linear regression with Root_radius as the dependent variable and Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus as independent variables. Report the <strong>percentage</strong> of variation in Root_radius explained by the model, adjusted for the number of independent variables. Report your answer to <strong>at least 1 decimal place</strong>.",
    explanation = "Request Adjusted R² under Model Fit. The model gives adjusted R² = 0.65370, so the adjusted percentage of variation explained is $0.65370 \\times 100 = 65.37\\%$. Do not use the unadjusted R² = 0.65893. Canvas allows an absolute margin of 0.1 around 65.37."
  ),
  list(
    id = "q9", type = "multiple",
    text = "Using the same multiple regression as in Question 8, which coefficients are significant? <strong>Check all that apply.</strong>",
    options = c("The intercept", "Leaf_Carbon", "Leaf_Nitrogen", "Leaf_Phosphorus", "None of the above coefficients are significant"),
    correct = c("The intercept", "Leaf_Carbon", "Leaf_Nitrogen", "Leaf_Phosphorus"),
    explanation = "In the Model Coefficients table for Root_radius, every term has p < 0.05: the intercept, Leaf_Carbon, Leaf_Nitrogen, and Leaf_Phosphorus. Select all four coefficients and not 'None of the above'."
  ),
  list(
    id = "q10", type = "numeric", correct = 0.528, tolerance = 0.001, min_decimals = 3,
    text = "Again using the multiple regression from Question 8, predict Root_radius for a Sedum plant with Leaf_Carbon = 44%, Leaf_Nitrogen = 2%, and Leaf_Phosphorus = 1%. Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = "Substitute Leaf_Carbon = 44, Leaf_Nitrogen = 2, and Leaf_Phosphorus = 1 into the fitted multiple-regression equation, multiplying each value by its coefficient before adding the intercept. The full-precision prediction is 0.528016, which rounds to 0.528. Canvas allows an absolute margin of 0.001."
  )
)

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
    div(style = "margin-bottom: 25px; line-height: 1.45;",
        tags$p("This quiz focuses on the Week 10 lab material. Use the ",
               tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz9/Sedum_traits.csv", "Sedum_traits.csv", download = "Sedum_traits.csv"),
               " dataset. It contains trait measurements from S. acre, S. album, and S. sexangulare in the UK."),
        tags$details(tags$summary("Show the dataset columns"),
          tags$ol(
            tags$li("Plant"), tags$li("Species"), tags$li("Habitat"), tags$li("Leaf_Area (mm²)"),
            tags$li("Leaf_Thickness (cm)"), tags$li("Seed_dry_mass (μg)"), tags$li("Root_radius (mm)"),
            tags$li("Leaf_Carbon (%)"), tags$li("Leaf_Nitrogen (%)"), tags$li("Leaf_Phosphorus (%)"),
            tags$li("Plant_height (cm)"), tags$li("Leaf_dry_matter (leaf dry mass per unit leaf fresh mass)"),
            tags$li("Altitude (m)"), tags$li("Latitude")
          )),
        tags$p("You can revise and resubmit your answers.")),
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
