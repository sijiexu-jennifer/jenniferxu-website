# Run from post10. Only the optional data refresh needs modeldata.
library(rpart)
library(ggplot2)
dir.create("results/figures", recursive=TRUE, showWarnings=FALSE)
features <- c("Gr_Liv_Area","Year_Built","Total_Bsmt_SF","Garage_Cars",
              "Lot_Area","Year_Remod_Add","Full_Bath","Fireplaces","Neighborhood")
fields <- c("Year_Sold","Sale_Price",features)
if (!file.exists("data/ames.csv") || "--refresh" %in% commandArgs(TRUE)) {
  dir.create("data",showWarnings=FALSE)
  write.csv(modeldata::ames[,fields],"data/ames.csv",row.names=FALSE)
}
d <- read.csv("data/ames.csv")
stopifnot(nrow(d)==2930,!anyNA(d),all(d$Sale_Price>0))
d$Neighborhood <- factor(d$Neighborhood)
save_csv <- function(x,name) write.csv(x,paste0("results/",name,".csv"),row.names=FALSE)
mae <- function(y,p) mean(abs(y-p))
# A single least-squares tree, or a sequence of small residual corrections.
tree <- function(x,y,depth,leaf=10) {
  rpart(y~.,data=data.frame(y=y,x),method="anova",
        control=rpart.control(cp=0,xval=0,maxdepth=depth,minbucket=leaf,minsplit=2*leaf))
}
boost <- function(x,y,depth,rounds) {
  start <- mean(y)
  fit <- rep(start,length(y))
  trees <- vector("list",rounds)
  for (i in seq_len(rounds)) {
    trees[[i]] <- tree(x,y-fit,depth)
    fit <- fit + 0.05*predict(trees[[i]],x)
  }
  list(start=start,trees=trees)
}
forecast <- function(model,x,n=length(model$trees)) {
  p <- rep(model$start,nrow(x))
  for (i in seq_len(n)) p <- p+0.05*predict(model$trees[[i]],x)
  unname(p)
}
# Expanding windows. Every candidate is scored on the next year.
grid <- rbind(expand.grid(method="Tree",depth=c(3,5,8),setting=c(5,15,30)),
              expand.grid(method="Boosting",depth=c(1,2,3),setting=c(60,150,300)))
fold <- function(year) {
  a <- subset(d,Year_Sold<year)
  b <- subset(d,Year_Sold==year)
  g <- grid
  pools <- lapply(1:3,function(k) boost(a[features],a$Sale_Price,k,300))
  g$MAE <- vapply(seq_len(nrow(g)),function(i) {
    k <- g$depth[i]
    s <- g$setting[i]
    p <- if (g$method[i]=="Tree") predict(tree(a[features],a$Sale_Price,k,s),b[features]) else
      forecast(pools[[k]],b[features],s)
    mae(b$Sale_Price,p)
  },numeric(1))
  base <- predict(lm(Sale_Price~Gr_Liv_Area,a),b)
  rbind(g,data.frame(method="Size only",depth=0,setting=0,MAE=mae(b$Sale_Price,base))) |>
    transform(validation_year=year)
}
cv <- do.call(rbind,lapply(2008:2009,fold))
save_csv(cv,"validation")
avg <- aggregate(MAE~method+depth+setting,cv,mean)
best <- do.call(rbind,lapply(split(avg,avg$method),function(z) z[which.min(z$MAE),]))
best <- best[order(best$MAE),]
save_csv(best,"selected")
print(best)
stopifnot(best$method[1]=="Boosting")
# Lock choices before evaluating 2010.
a <- subset(d,Year_Sold<2010)
b <- subset(d,Year_Sold==2010)
x <- b[features]
y <- b$Sale_Price
tune <- best["Tree",]
tr <- tree(a[features],a$Sale_Price,tune$depth,tune$setting)
tune <- best["Boosting",]
m <- boost(a[features],a$Sale_Price,tune$depth,tune$setting)
p <- data.frame(Size=predict(lm(Sale_Price~Gr_Liv_Area,a),b),Tree=predict(tr,x),Boosting=forecast(m,x))
save_csv(data.frame(b,p),"predictions")
scores <- data.frame(model=names(p),t(sapply(p,function(z)
  c(MAE=mae(y,z),RMSE=sqrt(mean((y-z)^2)),within10=mean(abs(y-z)<=.1*y)))))
print(scores)
save_csv(scores,"metrics")
set.seed(1010)
imp <- do.call(rbind,lapply(features,function(f) {
  shuffled <- lapply(seq_len(30),function(i) {
    z <- x
    z[[f]] <- sample(x[[f]])
    z
  })
  estimates <- matrix(forecast(m,do.call(rbind,shuffled)),nrow=nrow(x))
  changes <- colMeans(abs(estimates-y))-mae(y,p$Boosting)
  data.frame(feature=f,increase=mean(changes),shuffle_sd=sd(changes))
}))
imp$label <- c("Living area","Year built","Basement area","Garage capacity","Lot area",
               "Remodel year","Full bathrooms","Fireplaces","Neighborhood")
imp <- imp[order(-imp$increase),]
print(imp)
save_csv(imp,"importance")
capture.output(sessionInfo(),file="results/session.txt")
source("code/figures.R")
source("code/publish.R")
