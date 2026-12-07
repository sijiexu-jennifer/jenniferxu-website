# Fill the article and table directly from the analysis.
num <- function(x) format(round(x),big.mark=",",scientific=FALSE,trim=TRUE)
usd <- function(x) paste0("&#36;",num(x))
pct <- function(x) sprintf("%.1f%%",100*x)
area <- as.numeric(names(which.max(table(x$Gr_Liv_Area))))
ids <- which(x$Gr_Liv_Area==area)
pair <- ids[x$Neighborhood[ids]=="Briardale"]
stopifnot(length(pair)==2,all(x[pair[1],]==x[pair[2],]))
tab <- c("| Model | MAE | RMSE | Within 10% |","|:--|--:|--:|--:|",
  sprintf("| %s | %s | %s | %s |",c("Size only","Single tree","Boosting"),
          usd(scores$MAE),usd(scores$RMSE),pct(scores$within10)))
values <- list(area=num(area),count=length(ids),low=usd(min(y[ids])),high=usd(max(y[ids])),
 base=usd(p$Size[ids[1]]),total=num(nrow(d)),depth=best["Tree","depth"],leaf=best["Tree","setting"],
 rounds=tune$setting,bd=tune$depth,cv=usd(tune$MAE),train=num(nrow(a)),test=length(y),
 table=paste(tab,collapse="\n"),gain=pct(1-scores$MAE[3]/scores$MAE[1]),
 diff=usd(scores$MAE[2]-scores$MAE[3]),share=pct(scores$within10[3]),
 miss=usd(max(abs(y-p$Boosting))),first=tolower(imp$label[1]),second=tolower(imp$label[2]),
 cost=usd(imp$increase[1]),same=usd(p$Boosting[pair[1]]),one=usd(min(y[pair])),two=usd(max(y[pair])))
article <- readLines("code/article.txt",encoding="UTF-8")
for (key in names(values)) article <- gsub(paste0("@",key,"@"),values[[key]],article,fixed=TRUE)
stopifnot(!any(grepl("@[a-z]+@",article)))
writeLines(article,"index.qmd")
file.copy("README.md","README.txt",overwrite=TRUE)
if (file.exists("replication.zip")) unlink("replication.zip")
stopifnot(zip("replication.zip",c("README.md","index.qmd","styles.css","code","data","results"),flags="-rqX")==0)
