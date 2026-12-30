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

# ---------- Quiz content: Week 8 (Canvas; presented as Quiz 7 after the skipped week) ----------
questions <- list(
  list(
    id = "q1", type = "single",
    text = "Assume that you want to run an ANOVA to test the null hypothesis that mean player score is not different for different dam sizes. Before running the ANOVA, use Levene's test to test the null hypothesis that group variances are the same. What should you conclude?",
    options = c("Do not reject the null hypothesis of equal variances because F > 0.05", "Reject the null hypothesis of equal variances because F < 0.05", "Do not reject the null hypothesis because P > 0.05", "Reject the null hypothesis because P < 0.05", "None of the above"),
    correct = "Do not reject the null hypothesis because P > 0.05",
    explanation = "In Jamovi's One-Way ANOVA, put Score in Dependent Variables and Dam_size in Grouping Variables, then select Homogeneity test under Assumption Checks. Levene's test gives p = 0.514. Because p > 0.05, do not reject the null hypothesis of equal variances. The decision is based on the p-value, not on whether F is above or below 0.05."
  ),
  list(
    id = "q2", type = "numeric", correct = 0.7768, lower = 0.77, upper = 0.78, tolerance = 0, min_decimals = 2,
    answer_display = "Any value between 0.77 and 0.78 (F = 0.77680)",
    text = "Run the most appropriate test of the null hypothesis that mean player score does not differ among dam sizes. What is the test statistic? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "Because Levene's test does not reject equal variances, run a one-way Fisher ANOVA with Score as the dependent variable and Dam_size as the grouping variable. The ANOVA table gives F = 0.77680, so any value between 0.77 and 0.78 is within the accepted answer range."
  ),
  list(
    id = "q3", type = "single",
    text = "Based on the output of the test in Question 2, what conclusion should you make?",
    options = c("Reject the null hypothesis that dam sizes have the same mean score", "Do not reject the null hypothesis that dam sizes have the same mean score", "Accept the null hypothesis that dam sizes have the same mean score", "Reject the null hypothesis that dam sizes have different mean scores", "None of the above"),
    correct = "Do not reject the null hypothesis that dam sizes have the same mean score",
    explanation = "The one-way ANOVA gives p = 0.464. Since p > 0.05, do not reject the null hypothesis that mean scores are equal across dam sizes. This is not proof that the means are identical, so 'accept the null hypothesis' is not the appropriate wording."
  ),
  list(
    id = "q4", type = "single",
    text = "Run a two-way ANOVA to test whether OS, Dam_size, and their interaction have a significant effect on player score. Which null hypothesis should be rejected?",
    options = c("Mean player score does not differ by OS", "Mean player score does not differ by dam size", "There is no interaction between OS and dam size", "We should reject more than one null hypothesis", "None of the above"),
    correct = "Mean player score does not differ by OS",
    explanation = "In Jamovi's factorial ANOVA, put OS and Dam_size in Fixed Factors and Score in Dependent Variable, including their interaction. The only p-value below 0.05 is for OS (p = 0.022). Reject only the null hypothesis that mean player score does not differ by operating system."
  ),
  list(
    id = "q5", type = "numeric", correct = 32666.6428, tolerance = 2, min_decimals = 1,
    text = "Using the same two-way ANOVA as in Question 4, what is the sum of squares for the unexplained variation? Report your answer to <strong>1 or more decimal places</strong>.",
    explanation = "The unexplained variation is the residual sum of squares in the two-way ANOVA table. With Score as the dependent variable and OS, Dam_size, and their interaction in the model, the residual sum of squares is 32666.64278. Canvas allows an absolute margin of 2."
  ),
  list(
    id = "q6", type = "single",
    text = "Now suppose that you want to test the null hypothesis that mean Biodiversity investment does not differ with dam size. Test the assumptions of ANOVA. Based on these assumptions, what kind of test should you use?",
    options = c("One-way ANOVA", "Two-way ANOVA", "ANCOVA", "Wilcoxon signed-rank test", "Kruskal–Wallis test"),
    correct = "Kruskal–Wallis test",
    explanation = "For Biodiversity by Dam_size, the Shapiro–Wilk test gives p < 0.001, rejecting normality; Biodiversity is also an integer variable. Although ANOVA can tolerate some departures from normality, the intended choice here is the nonparametric Kruskal–Wallis test for the three independent dam-size groups."
  ),
  list(
    id = "q7", type = "single",
    text = "Run the appropriate test of the null hypothesis that Biodiversity investment does not differ with dam size. Based on the output, what is the most accurate conclusion?",
    options = c(
      "The probability that the null hypothesis is true is P = 0.021",
      "The probability that the null hypothesis is false is P = 0.021",
      "If the null hypothesis is true, the probability of getting our Chi-square value or higher is P = 0.021",
      "If the null hypothesis is true, the probability of getting our Chi-square value or lower is P = 0.021",
      "The probability that the null hypothesis is true is P = 0.082",
      "The probability that the null hypothesis is false is P = 0.082",
      "If the null hypothesis is true, the probability of getting our F value or higher is P = 0.082",
      "If the null hypothesis is true, the probability of getting our F value or lower is P = 0.082"
    ),
    correct = "If the null hypothesis is true, the probability of getting our Chi-square value or higher is P = 0.021",
    explanation = "The Kruskal–Wallis output gives p = 0.021. This is the probability, assuming the null hypothesis is true, of obtaining a Chi-square statistic at least as large as the observed value. It is not the probability that the null hypothesis is true or false."
  ),
  list(
    id = "q8", type = "single",
    text = "<p><strong>New data for Questions 8–10</strong></p><p>A new sample contains 18 players, with six choosing each dam size. Enter the scores in a tidy format in Jamovi.</p><table class=\"data-table\"><thead><tr><th>Small</th><th>Medium</th><th>Large</th></tr></thead><tbody><tr><td>113.1</td><td>101.7</td><td>127.0</td></tr><tr><td>96.4</td><td>86.3</td><td>125.1</td></tr><tr><td>95.7</td><td>87.3</td><td>103.8</td></tr><tr><td>110.2</td><td>69.2</td><td>100.4</td></tr><tr><td>86.8</td><td>77.9</td><td>110.9</td></tr><tr><td>123.0</td><td>107.1</td><td>128.6</td></tr></tbody></table><p>Suppose that you want to test the null hypothesis that players using small, medium, and large dams all have the same score. Based on your assumption checks, which type of test should you use?</p>",
    options = c("One-way ANOVA", "Two-way ANOVA", "ANCOVA", "Wilcoxon signed-rank test", "Kruskal–Wallis test"),
    correct = "One-way ANOVA",
    explanation = "For the new-player data, the Shapiro–Wilk test gives p = 0.233 and Levene's test gives p = 0.990. Both p-values exceed 0.05, so neither normality nor equal variances is rejected. A one-way ANOVA is therefore appropriate for the three independent dam-size groups."
  ),
  list(
    id = "q9", type = "numeric", correct = 0.009, tolerance = 0.001, decimals = 3,
    text = "Using the new-player data in Question 8, run the most appropriate test of the null hypothesis that small, medium, and large dam groups all have the same mean score. What is the p-value? Report your answer to <strong>3 decimal places</strong>.",
    explanation = "A one-way Fisher ANOVA on the 18 new-player scores gives p ≈ 0.009. Since p < 0.05, reject the null hypothesis that all three dam-size groups have the same mean score. Canvas allows an absolute margin of 0.001."
  ),
  list(
    id = "q10", type = "single",
    text = "Using the same new-player data, run Tukey's Honestly Significant Difference (HSD) test. Which two dam sizes have significantly different scores?",
    options = c("small and medium", "small and large", "medium and large", "all dam sizes are significantly different", "no dam sizes are significantly different"),
    correct = "medium and large",
    explanation = "The Tukey HSD comparison identifies a significant difference between the medium and large dam groups; the other pairwise comparisons are not significant. This agrees with the significant omnibus ANOVA in Question 9. The Canvas PDF's comment claiming that no pairs differ lists p-values inconsistent with the supplied 18 scores, so the answer here is calculated directly from those data."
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
      @media (max-width: 700px) { body { font-size: 15pt; } .well { padding: 16px; } }
    ")),
    tags$script(HTML("
      function typesetQuizMath() { if (window.MathJax && window.MathJax.typesetPromise) { window.MathJax.typesetPromise().catch(function(err) { console.error(err.message); }); } }
      $(document).on('shiny:value', function() { setTimeout(typesetQuizMath, 100); });
      $(document).ready(function() { setTimeout(typesetQuizMath, 500); });
    "))
  ),
  div(
    id = "quiz-container", titlePanel("Statistics Quiz 7"),
    div(style = "margin-bottom: 25px; line-height: 1.45;",
        tags$p("This quiz focuses on the Week 8 lab material (Week 7 was skipped). Use the ",
               tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz7/power_up.csv", "power_up.csv", download = "power_up.csv"),
               " dataset from Week 4 for Questions 1–7. Its categorical variables, including operating system and dam size, are used here to practise ANOVA and associated tests. Questions 8–10 use the new data shown in the quiz.")),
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
