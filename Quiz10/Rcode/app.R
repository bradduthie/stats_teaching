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
  empty <- list(
    correct = FALSE, close = FALSE, value = "Not answered",
    note = "No answer provided."
  )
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

  if (!is.null(q$lower) && !is.null(q$upper)) {
    tolerance <- if (is.null(q$tolerance)) 0 else q$tolerance
    within <- number >= q$lower - tolerance - 1e-12 &&
      number <= q$upper + tolerance + 1e-12
  } else {
    tolerance <- if (is.null(q$tolerance)) 0 else q$tolerance
    epsilon <- 1e-12 * max(1, abs(q$correct))
    within <- abs(number - q$correct) <= tolerance + epsilon
  }

  if (within && precision_ok) {
    return(list(correct = TRUE, close = FALSE, value = display_value, note = NULL))
  }
  if (within && !precision_ok) {
    return(list(correct = FALSE, close = TRUE, value = display_value,
                note = precision_note))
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

# Pure grading function, shared by the server and tests.
check_question <- function(q, answer) {
  if (q$type == "numeric") {
    checked <- check_numeric(answer, q)
    return(list(correct = checked$correct, close = checked$close,
                user = checked$value, note = checked$note,
                correct_answer = get_correct_display(q)))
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
    return(list(
      correct = correct, close = FALSE,
      user = if (length(answer)) paste(answer, collapse = "; ") else "Not answered",
      note = if (length(notes)) paste(notes, collapse = " ") else NULL,
      correct_answer = get_correct_display(q)
    ))
  }

  stop("Unknown question type: ", q$type)
}

# ---------- Quiz content: Week 11 (Canvas) ----------
questions <- list(
  list(
    id = "q1", type = "single",
    text = "Suppose that you wanted to use a randomisation approach to test whether fig wasp body volume differs between two species. What would be one potential advantage of this approach?",
    options = c(
      "Randomisation would be faster than a t-test",
      "The assumptions of randomisation can be more easily generalised to the whole population",
      "Only the randomisation approach can be used to calculate confidence intervals",
      "The randomisation approach makes fewer assumptions about the data"
    ),
    correct = "The randomisation approach makes fewer assumptions about the data",
    explanation = "Randomisation approaches make fewer assumptions about the underlying data than traditional parametric approaches. They are not inherently faster, and they are not the only way to calculate confidence intervals. See Section 34.4 of the workbook."
  ),
  list(
    id = "q2", type = "numeric", correct = 0.058, tolerance = 0, min_decimals = 3,
    text = "Assume that you want to use a randomisation approach to test the null hypothesis that a fig wasp's ovipositor length does not differ between two species. You calculate the difference between mean species ovipositor length, then randomise group identity 999 times and recalculate the difference each time. The magnitude of the randomised difference exceeds that of the actual difference 57 times. What is the best unbiased estimate of your p-value? Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = "Add one for the observed result to both the numerator and denominator: $p = (57 + 1)/(999 + 1) = 58/1000 = 0.058$. The added observation prevents an estimated p-value of zero and gives the unbiased randomisation-test estimate. See Section 34.3 of the workbook."
  ),
  list(
    id = "q3", type = "multiple",
    text = "What kinds of statistical test could you use to determine whether two groups have the same mean? <strong>Check all that apply.</strong>",
    options = c(
      "Linear regression", "Spearman rank correlation", "Independent samples t-test",
      "Randomisation test", "ANOVA", "Chi-square test"
    ),
    correct = c("Linear regression", "Independent samples t-test", "Randomisation test", "ANOVA"),
    explanation = "A linear regression with a binary group indicator, an independent samples t-test, a randomisation test, and a one-way ANOVA can all compare two group means. The Canvas comments list the latter three; linear regression is also valid for the question as worded. A Spearman correlation assesses monotonic association, while a Chi-square test is used here for counts rather than group means. See Chapters 21.2, 27.1, 31, and 34.2 of the workbook."
  ),
  list(
    id = "q4", type = "numeric", correct = 9.4, tolerance = 0,
    text = "Suppose that you bootstrapped means 999 times for the following values: 10.3, 11.4, 9.4, 13.5, 16.4, 11.0, 10.2, 12.3, 14.5, 13.4, 11.9, and 12.6. What is the lowest possible mean value that you could get for any single bootstrap?",
    explanation = "Bootstrap sampling is sampling with replacement. The lowest possible mean is therefore the smallest observed value, 9.4, obtained only if every resampled observation is 9.4. This is extremely unlikely, but it is possible."
  ),
  list(
    id = "q5", type = "single",
    text = "Which of the following randomisation approaches does <strong>not</strong> derive the null distribution from existing data?",
    options = c("Resampling", "Bootstrapping", "Monte Carlo", "None of the above"),
    correct = "Monte Carlo",
    explanation = "A Monte Carlo procedure generates data from a specified model rather than resampling the existing observations. Resampling and bootstrapping derive their distributions from the observed data. See Section 34.6 of the workbook."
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
      h1, h2, h3, h4, h5, h6 { color: #fff; }
      h1 { font-size: 30pt; } h3, h4 { font-size: 24pt; }
      a { color: #8aa5ff; }
      .well { background: #3c3c3c; border: 1px solid #555; border-radius: 8px; padding: 24px; }
      .question-text { margin-bottom: 30px; line-height: 1.45; }
      .radio, .checkbox { margin: 12px 0; line-height: 1.4; }
      .radio label, .checkbox label { color: #d3d3d3; font-weight: normal; }
      .btn-primary { background: #6488ea; border-color: #4a6cb3; color: #fff; }
      .btn-primary:hover, .btn-primary:focus { background: #4a6cb3; border-color: #35508a; }
      .form-control { background: #555; color: #fff; border-color: #777; font-size: 20pt; height: 60px; padding: 10px 15px; max-width: 420px; }
      .form-control:focus { background: #666; color: #fff; border-color: #8aa5ff; }
      .numeric-field { margin: 15px 0; }
      .data-table { border-collapse: collapse; margin: 15px 0 25px; width: 100%; }
      .data-table th, .data-table td { border: 1px solid #777; padding: 8px 12px; text-align: left; }
      .data-table th { background: #4a4a4a; color: #fff; }
      .feedback-note { font-weight: bold; }
      @media (max-width: 700px) { body { font-size: 15pt; } .well { padding: 16px; } }
    ")),
    tags$script(HTML("
      function typesetQuizMath() {
        if (window.MathJax && window.MathJax.typesetPromise) {
          window.MathJax.typesetPromise().catch(function(err) { console.error(err.message); });
        }
      }
      $(document).on('shiny:value', function() { setTimeout(typesetQuizMath, 100); });
      $(document).ready(function() { setTimeout(typesetQuizMath, 500); });
    "))
  ),
  div(
    id = "quiz-container",
    titlePanel("Statistics Quiz 10"),
    div(
      style = "margin-bottom: 25px; line-height: 1.45;",
      tags$p("This quiz focuses on the material from Week 11 in the lab workbook: randomisation, bootstrapping, and Monte Carlo methods. No data are needed to answer these questions. There is no time limit, and you can revise and resubmit your answers.")
    ),
    uiOutput("quiz_ui"),
    actionButton("submit", "Submit Answers", class = "btn-primary btn-lg"),
    br(), br()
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
      div(class = "numeric-field",
          textInput(paste(q$id, field$id, sep = "_"), field$label,
                    value = "", placeholder = "Enter number"))
    })),
    stop("Unknown question type: ", q$type)
  )
  wellPanel(
    h4(paste0("Question ", number)),
    div(class = "question-text", HTML(q$text)),
    input
  )
}

# ---------- Server ----------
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
      } else {
        input[[q$id]]
      }
      check_question(q, answer)
    })
    results(list(
      total = sum(vapply(feedback, `[[`, logical(1), "correct")),
      out_of = length(questions),
      feedback = feedback
    ))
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
        div(class = "question-text", HTML(q$text)),
        p(strong("Your answer: "), fb$user),
        if (!is.null(fb$note) && nzchar(trimws(fb$note))) p(class = "feedback-note", fb$note),
        if (!fb$correct) p(strong("Correct answer: "), fb$correct_answer),
        p(strong("Explanation: "), HTML(q$explanation))
      )
    })
    tagList(h3(paste("Your score:", res$total, "out of", res$out_of)), panels)
  })
}

shinyApp(ui, server)
