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

# ---------- Quiz content: Week 5 (Canvas; lower and upper CI answer files combined) ----------
questions <- list(
  list(
    id = "q1", type = "numeric", correct = 2.6, tolerance = 0, sigfigs = 2,
    text = "What is the standard error of player score across all players? Report your answer to <strong>2 significant figures</strong>, and do not include units.",
    explanation = "In Jamovi, go to Exploration → Descriptives, put Score in Variables, and select 'Std error of Mean'. The standard error is 2.59, which is 2.6 to two significant figures."
  ),
  list(
    id = "q2", type = "numeric", correct = 3.81, tolerance = 0, decimals = 2,
    text = "What is the standard error of player scores for players who choose a large dam? Report your answer to <strong>2 decimal places</strong>, and do not include units.",
    explanation = "In Exploration → Descriptives, put Score in Variables and Dam_size in 'Split by', then select 'Std error of Mean'. For the large-dam group, the standard error is 3.808, which rounds to 3.81."
  ),
  list(
    id = "q3", type = "numeric_pair",
    text = "What are the 95% confidence intervals around mean player score? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 90.8, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 101.1, tolerance = 0, decimals = 1)
    ),
    explanation = "In Exploration → Descriptives, put Score in Variables and select 'Confidence interval for the Mean'. Jamovi gives a lower bound of 90.76 and an upper bound of 101.1. To one decimal place, these are 90.8 and 101.1."
  ),
  list(
    id = "q4", type = "single",
    text = "In Question 3, what distribution did Jamovi use to calculate the 95% confidence intervals?",
    options = c("Poisson distribution", "t-distribution", "normal distribution", "binomial distribution", "uniform distribution", "None of the above"),
    correct = "t-distribution",
    explanation = "Jamovi uses a t-distribution for confidence intervals in the Descriptives menu. A normal distribution can approximate such intervals for large samples, but statistical software such as Jamovi and R uses the t-distribution to correct for finite sample size. See Chapter 18 and the Week 5 practical."
  ),
  list(
    id = "q5", type = "numeric_pair",
    text = "What are the 95% confidence intervals around the proportion of players who choose a medium dam size? Report both answers to <strong>2 decimal places</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 0.09, tolerance = 0, decimals = 2),
      list(id = "upper", label = "Upper 95% CI", correct = 0.26, tolerance = 0, decimals = 2)
    ),
    explanation = "The frequency table gives 40 large, 13 medium, and 21 small dams, so $\\hat{p} = 13/74 = 0.1756757$. For a proportion, $SE = \\sqrt{\\hat{p}(1-\\hat{p})/n}$. Using $\\hat{p} \\pm 1.96SE$ gives lower and upper limits of approximately 0.09 and 0.26 after rounding to two decimal places."
  ),
  list(
    id = "q6", type = "numeric_pair",
    text = "What are the 99% confidence intervals around mean player score for players who use an iPhone? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 99% CI", correct = 67.3, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 99% CI", correct = 103.1, tolerance = 0, decimals = 1)
    ),
    explanation = "In Exploration → Descriptives, put Score in Variables and OS in 'Split by'. Select 'Confidence interval for the Mean' and set the confidence level to 99%. For iPhone users, the limits are 67.32 and 103.1, which become 67.3 and 103.1 to one decimal place."
  ),
  list(
    id = "q7", type = "numeric_pair",
    text = "What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a <strong>normal distribution</strong>, rather than a t-distribution? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 73.1, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 97.3, tolerance = 0, decimals = 1)
    ),
    explanation = "For iPhone users, the mean is 85.23 and the standard error is 6.179. Using the normal 95% multiplier, $85.23 \\pm 1.96(6.179)$, gives approximately 73.1 and 97.3 to one decimal place."
  ),
  list(
    id = "q8", type = "numeric_pair",
    text = "What would the 95% confidence intervals around mean player score for players who use an iPhone be if they were calculated with a <strong>t-distribution</strong>, rather than a normal distribution? Report both answers to <strong>1 decimal place</strong>.",
    fields = list(
      list(id = "lower", label = "Lower 95% CI", correct = 72.2, tolerance = 0, decimals = 1),
      list(id = "upper", label = "Upper 95% CI", correct = 98.3, tolerance = 0, decimals = 1)
    ),
    explanation = "Using Exploration → Descriptives with Score split by OS and a 95% confidence interval gives limits of 72.19 and 98.27 for iPhone users. These round to 72.2 and 98.3. The t multiplier is slightly larger than 1.96 because it accounts for finite sample size."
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
    explanation = "The normal-distribution interval is narrower: its z multiplier is 1.96, whereas the corresponding t multiplier is larger for a finite sample. Thus the normal calculation appears to express greater precision, although the t interval appropriately accounts for estimating the population standard deviation from a finite sample."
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
    explanation = "The normal calculation effectively relies on a very large (technically infinite) sample size and therefore gives an over-precise interval for a finite sample. The t-distribution corrects for finite sample size, which is why Jamovi uses it automatically. Both approaches assume independent observations; neither explanation concerns pooling standard error across the whole dataset. See Chapter 18."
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
    id = "quiz-container",
    titlePanel("Statistics Quiz 5"),
    div(
      style = "margin-bottom: 25px; line-height: 1.45;",
      tags$p("This practice quiz covers probability models, their interpretation, and the central limit theorem. There is no time limit, and you can revise and resubmit your answers."),
      tags$p("Use the ", tags$a(href = "https://bradduthie.github.io/stats_teaching/Quiz5/power_up.csv", "power_up.csv", download = "power_up.csv"),
             " dataset from the Week 4 lab (download it before starting). The data are described in ", tags$a(href = "https://bradduthie.github.io/SCIU4T4/Chapter_16.html", "Chapter 16", target = "_blank", rel = "noopener noreferrer"),
             " of the lab workbook. Each row is one player, with player ID, operating system, dam-size choice, biodiversity, community and energy investments, and final score.")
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
