files <- list.files("~/R/memtests/valgrindExtra", pattern = "[.]out$", full.names = TRUE)
bpath <- "/vols/ftp/pub/bdr/memtests/valgrind"
f2 <- list.files(bpath)
ff2 <- paste0(file.path("/data/localhost/R/memtests/valgrindExtra", f2), ".out")
files <- setdiff(files,ff2)

for(f in files) {
l <- readLines(file.path("~/R/packages/tests-vg", basename(f)), warn = FALSE)
if(!any(grepl("Status.*ERROR", l, useBytes = TRUE))) {
message("removing ", basename(f))
file.remove(f)
}
}

