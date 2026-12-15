# Blog Post 11 · What Counts as an Interest Rate Surprise?

Jennifer Xu | Computational Methods for Economists

## Reproduce

Start in the extracted post11 folder. R 4.5.3, ggplot2, ragg and a system zip
executable are used. Install any missing packages in R with
`install.packages(c("ggplot2", "ragg"))`. Run these commands from post11:

    Rscript code/analyze.R
    quarto render index.qmd

The first command fits the model, writes all output tables and plots, populates
index.qmd from code/article.txt and creates replication.zip. Edit the template
to keep changes through future runs. Quarto 1.10.18 renders the web page.
For the website, place this folder under blog/posts/post11. From the website
root, render both blog/posts/post11/index.qmd and blog/index.qmd with Quarto.
The listing automatically discovers the new page. The GitHub link targets the
main branch after publication.

## Sample

data/macro.csv contains 196 quarterly observations, 1959 Q1 to 2007 Q4,
from the statsmodels 0.14.4 macrodata archive, compiled by Skipper Seabold
using Federal Reserve Bank of St. Louis FRED data for these three series.
https://www.statsmodels.org/stable/datasets/generated/macrodata.html

realgdp is real GDP in billions of chained 2005 dollars at a seasonally
adjusted annual rate. cpi is the quarter-end urban consumer price index
(1982–84 = 100, seasonally adjusted). tbilrate is the three-month Treasury
bill secondary market rate in percent. The historical vintage is fixed.
Optional rebuild: install statsmodels==0.14.4 and run python3 code/extract.py.
The supplied CSV makes the R analysis independent of Python or data downloads.

## Specification

Growth and inflation are 400 times quarterly log differences. Standardize
the three series and fit a Gaussian VAR(4) with intercept. Prior coefficients
are independent normal, with intercept SD 1 and lag j SD 0.35/j. All means
are zero except the first own lag of the bill rate (0.8). The independent
covariance prior is inverse Wishart with 6 degrees of freedom and scale I.
The Gibbs updates use the normal coefficient conditional and the inverse
Wishart covariance conditional with scale I + E'E and 6 + 191 degrees of
freedom. Seeds 1101–1104 initialize independent runs, with starting covariance
scales 0.1, 0.4, 1.5 and 4. No stability filtering. Responses cover 12 quarters.

The recursive orders are growth/inflation/rate and rate/growth/inflation.
Both use the same reduced-form draws. Rescale each impact vector so the rate
rises one percentage point. Sum annualized growth deviations divided by four
within each draw to get cumulative log percent GDP deviations. This is an
approximate percent gap. The rate-first shock can include contemporaneous
news that the main ordering removes. The two orders identify different shocks.

## Results

- results/irf.csv contains medians, pointwise 5th and 95th percentiles and
  posterior fractions below zero. Rate, growth and inflation are percentage
  points. GDP is in log percent. Horizon 0 is the impact quarter.
- results/diagnostics.csv reports classical split R-hat over 39 regression
  coefficients, six unique covariance entries and the four-quarter GDP gap.
- results/trace.csv holds all retained one-year GDP responses by chain.
- code/figures.R draws the three PNG files from the simulations.
- code/publish.R inserts estimates and rebuilds the downloads.
