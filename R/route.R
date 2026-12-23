library(sf)
dir.create("outputs",showWarnings=FALSE)
dir.create("figures",showWarnings=FALSE)
m <- read.csv("data/metadata.csv",stringsAsFactors=FALSE)
stopifnot(all(c("C","alpha_hr_m","gage_reach","selection","sources","quality","terrain","coefficient_basis","delay_basis","slope_review") %in% names(m)),all(vapply(m[setdiff(names(m),c("slope_review","snap_m"))],function(x)all(!is.na(x) & nzchar(trimws(as.character(x)))),logical(1))))
stopifnot(nrow(m)==1, all(is.finite(c(m$alpha_hr_m,m$C))),m$alpha_hr_m>0,m$C>0,m$C<=1)
d <- read.csv("data/event.csv")
stopifnot(all(c("time","precip_mm","discharge_m3s") %in% names(d)))
d$time <- as.POSIXct(d$time,format="%Y-%m-%d %H:%M:%S",tz="UTC")
p <- d$precip_mm
q <- d$discharge_m3s
n <- nrow(d)
stopifnot(n>1,!anyNA(d$time),all(diff(as.numeric(d$time))==3600),all(is.finite(p)),all(is.finite(q)),min(p)>=0,min(q)>=0,max(p)>0)
d$effective_precipitation_mm <- p*m$C
d$runoff_coefficient <- m$C
stopifnot(all(d$effective_precipitation_mm>=0 & d$effective_precipitation_mm<=p))
write.csv(d,"data/event_with_effective_precipitation.csv",row.names=FALSE)
source("R/network.R",local=TRUE)
stopifnot(m$gage_reach==13895)
if(any(S<=0|S>1)) {
 write.csv(st_drop_geometry(r)[S<=0|S>1,fields],"outputs/check_slopes.csv",row.names=FALSE)
 if(is.na(m$slope_review)||!nzchar(m$slope_review)) stop("Review slopes and document in metadata.")
}
delay <- rep(NA_real_,length(L))
for(i in rev(queue)) delay[i] <- L[i]*m$alpha_hr_m+max(0,delay[up[[i]]])
r$delay_hr <- delay
r$travel_time_hr <- L*m$alpha_hr_m
write.csv(st_drop_geometry(r),"outputs/routing.csv",row.names=FALSE)
ip <- which.max(p)
iq <- which.max(q)
stamp <- function(i) format(d$time[i],"%Y-%m-%d %H:%M UTC",tz="UTC")
metrics <- data.frame(metric=c("First hour","Last hour","Hours","Rain","Effective rain","Peak hourly rain","Peak effective rain","Peak rain and effective rain time","Peak observed flow","Peak flow time","Peak lag","Volume including baseflow","Runoff coefficient","Travel coefficient","Longest delay","Reaches","Headwaters","Outlet reach"),value=c(stamp(1),stamp(n),n,sum(p),sum(d$effective_precipitation_mm),max(p),max(d$effective_precipitation_mm),stamp(ip),max(q),stamp(iq),iq-ip,sum(q)*3600,m$C,m$alpha_hr_m,max(delay),length(L),sum(headwater),r$reach_id[end]),unit=c("","","h","mm","mm","mm","mm","","m³/s","","h","m³","fraction","h/m","h","","",""))
write.csv(metrics,"outputs/metrics.csv",row.names=FALSE)
