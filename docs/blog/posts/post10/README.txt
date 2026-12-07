# Blog Post 10 · Predicting home prices in Ames

Read [the article](index.qmd) or inspect [test errors](results/metrics.csv).
All commands below start in blog/posts/post10 or the extracted replication folder.

## Reproduce

Tested with R 4.5.3, rpart 4.1.24 and ggplot2 4.0.3. Install packages once in R with
`install.packages(c("rpart","ggplot2","scales"))`. Use a system zip executable.
The included CSV allows offline analysis. From a terminal run

```sh
Rscript code/analyze.R
quarto render index.qmd
```

The first command refits everything, writes CSVs and plots, fills index.qmd from
code/article.txt, and rebuilds replication.zip. The second needs Quarto and renders
HTML. In the website, also run `quarto render blog/index.qmd` from the repository
root to refresh the listing. Edit the template before rerunning the analysis.

## Data and outputs

- data/ames.csv contains all 2,930 rows and 11 selected columns from modeldata
  1.6.0, ames. To rebuild the extract, install that version and run
  `Rscript code/analyze.R --refresh`. See the [variable dictionary](https://modeldata.tidymodels.org/reference/ames.html)
  and [De Cock (2011)](https://doi.org/10.1080/10691898.2011.11889627).
  Prices are nominal USD, areas are square feet. Year_Sold only assigns folds.
  No rows were trimmed. The packaged fields are complete.
- code/analyze.R fits OLS, CART and squared-error gradient boosting with rpart.
  Validation predicts 2008 and 2009 from strictly earlier sales. Each year gets
  equal weight. In results/validation.csv and selected.csv, setting means minimum
  leaf size for CART or rounds for boosting. Zero denotes an unused parameter.
  Boosting uses learning rate 0.05 and minimum leaf size 10. The winner is checked
  before the 2010 holdout. No test observation enters fitting or tuning.
- results/predictions.csv pairs each test sale with all three estimates.
  metrics.csv reports dollar MAE, dollar RMSE and the fraction within 10% of actual.
  importance.csv reports changes in dollar MAE over 30 shuffles (seed 1010).
  The SD measures shuffle variation only. The opening example uses the most
  frequent test floor area for illustration after scoring.
- code/figures.R writes three PNGs to results/figures. code/publish.R builds
  the post and archive. results/session.txt records package versions.

The estimates describe recorded transactions. Unsold listings are absent.
The sample ends during 2010. Performance can change with season or market.
