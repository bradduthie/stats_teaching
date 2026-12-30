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
    id = "q1", type = "numeric", correct = 61, tolerance = 0, integer = TRUE,
    text = "<p><strong>Diving data for Questions 1–4</strong></p><p>You recorded the diving behaviour of grey seals, California sea lions, and Southern sea lions during the day and night. If pinnipeds are equally likely to dive during the day and night, what should be the expected count of day dives for this dataset? Write your answer as an <strong>integer</strong>.</p>",
    explanation = "There are 122 observations in this dataset, and dive time can be either day or night, giving two possible outcomes. If day and night dives are equally likely, the expected proportion for each outcome is 1/2 = 0.5. Consequently, the expected count of day dives is the total sample size multiplied by this proportion: 122 × 0.5 = 122/2 = 61. The expected count of night dives is also 61, but the question asks specifically for the expected count of day dives."
  ),
  list(
    id = "q2", type = "single",
    text = "Test the null hypothesis that there is no difference between expected and observed dive-time counts, assuming equal expected counts of day and night dives. From the Chi-square goodness-of-fit test in jamovi, what should you conclude?",
    options = c("Reject the null hypothesis because the Chi-square test statistic is greater than 0.05", "Do not reject the null hypothesis because the Chi-square test statistic is greater than 0.05", "Reject the null hypothesis because the p-value is greater than 0.05", "Do not reject the null hypothesis because the p-value is greater than 0.05", "Reject the null hypothesis because the Chi-square test statistic is greater than the p-value", "Do not reject the null hypothesis because the Chi-square test statistic is greater than the p-value"),
    correct = "Do not reject the null hypothesis because the p-value is greater than 0.05",
    explanation = "To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put 'Dive_time' into the variable box. The Chi-Square Goodness of Fit table will appear in the right panel. The Chi-square statistic is 0.52459, and the p-value is 0.46889. Because p > 0.05, do not reject the null hypothesis that the expected and observed dive-time counts are the same, with equal expected counts of day and night dives. As always, reject the null hypothesis if p < 0.05; the decision is based on the p-value, not on comparing the Chi-square statistic itself with 0.05 or with the p-value."
  ),
  list(
    id = "q3", type = "numeric", correct = 0.0119, tolerance = 0, decimals = 4,
    text = "Use a Chi-square goodness-of-fit test to see whether observations are equally frequent for all three pinniped species. What is the p-value? Report your answer to <strong>4 decimal places</strong>.",
    explanation = "To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put 'Species' into the variable box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The expected count is 40.666 for each of the three species. The Chi-square statistic is 8.86885, and the unrounded p-value is 0.01186, which is 0.0119 to four decimal places. Because p < 0.05, reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies; the observations are not equally frequent across all three species."
  ),
  list(
    id = "q4", type = "numeric", correct = 2.3348, tolerance = 0.02, min_decimals = 2,
    text = "Now test the null hypothesis that there is no association between species and dive time. What is the Chi-square test statistic? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'Independent Samples: Chi-Square Test of Association' from the pull-down menu. In the panel that opens, put 'Species' into the Rows box and 'Dive_time' into the Columns box; the order does not matter, so reversing these is fine. The contingency tables and test output will appear in the right panel. The Chi-square statistic is 2.33476, and the p-value is 0.31118. Because p > 0.05, do not reject the null hypothesis that there is no association between species and dive time. The accepted absolute margin is 0.02 around 2.3348."
  ),
  list(
    id = "q5", type = "single",
    text = "Again, test the null hypothesis that there is no association between species and dive time. What is the most appropriate conclusion?",
    options = c("Reject the null hypothesis because the Chi-square value is less than 0.05", "Do not reject the null hypothesis because the Chi-square value is greater than 0.05", "Reject the null hypothesis because the p-value is less than 0.05", "Do not reject the null hypothesis because the p-value is less than 0.05", "Reject the null hypothesis because the p-value is greater than 0.05", "Do not reject the null hypothesis because the p-value is greater than 0.05"),
    correct = "Do not reject the null hypothesis because the p-value is greater than 0.05",
    explanation = "To answer this question, navigate to the Analyses tab in jamovi and select 'Frequencies', then 'Independent Samples: Chi-Square Test of Association' from the pull-down menu. In the panel that opens, put 'Species' into the Rows box and 'Dive_time' into the Columns box; the order does not matter, so reversing these is fine. The contingency tables and test output will appear in the right panel. The Chi-square statistic is 2.33476, and the p-value is 0.31118. Because p > 0.05, do not reject the null hypothesis that there is no association between species and dive time. The Chi-square statistic itself is not compared with 0.05; the conclusion follows from the p-value."
  ),
  list(
    id = "q6", type = "numeric", correct = 4.6207, tolerance = 0.02, min_decimals = 2,
    text = "<p><strong>Colleague observations for Questions 6–7</strong></p><p>A colleague observed pinnipeds at a different location and reported these counts:</p><table class=\"data-table\"><thead><tr><th>Species</th><th>Count</th></tr></thead><tbody><tr><td>California sea lion</td><td>15</td></tr><tr><td>Grey seal</td><td>6</td></tr><tr><td>Southern sea lion</td><td>8</td></tr></tbody></table><p>Run a Chi-square goodness-of-fit test for equal species frequencies. What is the test statistic? Report your answer to <strong>2 or more decimal places</strong>.</p>",
    explanation = "First create a new dataset in jamovi with two columns, 'Species' and 'Counts', and enter California sea lion with a count of 15, Grey seal with a count of 6, and Southern sea lion with a count of 8. With these data input, navigate to the Analyses tab and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put 'Species' into the variable box, then put 'Counts' into the 'Counts (optional)' box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The total count is 15 + 6 + 8 = 29, so the expected count under equal frequencies is 29/3 = 9.667 for each species. The Chi-square statistic is 4.62069, and the p-value is 0.09923. Because p > 0.05, do not reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies. In plain language, there is no evidence that dive frequencies differ among the three species. The accepted absolute margin is 0.02 around 4.6207."
  ),
  list(
    id = "q7", type = "single",
    text = "Based on the colleague-observation goodness-of-fit test in Question 6, what should you tell your colleague?",
    options = c("There is no evidence that there is a difference in dive frequency among the three species", "There is strong evidence that there is a difference in dive frequency among the three species", "California sea lions clearly dive more frequently than the other two species", "A Chi-square goodness-of-fit test is not possible with these data"),
    correct = "There is no evidence that there is a difference in dive frequency among the three species",
    explanation = "First create a new dataset in jamovi with two columns, 'Species' and 'Counts', and enter California sea lion with a count of 15, Grey seal with a count of 6, and Southern sea lion with a count of 8. With these data input, navigate to the Analyses tab and select 'Frequencies', then 'N Outcomes: Chi-Square Goodness of Fit' from the pull-down menu. In the panel that opens, put 'Species' into the variable box, then put 'Counts' into the 'Counts (optional)' box. The Chi-Square Goodness of Fit table will appear in the right panel along with the p-value. The total count is 29, so the expected count under equal frequencies is 29/3 = 9.667 for each species. The Chi-square statistic is 4.62069, and the p-value is 0.09923. Because p > 0.05, do not reject the null hypothesis that the expected dive frequencies are the same as the observed dive frequencies. In plain language, there is no evidence that dive frequencies differ among the three species. This does not prove that their frequencies are identical, so we should not claim either strong evidence of a difference or that California sea lions clearly dive more frequently."
  ),
  list(
    id = "q8", type = "single",
    text = "<p><strong>Angola soils for Questions 8–10</strong></p><p>Use the Angola_soils.csv dataset. Suppose that you want to test whether different pairs of nutrient concentrations (Nitrogen, Potassium, and Phosphorus) are significantly correlated. For which pair would a Pearson product-moment correlation test be appropriate?</p>",
    options = c("Nitrogen and Potassium", "Nitrogen and Phosphorus", "Potassium and Phosphorus", "Any combination of nutrient variables would be appropriate", "No combination of nutrient variables would be appropriate"),
    correct = "Nitrogen and Phosphorus",
    explanation = "To answer this question, we need to run a Shapiro–Wilk test of normality on each of the three nutrient variables. In jamovi, go to Exploration, then choose 'Descriptives' from the pull-down menu. Place all three nutrient variables, 'Nitrogen', 'Potassium', and 'Phosphorus', into the Variables box, then select the 'Shapiro–Wilk' test from the Statistics pull-down menu below. A table of Descriptives will appear and reveal that for Nitrogen and Phosphorus, p > 0.05, so we do not reject normality for either variable and a Pearson product-moment correlation is appropriate for these two variables. In contrast, the p-value for Potassium is much less than 0.05, meaning that we reject the null hypothesis that it is normally distributed. Consequently, a Spearman rank correlation coefficient would be more appropriate for pairs containing Potassium."
  ),
  list(
    id = "q9", type = "numeric", correct = 0.9402, tolerance = 0.02, min_decimals = 2,
    text = "Run the most appropriate test of the null hypothesis that Nitrogen and Potassium concentrations are not correlated. What is the p-value? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "Because the Shapiro–Wilk test in Question 8 shows that Potassium is not normally distributed, a Spearman rank correlation coefficient test is needed. To run this test, navigate to the Analyses tab in jamovi and choose 'Regression' from the toolbar, then select 'Correlation Matrix' from the pull-down menu. Place 'Nitrogen' and 'Potassium' into the box on the right. Make sure that only 'Spearman' is selected. From the output table, the p-value is 0.94024. Because p > 0.05, do not reject the null hypothesis that Nitrogen and Potassium concentrations are not correlated; there is no evidence of a correlation between them. The accepted absolute margin is 0.02 around 0.9402."
  ),
  list(
    id = "q10", type = "single",
    text = "Run the most appropriate test of the null hypothesis that Nitrogen and Phosphorus concentrations are not correlated. What should you conclude, and why?",
    options = c("There is no evidence that Nitrogen and Phosphorus concentrations are correlated", "There is evidence that Nitrogen and Phosphorus concentrations are correlated", "There is evidence that Nitrogen and Phosphorus are not normally distributed", "There is evidence that Nitrogen and Phosphorus are negatively correlated", "None of the above choices are correct"),
    correct = "There is no evidence that Nitrogen and Phosphorus concentrations are correlated",
    explanation = "Because the Shapiro–Wilk tests in Question 8 do not reject normality for Nitrogen or Phosphorus, a Pearson product-moment correlation is most appropriate to use. To run this test, navigate to the Analyses tab in jamovi and choose 'Regression' from the toolbar, then select 'Correlation Matrix' from the pull-down menu. Place 'Nitrogen' and 'Phosphorus' into the box on the right. Make sure that only 'Pearson' is selected. From the output table, the correlation coefficient is r = 0.01253, and the p-value is 0.93188. Because p > 0.05, do not reject the null hypothesis that Nitrogen and Phosphorus concentrations are not correlated. There is no evidence that Nitrogen and Phosphorus concentrations are correlated, either positively or negatively; the normality tests also provide no evidence that either variable is non-normal."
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
      @media (max-width: 700px) { body { font-size: 15pt; } .well { padding: 16px; } }
    ")),
    tags$script(HTML("
      function typesetQuizMath() { if (window.MathJax && window.MathJax.typesetPromise) { window.MathJax.typesetPromise().catch(function(err) { console.error(err.message); }); } }
      $(document).on('shiny:value', function() { setTimeout(typesetQuizMath, 100); });
      $(document).ready(function() { setTimeout(typesetQuizMath, 500); });
    "))
  ),
  div(
    id = "quiz-container", titlePanel("Statistics Quiz 8"),
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers Chi-square tests and correlation. See ",
             stats_chapter(29, "Chapter 29: Frequency and count data"), ", ",
             stats_chapter(30, "Chapter 30: Correlation"), ", and ",
             stats_chapter(31, "Chapter 31: Analysis of counts and correlations"), " in the stats book."),
      tags$p("For Questions 1–4, download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz8/dive_data.csv", "dive_data.csv", download = "dive_data.csv")),
             " dataset. It contains day and night diving observations for grey seals, California sea lions, and Southern sea lions."),
      tags$p("For Questions 8–10, download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats/data/Angola_soils.csv", "Angola_soils.csv", download = "Angola_soils.csv")),
             " dataset introduced in ", stats_chapter(28, "Chapter 28: ANOVA and associated tests"),
             ". Questions 6–7 use the colleague observations shown in the quiz."),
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
