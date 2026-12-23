# Run after route.R in the same session
h <- seq_len(n + ceiling(max(delay)))
pal <- colorRampPalette(c("#CBDAE0","#158A90","#163657","#DF601C"))(101)
pulse <- function(t) approx(seq_len(n),d$effective_precipitation_mm,xout=t-delay,yleft=0,yright=0)$y
states <- lapply(h,function(t) data.frame(reach_id=r$reach_id,strahler_order=r$strahler_order,cumulative_time_hr=delay,display_utc=(d$time[1]+(t-1)*3600),source_utc=(d$time[1]+(t-1)*3600)-delay*3600,pulse_mm=pulse(t)))
saveRDS(states,"outputs/states.rds")
frame <- function(t,file){
 png(file,width=1440,height=860,res=126)
 on.exit(dev.off())
 layout(matrix(c(1,2,1,3),2,byrow=TRUE),widths=c(1,1.15))
 par(mar=c(3,2,4,1),fg="#15364A",col.main="#15364A",family="sans")
 a <- states[[t]]$pulse_mm
 plot(st_geometry(r),col=pal[1+round(100*a/max(d$effective_precipitation_mm))],lwd=.5+r$strahler_order*.74,main=paste("Little River |",format(d$time[1]+(t-1)*3600,"%Y-%m-%d %H:%M UTC",tz="UTC")),axes=FALSE)
 plot(st_geometry(g),add=TRUE,pch=24,bg="#FFCD58",cex=1.6)
 legend("bottomleft",legend=c("Gage","Line width = stream order"),pch=c(24,NA),pt.bg="#FFCD58",lty=c(NA,1),bty="n",cex=.76)
 mtext(sprintf("Routed effective rain (mm)    0                  %.2f                  %.2f",max(d$effective_precipitation_mm)/2,max(d$effective_precipitation_mm)),1,line=1,cex=.76)
 u <- par("usr")
 z <- seq(u[1],u[2],length.out=102)
 rect(z[-102],u[3],z[-1],u[3]+diff(u[3:4])*.015,col=pal,border=NA)
 par(mar=c(4.2,5,3,1))
 plot(seq_len(n)-1,q,type="l",lwd=3,col="#15596A",main=sprintf("Observed flow | peak lag %+d h",iq-ip),xlab="Hours from start",ylab="Discharge (m³/s)",xlim=c(-.5,length(h)-.5),xaxs="i",ylim=c(0,max(1,q)*1.09))
 abline(v=c(ip,iq)-1,lty=3,col="#506775")
 points(iq-1,q[iq],pch=19,col="#A44121")
 abline(v=t-1,col="#DB5A17",lwd=2)
 points(t-1,q[t],pch=21,bg="white")
 plot(seq_len(n)-1,p,type="n",xlab="Hours from start",ylab="Rain (mm)",main="Hourly precipitation",xlim=c(-.5,length(h)-.5),xaxs="i",ylim=c(0,max(p)*1.1))
 rect(seq_len(n)-1.43,0,seq_len(n)-.57,p,col="#21888B",border=NA)
 abline(v=ip-1,lty=3)
 abline(v=t-1,col="#DB5A17",lwd=2)
}
files <- file.path(tempdir(),sprintf("pulse_%05d.png",h))
for(t in h) {message("Frame ",t," of ",length(h)); frame(t,files[t])}
file.copy(files[iq],"figures/still.png",overwrite=TRUE)
gifski::gifski(
  png_files = files,
  gif_file = file.path(getwd(), "outputs",
                       "storm_animation.gif"),
  width = 1440, height = 860,
  delay = 0.22, loop = TRUE
)
stopifnot(file.exists("outputs/storm_animation.gif"))
