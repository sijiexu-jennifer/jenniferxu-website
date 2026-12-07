ink <- "#172b4d"
blue <- "#277da1"
red <- "#ba4054"
money <- scales::label_dollar(accuracy=1)
theme_set(theme_minimal(base_size=15)+theme(
  plot.title=element_text(face="bold",colour=ink,size=18),
  panel.grid.minor=element_blank(),axis.title=element_text(colour=ink),
  plot.margin=margin(15,22,12,12)))
draw <- function(g,file,h=4.5) ggsave(paste0("results/figures/",file,".png"),g,
  width=8.5,height=h,dpi=180,bg="white")
scores$label <- factor(c("Size only","Single tree","Boosting"),levels=c("Boosting","Single tree","Size only"))
draw(ggplot(scores,aes(MAE,label))+geom_col(fill=c(ink,blue,red),width=.55)+
  geom_text(aes(label=money(MAE)),hjust=-.1,size=5)+
  scale_x_continuous(labels=money,limits=c(0,max(scores$MAE)*1.24))+
  labs(title="How far off was the average estimate?",x="Mean absolute error, 2010 sales",y=NULL),"errors",3.5)
draw(ggplot(data.frame(actual=y,estimate=p$Boosting),aes(actual,estimate))+
  geom_abline(slope=1,intercept=0,colour=red,linewidth=.8)+
  geom_point(alpha=.58,colour=blue,size=2)+coord_fixed(xlim=c(0,650000),ylim=c(0,650000))+
  scale_x_continuous(labels=scales::label_dollar(scale=.001,suffix="k"))+
  scale_y_continuous(labels=scales::label_dollar(scale=.001,suffix="k"))+
  labs(title="Where did boosting miss?",x="Actual sale price",y="Boosted estimate"),"sales",5.8)
draw(ggplot(imp,aes(increase,reorder(label,increase)))+
  geom_segment(aes(x=0,xend=increase,yend=reorder(label,increase)),colour="#a5becb",linewidth=1.3)+
  geom_point(size=3.4,colour=blue)+geom_text(aes(label=money(increase)),hjust=-.23,size=4)+
  scale_x_continuous(labels=money,expand=expansion(mult=c(.02,.24)))+
  labs(title="Which details did the model rely on?",x="Increase in mean absolute error after shuffling",y=NULL),"importance")
