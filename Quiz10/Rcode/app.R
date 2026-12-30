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

# ---------- Quiz content ----------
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
    explanation = paste0(
      "Randomisation approaches can make <strong>fewer assumptions about the underlying data</strong> than traditional parametric approaches. For a two-species comparison, the observed species labels can be permuted under the null hypothesis to build a reference distribution without requiring the same distributional assumptions as a standard parametric t-test. This is the potential advantage identified in <a href=\"https://bradduthie.github.io/stats/Chapter_35.html#randomisation-assumptions\" target=\"_blank\" rel=\"noopener noreferrer\">Section 35.4 of the stats book</a>.",
      "<br><br>Randomisation does not eliminate every assumption: the validity of permuting labels still depends on the study design and exchangeability under the null hypothesis. It is also not inherently faster than a t-test; repeatedly recalculating a test statistic can be computationally more expensive. Randomisation by itself does not make a sample more representative or make generalisation to the whole population easier, because population generalisation depends primarily on how observations were sampled. Finally, randomisation is not the only approach that can produce confidence intervals; parametric methods and bootstrapping can also be used."
    )
  ),
  list(
    id = "q2", type = "numeric", correct = 0.058, tolerance = 0, min_decimals = 3,
    text = "Assume that you want to use a randomisation approach to test the null hypothesis that a fig wasp's ovipositor length does not differ between two species. You calculate the difference between mean species ovipositor length, then randomise group identity 999 times and recalculate the difference each time. The magnitude of the randomised difference exceeds that of the actual difference 57 times. What is the best unbiased estimate of your p-value? Report your answer to <strong>3 or more decimal places</strong>.",
    explanation = paste0(
      "The randomisation p-value is based on how many results are at least as extreme as the observed result. Here, the relevant statistic is the magnitude of the difference between the two species' mean ovipositor lengths. There are <strong>57</strong> randomised mean differences whose magnitudes exceed the magnitude of the actual difference. To obtain the recommended unbiased estimate, include the observed result by adding 1 to both the number of extreme results and the total number of results:",
      "<br><br>$p = \\frac{57 + 1}{999 + 1} = \\frac{58}{1000} = 0.058$.",
      "<br><br>The numerator is 57 randomised exceedances plus the one observed dataset, and the denominator is 999 randomisations plus that same observation. Adding the observation prevents an estimated p-value of zero and gives the standard unbiased randomisation-test estimate. The answer to three decimal places is therefore <strong>0.058</strong>, indicating that approximately 5.8% of the reference results are this extreme or more extreme under the randomisation null distribution. For further explanation, see <a href=\"https://bradduthie.github.io/stats/Chapter_35.html#randomisation-for-hypothesis-testing\" target=\"_blank\" rel=\"noopener noreferrer\">Section 35.3 of the stats book</a>."
    )
  ),
  list(
    id = "q3", type = "multiple",
    text = "What kinds of statistical test could you use to determine whether two groups have the same mean? <strong>Check all that apply.</strong>",
    options = c(
      "Linear regression", "Spearman rank correlation", "Independent samples t-test",
      "Randomisation test", "ANOVA", "Chi-square test"
    ),
    correct = c("Linear regression", "Independent samples t-test", "Randomisation test", "ANOVA"),
    explanation = paste0(
      "Four of the listed approaches can test whether two groups have the same mean:",
      "<br><br><strong>Linear regression</strong> is valid when the grouping variable is represented by a binary indicator (dummy variable). With one group coded 0 and the other coded 1, the intercept represents the reference group's mean and the slope represents the difference between the two group means. Testing whether that slope equals zero therefore tests the null hypothesis of equal group means. Regression is discussed in <a href=\"https://bradduthie.github.io/stats/Chapter_32.html\" target=\"_blank\" rel=\"noopener noreferrer\">Chapter 32 of the stats book</a>.",
      "<br><br>An <strong>independent samples t-test</strong> directly tests the null hypothesis that two independent population means are equal, subject to its assumptions. See <a href=\"https://bradduthie.github.io/stats/Chapter_22.html#independent-samples-t-test\" target=\"_blank\" rel=\"noopener noreferrer\">Section 22.2</a>.",
      "<br><br>A <strong>randomisation test</strong> can repeatedly reassign the two group labels under the null hypothesis, recalculate the difference in group means each time, and compare the observed difference with this randomisation distribution. See <a href=\"https://bradduthie.github.io/stats/Chapter_35.html#randomisation-for-hypothesis-testing\" target=\"_blank\" rel=\"noopener noreferrer\">Section 35.3</a>.",
      "<br><br>A <strong>one-way ANOVA</strong> with a single categorical predictor containing two groups also tests equality of the group means. With exactly two groups, its F statistic is the square of the corresponding independent-samples t statistic and gives the same two-sided p-value under the usual model. See <a href=\"https://bradduthie.github.io/stats/Chapter_24.html\" target=\"_blank\" rel=\"noopener noreferrer\">Chapter 24</a>.",
      "<br><br><strong>Spearman rank correlation</strong> assesses monotonic association between two variables using ranks; it is not, as listed, a direct test that two group means are equal. A <strong>Chi-square test</strong> is used for frequencies or associations between categorical variables, not for comparing numerical group means in this setting. Therefore, select Linear regression, Independent samples t-test, Randomisation test, and ANOVA."
    )
  ),
  list(
    id = "q4", type = "numeric", correct = 9.4, tolerance = 0,
    text = "Suppose that you bootstrapped means 999 times for the following values: 10.3, 11.4, 9.4, 13.5, 16.4, 11.0, 10.2, 12.3, 14.5, 13.4, 11.9, and 12.6. What is the lowest possible mean value that you could get for any single bootstrap?",
    explanation = paste0(
      "A bootstrap resample draws a new sample of the same size from the observed values <strong>with replacement</strong>. There are 12 observed values, so each bootstrap mean is calculated from 12 new draws, and any observed value can be selected once, more than once, or not at all.",
      "<br><br>The smallest observed value is <strong>9.4</strong>. No bootstrap mean can be below 9.4 because every value entering the calculation is at least 9.4. The minimum is theoretically attainable only in the unusual resample for which all 12 draws are 9.4. In that case, the bootstrap mean is $(12 \\times 9.4)/12 = 9.4$.",
      "<br><br>On each independent draw, the probability of selecting 9.4 is $1/12$, so the probability that all 12 draws equal 9.4 is $P = (1/12)^{12} \\approx 0.0000000000001122$. This is extremely unlikely, but it is possible. Repeating the bootstrap procedure 999 times does not change this theoretical minimum and does not guarantee that such an extreme resample will actually occur."
    )
  ),
  list(
    id = "q5", type = "single",
    text = "Which of the following randomisation approaches does <strong>not</strong> derive the null distribution from existing data?",
    options = c("Resampling", "Bootstrapping", "Monte Carlo", "None of the above"),
    correct = "Monte Carlo",
    explanation = paste0(
      "<strong>Monte Carlo</strong> is the approach that does not need to derive its null distribution by resampling the existing observations. Instead, it generates new synthetic datasets from a fully specified model or distribution under the null hypothesis, then calculates the test statistic for each generated dataset to approximate the null distribution. See <a href=\"https://bradduthie.github.io/stats/Chapter_35.html\" target=\"_blank\" rel=\"noopener noreferrer\">Chapter 35 of the stats book</a> for broader background on randomisation and bootstrapping. The distinction here is that the Monte Carlo procedure generates a null distribution without resampling existing data.",
      "<br><br>By contrast, resampling and bootstrapping construct samples from the observed data itself; bootstrapping specifically samples observations with replacement. Therefore, Resampling and Bootstrapping do derive their reference distributions from existing data, and 'None of the above' is not correct."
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
    wellPanel(
      id = "quiz-intro",
      tags$h4("Before you start"),
      tags$p("This practice quiz covers randomisation, bootstrapping, and Monte Carlo methods. See ",
             stats_chapter(35, "Chapter 35: Randomisation"), " in the stats book, including the sections on randomisation approaches, hypothesis testing, assumptions, and bootstrapping."),
      tags$p("No datasets are needed to answer these questions. There is no time limit, and you can revise and resubmit your answers.")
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
