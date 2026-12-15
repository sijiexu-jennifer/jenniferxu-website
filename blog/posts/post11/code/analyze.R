# Run from post11 with Rscript code/analyze.R
dir.create("results/figures", recursive = TRUE, showWarnings = FALSE)
d <- read.csv("data/macro.csv")
stopifnot(nrow(d) == 196, all(diff(4*d$year + d$quarter) == 1), !anyNA(d))
raw <- cbind(growth = 400 * diff(log(d$realgdp)),
             inflation = 400 * diff(log(d$cpi)), rate = d$tbilrate[-1])
z <- scale(raw)
units <- attr(z, "scaled:scale")
p <- 4
k <- ncol(z)
rows <- (p+1):nrow(z)
Y <- z[rows, ]
X <- cbind(1, do.call(cbind, lapply(1:p, function(j) z[rows-j, ])))
m <- ncol(X)
n <- nrow(Y)
stopifnot(n == 191)
# vec(B) stacks equations by column. Independent normal and IW priors.
center <- matrix(0, m, k)
center[4, 3] <- 0.8
prior_sd <- c(1, rep(0.35 / (1:p), each = k))
precision <- diag(rep(prior_sd^-2, k))
prior_rhs <- precision %*% as.vector(center)
df <- 6
S <- diag(k)
xx <- crossprod(X)
xy <- crossprod(X, Y)
H <- 12
warm <- 500
keep <- 2000
chains <- 4
# Recursively propagate a one percentage point rate innovation in original units.
response <- function(B, Sigma, ordering) {
  L <- t(chol(Sigma[ordering, ordering]))
  impact <- L[order(ordering), match(3, ordering)]
  path <- matrix(0, H + p + 1, k)
  path[p+1, ] <- impact / (impact[3] * units[3])
  slopes <- B[-1, ]
  for (h in 1:H) {
    lag_block <- path[p+1+h-(1:p), ]
    path[p+1+h, ] <- as.vector(t(lag_block)) %*% slopes
  }
  sweep(path[(p+1):nrow(path), ], 2, units, "*")
}
run_chain <- function(id) {
  set.seed(1100 + id)
  Sigma <- diag(k) * c(.1, .4, 1.5, 4)[id]
  params <- matrix(NA_real_, keep, m*k + 6)
  ir <- array(NA_real_, c(keep, H+1, 3, 2))
  for (i in seq_len(warm + keep)) {
    Q <- solve(Sigma)
    R <- chol(precision + kronecker(Q, xx))
    rhs <- prior_rhs + as.vector(xy %*% Q)
    mu <- backsolve(R, forwardsolve(t(R), rhs))
    B <- matrix(mu + backsolve(R, rnorm(m*k)), m, k)
    e <- Y - X %*% B
    Sigma <- solve(rWishart(1, n+df, solve(S+crossprod(e)))[,,1])
    if (i <= warm) next
    j <- i - warm
    params[j, ] <- c(B, Sigma[lower.tri(Sigma, diag=TRUE)])
    ir[j,,,1] <- response(B, Sigma, 1:3)
    ir[j,,,2] <- response(B, Sigma, c(3,1,2))
  }
  list(params=params, ir=ir)
}
fits <- lapply(1:chains, run_chain)
# Classical split R-hat for each sampled parameter and the four-quarter GDP gap.
split_rhat <- function(x) {
  half <- nrow(x) / 2
  split <- cbind(x[1:half, ], x[half + 1:half, ])
  W <- mean(apply(split, 2, var))
  sqrt((half-1)/half + var(colMeans(split))/W)
}
reg <- c("constant", unlist(lapply(1:p, function(j) paste0(colnames(z), "_L", j))))
labels <- c(unlist(lapply(colnames(z), function(v) paste(v, reg, sep="."))),
            "S11", "S21", "S31", "S22", "S32", "S33")
parameters <- simplify2array(lapply(fits, function(f) f$params))
rhat <- apply(parameters, 2, split_rhat)
paths <- do.call(rbind, lapply(fits, function(f) matrix(f$ir, nrow=keep)))
paths <- array(paths, c(keep*chains, H+1, k, 2))
# Annualized log growth divided by four, then cumulated draw by draw.
gap <- function(growth) t(apply(growth / 4, 1, cumsum))
gdp4 <- matrix(gap(paths[,,1,1])[,5], keep, chains)
diagnostics <- data.frame(parameter=c(labels, "GDP_gap_h4"),
                          split_rhat=c(rhat, split_rhat(gdp4)))
write.csv(diagnostics, "results/diagnostics.csv", row.names=FALSE)
trace <- data.frame(chain=rep(1:chains, each=keep), draw=rep(1:keep, chains),
                    GDP_gap=as.vector(gdp4))
write.csv(trace, "results/trace.csv", row.names=FALSE)
summarize_path <- function(mat, variable, timing) {
  q <- apply(mat, 2, quantile, probs=c(.05, .5, .95))
  data.frame(timing, variable, horizon=0:H, lower=q[1,], median=q[2,],
             upper=q[3,], prob_negative=colMeans(mat < 0))
}
irf <- do.call(rbind, lapply(1:2, function(o) {
  timing <- c("rate_last", "rate_first")[o]
  rbind(summarize_path(paths[,,3,o], "rate", timing),
        summarize_path(paths[,,2,o], "inflation", timing),
        summarize_path(paths[,,1,o], "growth", timing),
        summarize_path(gap(paths[,,1,o]), "GDP", timing))
}))
stopifnot(all(is.finite(paths)), max(abs(paths[,1,3,]-1)) < 1e-10,
          max(abs(paths[,1,1:2,1])) < 1e-10)
write.csv(irf, "results/irf.csv", row.names=FALSE)
print(max(diagnostics$split_rhat))
print(subset(irf, horizon %in% c(0, 4, 8, 12) & variable != "growth"), digits=3)
source("code/figures.R")
source("code/publish.R")
