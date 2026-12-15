library(ggplot2)
ink <- "#172b4d"
blue <- "#21678c"
red <- "#ba384e"
base_theme <- theme_minimal(base_size=14) +
  theme(panel.grid.minor=element_blank(), panel.grid.major.x=element_blank(),
        text=element_text(colour=ink), axis.text=element_text(colour=ink),
        strip.text=element_text(face="bold", hjust=0, colour=ink, size=14),
        plot.background=element_rect(fill="white", colour=NA),
        plot.margin=margin(12,15,10,12), legend.position="top")
save_plot <- function(g, name, height) {
  ggsave(file.path("results/figures", name), plot=g, width=8, height=height,
         device=ragg::agg_png, units="in", dpi=200, bg="white")
}
main <- subset(irf, timing=="rate_last" & variable!="growth")
main$panel <- factor(main$variable, levels=c("rate","GDP","inflation"),
                     labels=c("Three-month bill rate (percentage points)",
                              "Real GDP level (log percent)",
                              "Annualized CPI inflation (percentage points)"))
impulse <- ggplot(main, aes(horizon, median)) +
  geom_hline(yintercept=0, colour="#718092", linetype=2) +
  geom_ribbon(aes(ymin=lower, ymax=upper), fill=blue, alpha=.18) +
  geom_line(colour=blue, linewidth=1.1) +
  geom_point(colour=blue, size=1.8) +
  facet_wrap(~panel, ncol=1, scales="free_y") +
  scale_x_continuous(breaks=seq(0,12,2)) +
  labs(x="Quarters after the shock", y=NULL) + base_theme
save_plot(impulse,"responses.png",7.3)

compare <- subset(irf, variable=="GDP")
compare$timing <- factor(compare$timing, levels=c("rate_last","rate_first"),
                         labels=c("Rate moves last","Rate moves first"))
timing_plot <- ggplot(compare, aes(horizon, median, colour=timing, linetype=timing)) +
  geom_hline(yintercept=0, colour="#718092") +
  geom_line(linewidth=1.2) +
  geom_point(data=subset(compare, horizon==4), size=3) +
  scale_colour_manual(values=c(blue,red)) +
  scale_x_continuous(breaks=seq(0,12,2)) +
  labs(title="Real GDP after a one-point interest rate surprise",
       x="Quarters after the shock", y="Log percent from baseline",
       colour=NULL, linetype=NULL) + base_theme
save_plot(timing_plot, "timing.png", 4.2)

trace$label <- paste("Chain", trace$chain)
trace_plot <- ggplot(trace, aes(draw, GDP_gap)) +
  geom_line(colour=blue, alpha=.7, linewidth=.27) +
  facet_wrap(~label, ncol=2) +
  labs(x="Draw after warm-up", y="GDP at quarter 4 (log percent)") + base_theme
save_plot(trace_plot,"chains.png",4.2)
