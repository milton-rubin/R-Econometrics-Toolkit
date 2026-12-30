# Export one or more fitted models from estimators.R to a LaTeX table.

latex_table <- function(models, caption = "Regression results", label = "tab:results") {
  if (is.null(names(models)) || any(names(models) == "")) stop("models must be a named list")
  escape <- function(x) gsub("([_%&#])", "\\\\\\1", x)
  terms <- unique(unlist(lapply(models, function(m) m$table$term)))
  stars <- function(p) if (p < 0.01) "***" else if (p < 0.05) "**" else if (p < 0.1) "*" else ""
  cell <- function(m, term, what) {
    row <- m$table[m$table$term == term, ]
    if (!nrow(row)) return("")
    if (what == "estimate") sprintf("%.3f%s", row$estimate, stars(row$p_value))
    else sprintf("(%.3f)", row$std_error)
  }
  body <- unlist(lapply(terms, function(term) {
    c(paste(c(escape(term), sapply(models, cell, term, "estimate")), collapse = " & "),
      paste(c("", sapply(models, cell, term, "se")), collapse = " & "))
  }))
  c("\\begin{table}[ht]", "\\centering",
    sprintf("\\caption{%s}\\label{%s}", escape(caption), label),
    sprintf("\\begin{tabular}{l%s}", strrep("c", length(models))), "\\hline",
    paste0(paste(c("", escape(names(models))), collapse = " & "), " \\\\"), "\\hline",
    paste0(body, " \\\\"), "\\hline",
    paste0(paste(c("Observations", sapply(models, function(m) m$n)), collapse = " & "), " \\\\"),
    "\\hline",
    sprintf("\\multicolumn{%d}{l}{\\footnotesize Standard errors in parentheses. *** $p<0.01$, ** $p<0.05$, * $p<0.1$.}",
            length(models) + 1),
    "\\end{tabular}", "\\end{table}")
}
