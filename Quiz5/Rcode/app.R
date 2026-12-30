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
  if (!is.null(q$min_decimals)) {
    return(format(q$correct, scientific = FALSE, trim = TRUE, nsmall = q$min_decimals))
  }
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
  if (!is.finite(number)) {
    return(list(correct = FALSE, close = FALSE, value = display_value,
                note = "Please enter a valid number."))
  }
  if (!is.null(q$integer) && q$integer && grepl("\\.", parsed$original)) {
    return(list(correct = FALSE, close = FALSE, value = display_value,
                note = "Report your answer as an integer, with no decimal point."))
  }

  precision_ok <- TRUE
  precision_note <- NULL
  if (!is.null(q$decimals)) {
    actual <- count_decimals(parsed$original)
    precision_ok <- actual == q$decimals
    precision_note <- paste0("Report your answer to exactly ", q$decimals,
                             " decimal place", if (q$decimals == 1) "" else "s", ".")
  } else if (!is.null(q$min_decimals)) {
    actual <- count_decimals(parsed$original)
    precision_ok <- actual >= q$min_decimals
    precision_note <- paste0("Report your answer to at least ", q$min_decimals,
                             " decimal place", if (q$min_decimals == 1) "" else "s", ".")
  } else if (!is.null(q$sigfigs)) {
    actual <- count_sigfigs(parsed$original)
    precision_ok <- actual == q$sigfigs
    precision_note <- paste0("Report your answer to exactly ", q$sigfigs,
                             " significant figure", if (q$sigfigs == 1) "" else "s", ".")
  }

  tolerance <- if (is.null(q$tolerance)) 0 else q$tolerance
  if (!is.null(q$lower) && !is.null(q$upper)) {
    within <- number >= q$lower - tolerance - 1e-12 && number <= q$upper + tolerance + 1e-12
  } else {
    epsilon <- 1e-12 * max(1, abs(q$correct))
    within <- abs(number - q$correct) <= tolerance + epsilon
  }

  if (within && precision_ok) {
    return(list(correct = TRUE, close = FALSE, value = display_value, note = NULL))
  }
  if (within && !precision_ok) {
    return(list(correct = FALSE, close = TRUE, value = display_value, note = precision_note))
  }
  note <- "The numerical value is outside the accepted answer or margin of error."
  if (!precision_ok) note <- paste(note, precision_note)
  list(correct = FALSE, close = FALSE, value = display_value, note = note)
}

get_correct_display <- function(q) {
  if (q$type == "numeric") return(format_numeric_answer(q))
  if (q$type == "numeric_pair") {
    return(paste(vapply(q$fields, function(field) {
      paste0(field$label, ": ", format_numeric_answer(field))
    }, character(1)), collapse = "; "))
  }
  paste(q$correct, collapse = ", ")
}

check_question <- function(q, answer) {
  if (q$type == "numeric") {
    checked <- check_numeric(answer, q)
    return(list(correct = checked$correct, close = checked$close, user = checked$value,
                note = checked$note, correct_answer = get_correct_display(q)))
  }
  if (q$type == "numeric_pair") {
    checked <- lapply(q$fields, function(field) {
      check_numeric(if (is.null(answer)) NULL else answer[[field$id]], field)
    })
    return(list(
      correct = all(vapply(checked, `[[`, logical(1), "correct")),
      close = any(vapply(checked, `[[`, logical(1), "close")),
      user = paste(vapply(seq_along(q$fields), function(i) {
        paste0(q$fields[[i]]$label, ": ", checked[[i]]$value)
      }, character(1)), collapse = "; "),
      note = paste(vapply(seq_along(q$fields), function(i) {
        if (is.null(checked[[i]]$note)) return("")
        paste0(q$fields[[i]]$label, ": ", checked[[i]]$note)
      }, character(1)), collapse = " "),
      correct_answer = get_correct_display(q)
    ))
  }
  if (q$type == "single") {
    if (is.null(answer) || length(answer) != 1 || is.na(answer) || answer == "") {
      return(list(correct = FALSE, close = FALSE, user = "Not answered",
                  note = "No answer provided.", correct_answer = get_correct_display(q)))
    }
    correct <- identical(as.character(answer), q$correct)
    note <- NULL
    if (!correct && !is.null(q$explanations) && answer %in% names(q$explanations)) {
      note <- q$explanations[[answer]]
    }
    return(list(correct = correct, close = FALSE, user = answer, note = note,
                correct_answer = get_correct_display(q)))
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
    return(list(correct = correct, close = FALSE,
                user = if (length(answer)) paste(answer, collapse = "; ") else "Not answered",
                note = if (length(notes)) paste(notes, collapse = " ") else NULL,
                correct_answer = get_correct_display(q)))
  }
  stop("Unknown question type: ", q$type)
}

# ---------- Quiz content ----------
questions <- list(
  list(
    id = "q1", type = "numeric", correct = 2.6, tolerance = 0, sigfigs = 2,
    text = "What is the standard error of player score across all players? Report your answer to <strong>2 significant figures</strong>, and do not include units.",
    explanation = "To find the standard error, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Score' to the Variables box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Std error of Mean' is checked. The Descriptives table that appears to the right will include a row for the standard error. The value will be 2.59, which is 2.6 when rounded to 2 significant figures."
  ),
  list(
    id = "q2", type = "numeric", correct = 3.81, tolerance = 0, decimals = 2,
    text = "What is the standard error of player scores for players who choose a large dam? Report your answer to <strong>2 decimal places</strong>, and do not include units.",
    explanation = "To find the standard error, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Score' to the Variables box, then the variable 'Dam_size' to the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Std error of Mean' is checked. The Descriptives table that appears to the right will include a row for the standard error for each dam size. For players who chose a large dam, the value will be 3.808, which is 3.81 when rounded to 2 decimal places."
  ),
  list(
    id = "q3", type = "numeric_pair",
    text = "What are the 95% confidence intervals around mean player score? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 90.8, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 101.1, tolerance = 0, decimals = 1)
    ),
    explanation = "To find the 95% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Score' to the Variables box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked, with 95 in the confidence-level box. The Descriptives table that appears to the right will include rows for '95% CI mean lower bound' and '95% CI mean upper bound'. The values will be 90.76 for the lower CI and 101.1 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 95% CI = 90.8 and Upper 95% CI = 101.1."
  ),
  list(
    id = "q4", type = "single",
    text = "In Question 3, what distribution did jamovi use to calculate the 95% confidence intervals?",
    options = c("Poisson distribution", "t-distribution", "normal distribution", "binomial distribution", "uniform distribution", "None of the above"),
    correct = "t-distribution",
    explanation = "jamovi uses a t-distribution to calculate confidence intervals in the Descriptives menu. This is mentioned in <a href='https://bradduthie.github.io/stats/Chapter_18.html'>Chapter 18</a> of the stats book and in <a href='https://bradduthie.github.io/stats/Chapter_20.html#confidence-intervals-with-distraction'>Section 20.1, Confidence intervals with distrACTION</a>. Another sensible answer would be 'normal distribution', which could be used to calculate CIs (especially for large sample sizes), but statistical software such as jamovi and R will use the t-distribution here to correct for finite sample size."
  ),
  list(
    id = "q5", type = "numeric_pair",
    text = "What are the 95% confidence intervals around the proportion of players who choose a medium dam size? Report both answers to <strong>2 decimal places</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 0.09, tolerance = 0, decimals = 2),
      list(id = "upper", label = "Upper 95% CI", correct = 0.26, tolerance = 0, decimals = 2)
    ),
    explanation = paste0(
      "To do this, first navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Dam_size' to the Variables box, then check the 'Frequency tables' box below. A table of frequencies will appear on the panel to the right with counts for large (40), medium (13), and small (21) dam sizes. To get the proportion of people who chose a medium dam size, divide 13 by the total 40 + 13 + 21 dams: $13/74 = 0.1756757$. Next, use the formula introduced in <a href='https://bradduthie.github.io/stats/Chapter_18.html#binomial-distribution-cis'>Section 18.2</a> to find the standard error of the proportion ($p$):<br>",
      "$SE(p) = \\sqrt{\\frac{p(1-p)}{N}}$.<br><br>",
      "The calculation is therefore:<br>",
      "$SE(p) = \\sqrt{\\frac{0.1756757(1-0.1756757)}{74}} = 0.04423734$.<br><br>",
      "With this calculation made, we can use the general formulae for lower and upper confidence intervals:<br>",
      "$LCI = \\bar{x} - (z \\times SE)$,<br>",
      "$UCI = \\bar{x} + (z \\times SE)$.<br><br>",
      "The z-score associated with 95% confidence intervals is 1.96. This was also mentioned in <a href='https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis'>Section 18.1</a> of the stats book; you can use the <a href='https://bradduthie.github.io/stats/app/zandp/'>interactive application</a> to visualise it more clearly. If we put our values into the above equations, we get:<br>",
      "$LCI = 0.1756757 - (1.96 \\times 0.04423734) = 0.08897051$,<br>",
      "$UCI = 0.1756757 + (1.96 \\times 0.04423734) = 0.2623809$.<br><br>",
      "When rounding these results to 2 decimal places, we get the final answer of LCI = 0.09 and UCI = 0.26."
    )
  ),
  list(
    id = "q6", type = "numeric_pair",
    text = "What are the 99% confidence intervals around mean player score for players who use an iPhone? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 99% CI", correct = 67.3, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 99% CI", correct = 103.1, tolerance = 0, decimals = 1)
    ),
    explanation = "To find the 99% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Score' to the Variables box and put 'OS' in the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked and '99' is in the box next to it. The Descriptives table that appears to the right will include rows for '99% CI mean lower bound' and '99% CI mean upper bound', split by OS. For players who use an iPhone, the values will be 67.32 for the lower CI and 103.1 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 99% CI = 67.3 and Upper 99% CI = 103.1."
  ),
  list(
    id = "q7", type = "numeric_pair",
    text = "What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a <strong>normal distribution</strong>, rather than a t-distribution? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 73.1, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 97.3, tolerance = 0, decimals = 1)
    ),
    explanation = paste0(
      "To answer this question, you first needed to find the mean and standard error of scores for players who use an iPhone. You can do this in the Descriptives menu of jamovi by moving 'Score' to Variables, splitting scores by 'OS', and selecting 'Mean' and 'Std error of Mean' under 'Statistics'. For iPhone users, the output gives:<br><br>",
      "Mean = 85.23<br>",
      "Standard error = 6.179<br><br>",
      "Next, use the formula for calculating confidence intervals, first introduced in <a href='https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis'>Section 18.1</a>:<br>",
      "$LCI = \\bar{x} - (z \\times SE)$,<br>",
      "$UCI = \\bar{x} + (z \\times SE)$.<br><br>",
      "The z-scores associated with 95% of the probability density in a standard normal distribution (a distribution with mean 0 and standard deviation 1) are -1.96 and 1.96, so 1.96 is the value we need to use in the formulae above; that is, we multiply the SE by 1.96. Substituting the iPhone mean and standard error gives:<br>",
      "$LCI = 85.23 - (1.96 \\times 6.179) = 73.11916$,<br>",
      "$UCI = 85.23 + (1.96 \\times 6.179) = 97.34084$.<br><br>",
      "When rounded to 1 decimal place, the correct answer is therefore LCI = 73.1 and UCI = 97.3. To get the correct z-score, in addition to consulting <a href='https://bradduthie.github.io/stats/Chapter_18.html#normal-distribution-cis'>Section 18.1</a>, you could have used the distrACTION module or the <a href='https://bradduthie.github.io/stats/app/zandp/'>interactive application</a> from that chapter."
    )
  ),
  list(
    id = "q8", type = "numeric_pair",
    text = "What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a <strong>t-distribution</strong>, rather than a normal distribution? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 72.2, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 98.3, tolerance = 0, decimals = 1)
    ),
    explanation = "To find the 95% confidence intervals, navigate to 'Exploration', then 'Descriptives' in the jamovi toolbar. Next, move the variable 'Score' to the Variables box, and put 'OS' in the 'Split by' box. Scroll down to the 'Statistics' drop-down menu and make sure that 'Confidence interval for the Mean' is checked, with 95 in the confidence-level box. The Descriptives table that appears to the right will include rows for '95% CI mean lower bound' and '95% CI mean upper bound', split by OS. For players who use an iPhone, the values will be 72.19 for the lower CI and 98.27 for the upper CI. When rounded to 1 decimal place, the answer is therefore Lower 95% CI = 72.2 and Upper 95% CI = 98.3. These differ from the normal-distribution limits because jamovi uses a t multiplier, rather than z = 1.96, to account for finite sample size."
  ),
  list(
    id = "q9", type = "single",
    text = "Given the answers to Questions 7 and 8, which distribution produces the narrower nominal 95% confidence interval?",
    options = c(
      "normal distribution because the confidence intervals are narrower",
      "normal distribution because the confidence intervals are wider",
      "t distribution because the confidence intervals are narrower",
      "t distribution because the confidence intervals are wider",
      "It is impossible to determine this"
    ),
    correct = "normal distribution because the confidence intervals are narrower",
    explanation = "The normal distribution appears to express more confidence because its confidence interval (the difference between the LCI and UCI) is smaller when using z-scores rather than the t-scores calculated in jamovi. The normal 95% multiplier is 1.96, whereas the corresponding t multiplier is larger for a finite sample, so the normal calculation produces the narrower interval and appears more precise. The t interval nevertheless appropriately accounts for estimating the population standard deviation from a finite sample."
  ),
  list(
    id = "q10", type = "single",
    text = "Which of the following is the best explanation for why the confidence intervals from Questions 7 and 8 differ?",
    options = c(
      "Confidence intervals calculated from the t-distribution, but not the normal distribution, assume a very large sample size",
      "Confidence intervals calculated from the normal distribution, but not the t-distribution, assume a very large sample size",
      "Confidence intervals calculated from the t-distribution, but not the normal distribution, assume independence among player scores",
      "Confidence intervals calculated from the normal distribution, but not the t-distribution, assume independence among player scores",
      "Confidence intervals calculated from the t-distribution, but not the normal distribution, pool the standard error across the entire dataset",
      "Confidence intervals calculated from the normal distribution, but not the t-distribution, pool the standard error across the entire dataset"
    ),
    correct = "Confidence intervals calculated from the normal distribution, but not the t-distribution, assume a very large sample size",
    explanation = "The normal distribution assumes a very large (technically infinite) sample size, and this causes our confidence in the mean to be over-estimated for a finite sample. To correct for a small sample size, we need to use the t-distribution, which is what jamovi does automatically. Both approaches assume independent observations; the difference is not that either approach pools the standard error across the entire dataset. See <a href='https://bradduthie.github.io/stats/Chapter_19.html'>Chapter 19</a> of the stats book for more details."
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
    id = "quiz-container",
    titlePanel("Statistics Quiz 5"),
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers probability models and their interpretation, the ",
             stats_chapter(16, "Central Limit Theorem (Chapter 16)"), ", ",
             stats_chapter(18, "confidence intervals (Chapter 18)"), ", and ",
             stats_chapter(19, "t-intervals (Chapter 19)"), "."),
      tags$p("To answer the questions, download the ",
             tags$strong(tags$a(href = "https://bradduthie.github.io/stats/data/power_up.csv", "power_up.csv", download = "power_up.csv")),
             " dataset introduced in ", stats_chapter(17, "Chapter 17: Probability and simulation"),
             ". It contains observations from players of the video game Power Up!, which explores environmental justice and hydropower."),
      tags$p("Each player has an ID (Player_ID), operating system (OS), dam-size choice (Dam_size), biodiversity investment (Biodiversity), community investment (Community), energy investment (Energy), and final score (Score)."),
      tags$p("There is no time limit, and you can revise and resubmit your answers.")
    ),
    uiOutput("quiz_ui"),
    actionButton("submit", "Submit Answers", class = "btn-primary btn-lg"), br(), br()
  ),
  div(id = "results-container", uiOutput("results"))
)

question_ui <- function(q, number) {
  input <- switch(
    q$type,
    single = radioButtons(q$id, NULL, choices = setNames(q$options, q$options), selected = character(0)),
    multiple = checkboxGroupInput(q$id, NULL, choices = setNames(q$options, q$options), selected = NULL),
    numeric = textInput(q$id, NULL, value = "", placeholder = "Enter number"),
    numeric_pair = tagList(lapply(q$fields, function(field) {
      div(class = "numeric-field", textInput(paste(q$id, field$id, sep = "_"), field$label, value = "", placeholder = "Enter number"))
    })),
    stop("Unknown question type: ", q$type)
  )
  wellPanel(h4(paste0("Question ", number)), div(class = "question-text", HTML(q$text)), input)
}

server <- function(input, output, session) {
  output$quiz_ui <- renderUI({
    tagList(lapply(seq_along(questions), function(i) question_ui(questions[[i]], i)))
  })
  results <- reactiveVal(NULL)
  observeEvent(input$submit, {
    feedback <- lapply(questions, function(q) {
      answer <- if (q$type == "numeric_pair") {
        setNames(
          lapply(q$fields, function(field) input[[paste(q$id, field$id, sep = "_")]]),
          vapply(q$fields, `[[`, character(1), "id")
        )
      } else input[[q$id]]
      check_question(q, answer)
    })
    results(list(total = sum(vapply(feedback, `[[`, logical(1), "correct")),
                 out_of = length(questions), feedback = feedback))
  })
  output$results <- renderUI({
    req(results())
    res <- results()
    panels <- lapply(seq_along(questions), function(i) {
      q <- questions[[i]]
      fb <- res$feedback[[i]]
      status <- if (fb$correct) "Correct" else if (fb$close) "Close – check the requested format" else "Incorrect"
      colour <- if (fb$correct) "#8bc34a" else if (fb$close) "#ffb74d" else "#e57373"
      wellPanel(
        h4(paste("Question", i, "–", status), style = paste0("color:", colour)),
        div(class = "question-text", HTML(q$text)), p(strong("Your answer: "), fb$user),
        if (!is.null(fb$note) && nzchar(trimws(fb$note))) p(class = "feedback-note", fb$note),
        if (!fb$correct) p(strong("Correct answer: "), fb$correct_answer),
        p(strong("Explanation: "), HTML(q$explanation))
      )
    })
    tagList(h3(paste("Your score:", res$total, "out of", res$out_of)), panels)
  })
}

shinyApp(ui, server)
