library(sf)
r <- st_read("data/reaches.gpkg",layer="reaches",quiet=TRUE)
g <- st_read("data/reaches.gpkg",layer="gage",quiet=TRUE)
if (all(st_geometry_type(r)=="MULTILINESTRING")) {
 stopifnot(all(lengths(st_geometry(r))==1L))
 r <- st_cast(r,"LINESTRING")
}
fields <- c("reach_id","from_node","to_node","strahler_order","length_m","slope_dec","slope_pct","elev_up_m","elev_dn_m")
stopifnot(nrow(r)>0,all(fields %in% names(r)),!anyNA(st_drop_geometry(r)[fields]),!anyDuplicated(r$reach_id),!anyDuplicated(r$from_node),all(st_geometry_type(r)=="LINESTRING"),st_crs(r)$epsg==26910,nrow(g)==1,st_geometry_type(g)=="POINT",st_crs(g)==st_crs(r))
L <- as.numeric(st_length(r))
S <- (r$elev_up_m-r$elev_dn_m)/L
stopifnot(all(is.finite(L)),all(L>0),all(abs(L-r$length_m)<pmax(.1,L*.001)),all(abs(S-r$slope_dec)<.0001),all(abs(S*100-r$slope_pct)<.01),all(r$strahler_order>=1),all(r$strahler_order==floor(r$strahler_order)))
down <- match(r$to_node,r$from_node)
end <- which(is.na(down))
stopifnot(length(end)==1,r$reach_id[end]==13895)
xy <- lapply(st_geometry(r),function(a) as.matrix(a)[,1:2,drop=FALSE])
starts <- do.call(rbind,lapply(xy,function(a)a[1,]))
ends <- do.call(rbind,lapply(xy,function(a)a[nrow(a),]))
stopifnot(all(sqrt(rowSums((ends[-end,,drop=FALSE]-starts[down[-end],,drop=FALSE])^2))<1),sqrt(sum((ends[end,]-st_coordinates(g)[1,1:2])^2))<=0.001)
up <- split(seq_along(down),factor(down,levels=seq_along(down)))
headwater <- lengths(up)==0

stopifnot(nrow(r)==18700,sum(headwater)==9378)
# Follow the entire tree backwards from the gage once.
queue <- integer(nrow(r))
queue[1] <- end
last <- 1L
path_m <- numeric(nrow(r))
path_m[end] <- L[end]
for (j in seq_len(nrow(r))) {
 if(j>last) stop("Disconnected reaches")
 i <- queue[j]
 kids <- up[[i]]
 if(length(kids)){
  queue[last+seq_along(kids)] <- kids
  last <- last+length(kids)
  path_m[kids] <- path_m[i]+L[kids]
 }
}
stopifnot(last==nrow(r),!anyDuplicated(queue))
cat("Network verified:",nrow(r),"reaches,",sum(headwater),"headwaters, outlet",r$reach_id[end],"longest path (m)",max(path_m),"\n")
