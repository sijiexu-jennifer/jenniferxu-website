# Insert posterior summaries into the article and package the reproducible inputs.
one <- subset(irf, horizon == 4 & timing == "rate_last")
g <- subset(one, variable == "GDP")
alt <- subset(irf, horizon == 4 & timing == "rate_first" & variable == "GDP")
stopifnot(g$median < 0, alt$median > 0, g$lower < 0, g$upper > 0,
          alt$lower < 0, alt$upper > 0)
fmt <- function(x) sprintf("%.2f", x)
values <- c(RHAT=sprintf("%.4f", max(diagnostics$split_rhat)),
            RATE=fmt(one$median[one$variable=="rate"]), DROP=fmt(-g$median),
            LOW=fmt(g$lower), HIGH=fmt(g$upper), PROB=round(100*g$prob_negative),
            INFL=fmt(one$median[one$variable=="inflation"]), ALT=fmt(alt$median),
            ALO=fmt(alt$lower), AHI=fmt(alt$upper))
article <- readLines("code/article.txt", encoding="UTF-8")
for (key in names(values)) {
  article <- gsub(paste0("@", key, "@"), values[[key]], article, fixed=TRUE)
}
stopifnot(!any(grepl("@[A-Z]+@", article)))
writeLines(article, "index.qmd")
file.copy("README.md", "README.txt", overwrite=TRUE)
inputs <- c("index.qmd","styles.css","README.md","README.txt",
            list.files(c("code","data","results"), recursive=TRUE, full.names=TRUE))
stopifnot(zip("replication.zip", inputs, flags="-q") == 0)
