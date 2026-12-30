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
    return(list(correct = FALSE, close = FALSE, value = display_value,
                note = "Report your answer as an integer, with no decimal point."))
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
  if (q$type == "numeric_pair") {
    return(paste(vapply(q$fields, function(field) paste0(field$label, ": ", format_numeric_answer(field)), character(1)), collapse = "; "))
  }
  paste(q$correct, collapse = ", ")
}
check_question <- function(q, answer) {
  if (q$type == "numeric") {
    checked <- check_numeric(answer, q)
    return(list(correct = checked$correct, close = checked$close, user = checked$value, note = checked$note, correct_answer = get_correct_display(q)))
  }
  if (q$type == "numeric_pair") {
    checked <- lapply(q$fields, function(field) check_numeric(if (is.null(answer)) NULL else answer[[field$id]], field))
    return(list(
      correct = all(vapply(checked, `[[`, logical(1), "correct")), close = any(vapply(checked, `[[`, logical(1), "close")),
      user = paste(vapply(seq_along(q$fields), function(i) paste0(q$fields[[i]]$label, ": ", checked[[i]]$value), character(1)), collapse = "; "),
      note = paste(vapply(seq_along(q$fields), function(i) if (is.null(checked[[i]]$note)) "" else paste0(q$fields[[i]]$label, ": ", checked[[i]]$note), character(1)), collapse = " "),
      correct_answer = get_correct_display(q)
    ))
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

# ---------- Quiz content: Week 6 (Canvas) ----------
questions <- list(
  list(
    id = "q1", type = "single",
    text = "Suppose that you want to test whether the mean pH from 2010 is less than 4.8. Based on a Shapiro–Wilk test of normality and a Q–Q plot, what would be the most appropriate statistical test to use?",
    options = c("One sample t-test", "Independent samples t-test", "Paired samples t-test", "Wilcoxon test", "Mann–Whitney U test"),
    correct = "One sample t-test",
    explanation = "The question compares one sample with the specific value 4.8, so only a one-sample t-test or one-sample Wilcoxon test is relevant. In Jamovi, put pH_2010 in a One Sample T-Test and request the normality test and Q–Q plot. The Shapiro–Wilk p-value is 0.690 and the Q–Q plot is approximately diagonal, so there is no reason to reject normality. Use the one-sample Student's t-test."
  ),
  list(
    id = "q2", type = "numeric", correct = -3.28, tolerance = 0, decimals = 2,
    text = "Now run the appropriate test from Question 1. What is the test statistic? Report your answer to <strong>2 decimal places</strong>.",
    explanation = "In Jamovi's One Sample T-Test, put pH_2010 in Dependent Variables, select Student's, set the test value to 4.8, and choose the less-than alternative. The test statistic is −3.284, which rounds to −3.28."
  ),
  list(
    id = "q3", type = "single",
    text = "From the test run in Questions 1 and 2, what can you conclude?",
    options = c(
      "Fail to reject the null hypothesis that the mean pH in 2010 was 4.8 because P > 0.05",
      "Fail to reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05",
      "Reject the null hypothesis that the mean pH in 2010 was 4.8 because P > 0.05",
      "Reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05",
      "The test results are inconclusive"
    ),
    correct = "Reject the null hypothesis that the mean pH in 2010 was 4.8 because P < 0.05",
    explanation = "The one-sided test compares the null hypothesis that the mean is 4.8 with the alternative that it is below 4.8. Its p-value is less than 0.05, so reject the null hypothesis. The negative t statistic is consistent with the sample mean being below 4.8."
  ),
  list(
    id = "q4", type = "single",
    text = "Suppose that you want to test the null hypothesis that the mean pH from 2020 is 4.8 against the alternative that it is less than 4.8. Find the appropriate statistical test and run it in Jamovi. What is the correct test statistic, p-value, and conclusion?",
    options = c(
      "t = 1.357, P = 0.902; do not reject null hypothesis",
      "t = 1.357, P = 0.902; reject null hypothesis",
      "W = 73.00, p = 0.909; do not reject null hypothesis",
      "W = 73.00, p = 0.909; reject null hypothesis",
      "None of the above"
    ),
    correct = "W = 73.00, p = 0.909; do not reject null hypothesis",
    explanation = "For pH_2020, the Shapiro–Wilk test gives P = 0.018, so normality is rejected and a one-sample Wilcoxon test is appropriate. Set the test value to 4.8 and choose the less-than alternative. Jamovi reports W = 73.00 and p = 0.909. Because p > 0.05, do not reject the null hypothesis. Note that other software may report a different, but equivalent, Wilcoxon statistic."
  ),
  list(
    id = "q5", type = "single",
    text = "If we somehow knew that the true mean pH in 2020 was actually less than 4.8, what could we conclude about the statistical analysis from Question 4?",
    options = c("The analysis was correct", "There was a Type I error", "There was a Type II error", "There was a Type III error", "There was either a Type I or Type II error, but we cannot know which one"),
    correct = "There was a Type II error",
    explanation = "Question 4 fails to reject the null hypothesis. If the true mean really is below 4.8, that null hypothesis is false. Failing to reject a false null hypothesis is a Type II error. A Type I error would instead be rejecting a true null hypothesis."
  ),
  list(
    id = "q6", type = "single",
    text = "Suppose that you now want to test the hypothesis that soil pH increased from 2010 to 2020 (that is, the soil became less acidic). What would be the most appropriate statistical test?",
    options = c("One sample t-test", "Independent samples t-test", "Paired samples t-test", "Wilcoxon test", "Mann–Whitney U test"),
    correct = "Paired samples t-test",
    explanation = "Measurements in 2010 and 2020 are paired by location. Test the within-location differences, not two independent groups. In Jamovi's Paired Samples T-Test, enter pH_2010 and pH_2020 and check the normality of their differences. The Shapiro–Wilk p-value is 0.475, so there is no reason to reject normality and the paired Student's t-test is appropriate."
  ),
  list(
    id = "q7", type = "numeric", correct = 0.003, tolerance = 0, decimals = 3,
    text = "Run the most appropriate test identified in Question 6. If the null hypothesis is true and pH has not increased from 2010 to 2020, what is the probability of getting a test statistic as low as the one calculated from the test? Report your answer to <strong>3 decimal places</strong>.",
    explanation = "In Jamovi, enter pH_2010 as Measure 1 and pH_2020 as Measure 2, then select 'Measure 1 < Measure 2' to test for an increase. The output gives t = −3.234 and a one-sided p-value of 0.003. Thus the data support an increase in pH. The Canvas PDF called this acidification, but that reverses the direction: testing for acidification would use the opposite alternative and give p = 0.997."
  ),
  list(
    id = "q8", type = "single",
    text = "Now suppose that you want to test the null hypothesis that average 2020 soil pH is the same in North and South areas. Based on this dataset, which test should you run?",
    options = c("Student's independent samples t-test", "Welch's independent samples t-test", "Mann–Whitney U test", "Wilcoxon test", "Paired samples t-test"),
    correct = "Student's independent samples t-test",
    explanation = "North and South are independent groups. The normality check gives P = 0.179, so there is no reason to choose Mann–Whitney on normality grounds. Levene's test gives P = 0.085, so equal variances are not rejected and Student's independent-samples t-test is appropriate rather than Welch's test."
  ),
  list(
    id = "q9", type = "numeric", correct = 13, tolerance = 0, integer = TRUE,
    text = "How many degrees of freedom are there in the test identified in Question 8? Report your answer as an <strong>integer</strong>.",
    explanation = "Run Student's independent-samples t-test for pH_2020 by area and read the df column. Jamovi displays 13.00, which should be entered as the integer 13. The missing 2020 observation reduces the usable sample size."
  ),
  list(
    id = "q10", type = "single",
    text = "To what null distribution is the test statistic compared in the test run in Question 8?",
    options = c("Normal distribution", "Binomial distribution", "Poisson distribution", "Uniform distribution", "t-distribution", "F distribution"),
    correct = "t-distribution",
    explanation = "The independent-samples t statistic (2.096) is compared with a t-distribution with 13 degrees of freedom. The corresponding two-sided p-value is 0.056 when the null hypothesis of equal group means is true."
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
      .question-text { margin-bottom: 30px; line-height: 1.45; } .radio, .checkbox { margin: 12px 0; line-height: 1.4; }
      .radio label, .checkbox label { color: #d3d3d3; font-weight: normal; }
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
    id = "quiz-container", titlePanel("Statistics Quiz 6"),
    div(style = "margin-bottom: 25px; line-height: 1.45;",
        tags$p("This quiz focuses on the Week 6 material. Use the ",
               tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz6/old_forest_soil_pH.csv", "old_forest_soil_pH.csv", download = "old_forest_soil_pH.csv"),
               " dataset, which contains soil pH estimates from 16 old-growth forest locations in Scotland in 2010 and 2020. There is one missing 2020 value at location 8. You can revise and resubmit your answers.")),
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
