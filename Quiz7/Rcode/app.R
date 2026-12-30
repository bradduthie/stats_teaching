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
    id = "q1", type = "single",
    text = "Assume that you want to run an ANOVA to test the null hypothesis that mean player score is not different for different dam sizes. Before running the ANOVA, use Levene's test to test the null hypothesis that group variances are the same. What should you conclude?",
    options = c("Do not reject the null hypothesis of equal variances because F > 0.05", "Reject the null hypothesis of equal variances because F < 0.05", "Do not reject the null hypothesis because P > 0.05", "Reject the null hypothesis because P < 0.05", "None of the above"),
    correct = "Do not reject the null hypothesis because P > 0.05",
    explanation = "A Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place 'Score' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Next, check the 'Homogeneity test' box under 'Assumption Checks'. The Homogeneity of Variances table will appear in the right panel of jamovi. Levene's test gives p = 0.514. Because p > 0.05, do not reject the null hypothesis that the group variances are equal. The decision is based on the p-value, not on whether F is above or below 0.05."
  ),
  list(
    id = "q2", type = "numeric", correct = 0.7768, lower = 0.77, upper = 0.78, tolerance = 0, min_decimals = 2,
    answer_display = "Any value between 0.77 and 0.78 (F = 0.77680)",
    text = "Run the most appropriate test of the null hypothesis that mean player score does not differ among dam sizes. What is the test statistic? Report your answer to <strong>2 or more decimal places</strong>.",
    explanation = "The Levene's test from Question 1 confirms that we can run a one-way ANOVA instead of the non-parametric equivalent. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place 'Score' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Next, make sure that 'Assume equal (Fisher's)' is checked under Variances. An ANOVA output table will appear in the right panel with a test statistic of F = 0.77680. Therefore, any value between 0.77 and 0.78 is within the accepted answer range."
  ),
  list(
    id = "q3", type = "single",
    text = "Based on the output of the test in Question 2, what conclusion should you make?",
    options = c("Reject the null hypothesis that dam sizes have the same mean score", "Do not reject the null hypothesis that dam sizes have the same mean score", "Accept the null hypothesis that dam sizes have the same mean score", "Reject the null hypothesis that dam sizes have different mean scores", "None of the above"),
    correct = "Do not reject the null hypothesis that dam sizes have the same mean score",
    explanation = "The output table of the one-way ANOVA has a p-value of p = 0.464. Because this value is greater than 0.05, we do not reject the null hypothesis that group means are equal; that is, we do not reject the null hypothesis that dam sizes have the same mean player score. Note that we should never accept a null hypothesis. Failing to reject it does not prove that the means are identical, so 'accept the null hypothesis' is not the appropriate wording."
  ),
  list(
    id = "q4", type = "single",
    text = "Run a two-way ANOVA to test whether OS, Dam_size, and their interaction have a significant effect on player score. Which null hypothesis should be rejected?",
    options = c("Mean player score does not differ by OS", "Mean player score does not differ by dam size", "There is no interaction between OS and dam size", "We should reject more than one null hypothesis", "None of the above"),
    correct = "Mean player score does not differ by OS",
    explanation = "From the Analyses tab in jamovi, navigate to ANOVA, then choose 'ANOVA' again from the pull-down menu. Put 'OS' and 'Dam_size' into the Fixed Factors box, then put 'Score' into the Dependent Variable box so that the two-way ANOVA tests OS, Dam_size, and their interaction. From the ANOVA output table, the only p-value less than 0.05 is from the test of the effect of OS on player score (p = 0.022). The remaining p-values, for Dam_size and the OS-by-Dam_size interaction, are greater than 0.05. Therefore, the only null hypothesis that we should reject is that mean player score does not differ among operating system types."
  ),
  list(
    id = "q5", type = "numeric", correct = 32666.6428, tolerance = 2, min_decimals = 1,
    text = "Using the same two-way ANOVA as in Question 4, what is the sum of squares for the unexplained variation? Report your answer to <strong>1 or more decimal places</strong>.",
    explanation = "From the Analyses tab in jamovi, navigate to ANOVA, then choose 'ANOVA' again from the pull-down menu. Put 'OS' and 'Dam_size' into the Fixed Factors box, then put 'Score' into the Dependent Variable box to run the same two-way ANOVA as in Question 4, including the OS-by-Dam_size interaction. The sum of squares for the unexplained variation is the residual sum of squares from the ANOVA output table. This has a value of 32666.64278, so the reported answer is 32666.6428, with an accepted absolute margin of 2."
  ),
  list(
    id = "q6", type = "single",
    text = "Now suppose that you want to test the null hypothesis that mean Biodiversity investment does not differ with dam size. Test the assumptions of ANOVA. Based on these assumptions, what kind of test should you use?",
    options = c("One-way ANOVA", "Two-way ANOVA", "ANCOVA", "Wilcoxon signed-rank test", "Kruskal–Wallis test"),
    correct = "Kruskal–Wallis test",
    explanation = "A Shapiro–Wilk test of normality and Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place 'Biodiversity' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Next, check the 'Homogeneity test' and 'Normality test' boxes under 'Assumption Checks'. If we check the assumptions of ANOVA, the Shapiro–Wilk test of normality shows that we should reject the null hypothesis that Biodiversity investment is normally distributed (p < 0.001). Biodiversity investment is also an integer, which should make us suspicious of the assumption of normality. While ANOVA is robust to deviations from normality, here we should use the non-parametric Kruskal–Wallis test instead for the three independent dam-size groups."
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
    explanation = "The correct test to run here is the Kruskal–Wallis test. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA: Kruskal–Wallis' from the pull-down menu (the second-to-last option). Place 'Biodiversity' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Remember that a p-value is the probability of getting a test statistic as extreme as, or more extreme than, the one we calculated, assuming that the null hypothesis is true. We cannot know the probability that the null hypothesis, or the alternative hypothesis, is true from this p-value. The p-value of the Kruskal–Wallis test, shown under p in the output table, is 0.021. Here, this is the probability of getting our Chi-square value or higher if the null hypothesis is true. Because p < 0.05, reject the null hypothesis; the p-value is not the probability that the null hypothesis is true or false."
  ),
  list(
    id = "q8", type = "single",
    text = "<p><strong>New data for Questions 8–10</strong></p><p>A new sample contains 18 players, with six choosing each dam size. Enter the scores in a tidy format in jamovi.</p><table class=\"data-table\"><thead><tr><th>Small</th><th>Medium</th><th>Large</th></tr></thead><tbody><tr><td>113.1</td><td>101.7</td><td>127.0</td></tr><tr><td>96.4</td><td>86.3</td><td>125.1</td></tr><tr><td>95.7</td><td>87.3</td><td>103.8</td></tr><tr><td>110.2</td><td>69.2</td><td>100.4</td></tr><tr><td>86.8</td><td>77.9</td><td>110.9</td></tr><tr><td>123.0</td><td>107.1</td><td>128.6</td></tr></tbody></table><p>Suppose that you want to test the null hypothesis that players using small, medium, and large dams all have the same score. Based on your assumption checks, which type of test should you use?</p>",
    options = c("One-way ANOVA", "Two-way ANOVA", "ANCOVA", "Wilcoxon signed-rank test", "Kruskal–Wallis test"),
    correct = "One-way ANOVA",
    explanation = "A Shapiro–Wilk test of normality and Levene's homogeneity of variance test can be used by going to the Analysis tab of the jamovi toolbar and selecting ANOVA, then 'One-Way ANOVA' from the pull-down menu. After entering the new-player data in tidy format, place 'Score' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Next, check the 'Homogeneity test' and 'Normality test' boxes under 'Assumption Checks'. If we check the assumptions of ANOVA, the Shapiro–Wilk test of normality gives p = 0.233, and Levene's test gives p = 0.990. Since both of these p-values exceed 0.05, we do not reject the null hypothesis that the data are normally distributed, or the null hypothesis that the group variances are equal. It is therefore safe to use the one-way ANOVA for the three independent dam-size groups."
  ),
  list(
    id = "q9", type = "numeric", correct = 0.009, tolerance = 0.001, decimals = 3,
    text = "Using the new-player data in Question 8, run the most appropriate test of the null hypothesis that small, medium, and large dam groups all have the same mean score. What is the p-value? Report your answer to <strong>3 decimal places</strong>.",
    explanation = "We can run a one-way ANOVA to test the null hypothesis that players using small, medium, and large dams all have the same mean score. Go to the Analysis tab of the jamovi toolbar and select ANOVA, then 'One-Way ANOVA' from the pull-down menu. Place 'Score' into the Dependent Variables box and 'Dam_size' into the Grouping Variables box. Check the box for 'Assume equal (Fisher's)' under the Variances options, as justified by the assumption checks in Question 8. From the one-way ANOVA output table, we can see that p = 0.009 for the 18 new-player scores. Because p < 0.05, reject the null hypothesis that all three dam-size groups have the same mean score. Report the p-value as 0.009 to three decimal places; the accepted absolute margin is 0.001."
  ),
  list(
    id = "q10", type = "single",
    text = "Using the same new-player data, run Tukey's Honestly Significant Difference (HSD) test. Which two dam sizes have significantly different scores?",
    options = c("small and medium", "small and large", "medium and large", "all dam sizes are significantly different", "no dam sizes are significantly different"),
    correct = "medium and large",
    explanation = "There are two ways to conduct Tukey's HSD. One is to use the same One-Way ANOVA input as in Question 9 and open the 'Post-Hoc Tests' pull-down underneath it. Check the radio button for 'Tukey (equal variances)'. A table will appear in the right panel with comparisons between all combinations of small, medium, and large dams. The directly calculated Tukey-adjusted p-values from the 18 supplied scores are p = 0.00724189 for medium-large, p = 0.132099 for medium-small, and p = 0.309844 for large-small. Only the medium-large p-value is less than 0.05, so the medium and large dam groups have significantly different scores; the medium-small and large-small comparisons are not significant. Another approach is to set up an ANOVA by going to the ANOVA button in the jamovi toolbar and choosing 'ANOVA' from the pull-down menu. Put 'Dam_size' into Fixed Factors and 'Score' into Dependent Variable, then scroll down to the 'Post Hoc Tests' pull-down menu. Select 'Tukey' from the available checkboxes and put 'Dam_size' into the box to the right. A table of comparisons will appear with p_tukey as the last column, leading to the same conclusion. This significant pairwise difference agrees with the significant omnibus ANOVA in Question 9."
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
    id = "quiz-container", titlePanel("Statistics Quiz 7"),
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers ANOVA and associated tests. See ",
             stats_chapter(24, "Chapter 24: Analysis of variance"), ", ",
             stats_chapter(27, "Chapter 27: Two-way ANOVA"), ", and ",
             stats_chapter(28, "Chapter 28: ANOVA and associated tests"), " in the stats book."),
      tags$p("For Questions 1–7, download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats/data/power_up.csv", "power_up.csv", download = "power_up.csv")),
             " dataset introduced in ", stats_chapter(17, "Chapter 17: Probability and simulation"),
             ". Its categorical variables, including mobile-app operating system and dam type, are used to practise ANOVA and associated tests."),
      tags$p("Questions 8–10 use the new-player data shown in the quiz. There is no time limit, and you can revise and resubmit your answers.")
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
