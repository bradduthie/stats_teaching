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

# ---------- Quiz content ----------
questions <- list(
  list(
    id = "q1", type = "single",
    text = "Suppose that you want to test whether the mean pH from 2010 is less than 4.8. Based on a Shapiro–Wilk test of normality and a Q–Q plot, what would be the most appropriate statistical test to use?",
    options = c("One sample t-test", "Independent samples t-test", "Paired samples t-test", "Wilcoxon test", "Mann–Whitney U test"),
    correct = "One sample t-test",
    explanation = "Because we want to test if the mean of a sample is different from a specific value (4.8), we need to use either a one-sample t-test or a one-sample Wilcoxon test. We can eliminate the independent-samples t-test, paired-samples t-test, and Mann–Whitney U test because these compare two sets of measurements rather than comparing one sample with a fixed value. We should use a one-sample t-test if the data are normally distributed and a Wilcoxon test if they are not. To check normality, use the Assumption Checks option in jamovi. From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put 'pH_2010' into the Dependent Variables box, then check the boxes for 'Normality test' and 'Q-Q plot'. Since the data appear roughly along the diagonal line of the Q–Q plot, and we do not reject the null hypothesis of the Shapiro–Wilk normality test (P = 0.690), there is no evidence of departure from normality. We can therefore use the one-sample Student's t-test."
  ),
  list(
    id = "q2", type = "numeric", correct = -3.28, tolerance = 0, decimals = 2,
    text = "Now run the appropriate test from Question 1. What is the test statistic? Report your answer to <strong>2 decimal places</strong>.",
    explanation = "From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put 'pH_2010' into the Dependent Variables box and check the box for 'Student's' under the Tests options. Under Hypothesis, set the Test value to 4.8, then choose '< Test value' (the third radio button down). This tests the null hypothesis that the mean pH in 2010 is 4.8 against the one-sided alternative that it is less than 4.8. From the table to the right titled 'One Sample T-Test', the Student's row gives the test statistic t = −3.284, which rounds to −3.28 at 2 decimal places."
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
    explanation = "The test compares the null hypothesis that the mean pH in 2010 is 4.8 with the alternative that it is less than 4.8. In the same One Sample T-Test output used for Question 2, the Student's row reports t = −3.284 with 15 degrees of freedom and a one-sided p-value of 0.003 (0.002509 before rounding). Because P < 0.05, we reject the null hypothesis and conclude that there is evidence that mean pH in 2010 was less than 4.8. The negative test statistic is consistent with the observed sample mean of 4.4 being below the test value of 4.8."
  ),
  list(
    id = "q4", type = "single",
    text = "Suppose that you want to test the null hypothesis that the mean pH from 2020 is 4.8 against the alternative that it is less than 4.8. Find the appropriate statistical test and run it in jamovi. What is the correct test statistic, p-value, and conclusion?",
    options = c(
      "t = 1.357, P = 0.902; do not reject null hypothesis",
      "t = 1.357, P = 0.902; reject null hypothesis",
      "W = 73.00, p = 0.909; do not reject null hypothesis",
      "W = 73.00, p = 0.909; reject null hypothesis",
      "None of the above"
    ),
    correct = "W = 73.00, p = 0.909; do not reject null hypothesis",
    explanation = "From the jamovi toolbar, navigate to 'T-Tests', then select 'One Sample T-Test' from the pull-down menu. Put 'pH_2020' into the Dependent Variables box. Under Assumption Checks, request the normality test and Q–Q plot. The Shapiro–Wilk test rejects the null hypothesis that the data are normally distributed (P = 0.018), so it is necessary to use a Wilcoxon rank test instead of a Student's t-test. Check the box for 'Wilcoxon rank' under the Tests options. Under Hypothesis, set the Test value to 4.8, then choose '< Test value' (the third radio button down), which tests the null hypothesis of no difference from 4.8 against the alternative that 2020 pH is lower. In the Wilcoxon W output, the test statistic is W = 73.00 and the one-sided p-value is 0.909. Because P > 0.05, we do not reject the null hypothesis. Other software may report a different but equivalent form of the Wilcoxon statistic."
  ),
  list(
    id = "q5", type = "single",
    text = "If we somehow knew that the true mean pH in 2020 was actually less than 4.8, what could we conclude about the statistical analysis from Question 4?",
    options = c("The analysis was correct", "There was a Type I error", "There was a Type II error", "There was a Type III error", "There was either a Type I or Type II error, but we cannot know which one"),
    correct = "There was a Type II error",
    explanation = "In Question 4, we failed to reject the null hypothesis. A Type I error occurs when we reject the null hypothesis but it is actually true. A Type II error occurs when we fail to reject the null hypothesis but it is actually false. A Type III error is not something that we have learned; it is sometimes defined as a situation in which the null hypothesis is correctly rejected, but for the wrong reason. If the true mean pH in 2020 was less than 4.8, then the null hypothesis that the mean was 4.8 was false. Because we failed to reject that false null hypothesis, the analysis resulted in a Type II error, not a Type I error."
  ),
  list(
    id = "q6", type = "single",
    text = "Suppose that you now want to test the hypothesis that soil pH increased from 2010 to 2020 (that is, the soil became less acidic). What would be the most appropriate statistical test?",
    options = c("One sample t-test", "Independent samples t-test", "Paired samples t-test", "Wilcoxon test", "Mann–Whitney U test"),
    correct = "Paired samples t-test",
    explanation = "The data for this test are naturally paired by location: each 2010 measurement is paired with the 2020 measurement at the same location. We therefore want to know whether the within-location change in pH between 2010 and 2020 is positive on average, rather than compare two independent groups. From the jamovi toolbar, navigate to 'T-Tests', then select 'Paired Samples T-Test' from the pull-down menu. Put 'pH_2010', then 'pH_2020', into the Paired Variables box so that they are Measure 1 and Measure 2, respectively. With this ordering, an increase in pH corresponds to Measure 1 < Measure 2 and a negative Measure 1 − Measure 2 difference. Do not forget the Assumption Checks: request the normality test (and Q–Q plot) to assess whether the paired differences between years are normally distributed. The Shapiro–Wilk test gives P = 0.475, so there is no reason to reject the null hypothesis that the differences are normally distributed. We can therefore use the paired Student's t-test instead of the nonparametric Wilcoxon test."
  ),
  list(
    id = "q7", type = "numeric", correct = 0.003, tolerance = 0, decimals = 3,
    text = "Run the most appropriate test identified in Question 6. If the null hypothesis is true and pH has not increased from 2010 to 2020, what is the probability of getting a test statistic as low as the one calculated from the test? Report your answer to <strong>3 decimal places</strong>.",
    explanation = "From the jamovi toolbar, navigate to 'T-Tests', then select 'Paired Samples T-Test' from the pull-down menu. Put 'pH_2010', then 'pH_2020', into the Paired Variables box, making pH_2010 Measure 1 and pH_2020 Measure 2, and check 'Student's' under the Tests options. Under Hypothesis, choose 'Measure 1 < Measure 2' (the third radio button down). This is the direction that tests for an increase in pH: 2010 pH is lower than 2020 pH, so the paired Measure 1 − Measure 2 difference is negative. In the table titled 'Paired Samples T-Test', the Student's row gives t = −3.234 with 14 degrees of freedom and the corresponding one-sided p-value of 0.003. The p-value is the probability of getting a result as extreme or more extreme in the specified direction than the one observed, assuming that the null hypothesis of no increase is true, so the answer to report is 0.003. Because P < 0.05, the data support an increase in pH (soil becoming less acidic). Choosing 'Measure 1 > Measure 2' would instead test for a decrease in pH (acidification); given the observed negative difference, that opposite alternative gives p = 0.997, not 0.003."
  ),
  list(
    id = "q8", type = "single",
    text = "Now suppose that you want to test the null hypothesis that average 2020 soil pH is the same in North and South areas. Based on this dataset, which test should you run?",
    options = c("Student's independent samples t-test", "Welch's independent samples t-test", "Mann–Whitney U test", "Wilcoxon test", "Paired samples t-test"),
    correct = "Student's independent samples t-test",
    explanation = "Here we need to test whether there is a difference between two independent groups, North and South, so we can eliminate the one-sample Wilcoxon test and paired-samples t-test, which do not test for differences between independent groups. From the jamovi toolbar, navigate to 'T-Tests', then select 'Independent Samples T-Test'. Put 'pH_2020' in Dependent Variables and 'Area' in Grouping Variable. The choice between Student's t-test, Welch's t-test, and the Mann–Whitney U test comes down to the Assumption Checks. Request the normality test and Q–Q plot: if we reject the null hypothesis that the data are normally distributed, we should use the Mann–Whitney U test. There is no reason to reject normality here (Shapiro–Wilk P = 0.179), so we do not use Mann–Whitney. Next, request the homogeneity-of-variance test. If Levene's test rejects the null hypothesis that the groups have equal variances, we need Welch's t-test. There is no reason to reject equal variances (P = 0.085), so we can continue with Student's independent-samples t-test, selected under Tests. The default two-sided alternative tests whether the North and South means differ, against the null hypothesis that they are the same."
  ),
  list(
    id = "q9", type = "numeric", correct = 13, tolerance = 0, integer = TRUE,
    text = "How many degrees of freedom are there in the test identified in Question 8? Report your answer as an <strong>integer</strong>.",
    explanation = "Run Student's independent-samples t-test with 'pH_2020' as the dependent variable and 'Area' as the grouping variable, as in Question 8. In the Independent Samples T-Test table, find the value under 'df' in the Student's t row. The value given is 13.00, which is reported as the integer 13. This also follows from the sample sizes: location 8 has a missing 2020 value, leaving 7 North and 8 South observations, so Student's independent-samples test has $n_{North} + n_{South} - 2 = 7 + 8 - 2 = 13$ degrees of freedom."
  ),
  list(
    id = "q10", type = "single",
    text = "To what null distribution is the test statistic compared in the test run in Question 8?",
    options = c("Normal distribution", "Binomial distribution", "Poisson distribution", "Uniform distribution", "t-distribution", "F distribution"),
    correct = "t-distribution",
    explanation = "The independent-samples t-test compares the test statistic t = 2.096 with a t-distribution with 13 degrees of freedom. It then finds the probability of obtaining a result as extreme or more extreme than the observed statistic, assuming that the statistic was calculated from data for which the North and South groups have the same true mean pH. For the two-sided test in Question 8, this probability is P = 0.056. Thus the appropriate null distribution is the t-distribution, not the normal, binomial, Poisson, uniform, or F distribution; because 0.056 > 0.05, the result does not reject equal group means at the 0.05 level."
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
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers one-sample, paired, and independent-samples tests. See ",
             stats_chapter(22, "Chapter 22: The t-test"), " and ",
             stats_chapter(23, "Chapter 23: Hypothesis testing and t-tests"), " in the stats book."),
      tags$p("Download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz6/old_forest_soil_pH.csv", "old_forest_soil_pH.csv", download = "old_forest_soil_pH.csv")),
             " dataset. It contains estimates of soil pH from 16 locations in old-growth forest in Scotland in 2010 and 2020. There is one missing 2020 value at location 8."),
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
