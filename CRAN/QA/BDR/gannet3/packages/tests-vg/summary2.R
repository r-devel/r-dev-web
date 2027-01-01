files <- list.files("~/R/memtests/valgrindExtra", pattern = "[.]out$", full.names = TRUE)
bpath <- "/vols/ftp/pub/bdr/memtests/valgrind"
f2 <- list.files(bpath)
ff2 <- paste0(file.path("/data/localhost/R/memtests/valgrindExtra", f2), ".out")
files <- setdiff(files,ff2)

for(f in files) {
    f <- file.path("~/R/packages/tests-vg", basename(f))
    if (!file.exists(f)) next
    l <- readLines(f, warn = FALSE)
    if(!any(grepl("Status.*ERROR", l, useBytes = TRUE))) {
       message("removing ", basename(f))
      file.remove(f)
    }
}

## Now update any files which have ben rerun.
path <- "~/R/memtests/valgrindExtra"
files <- list.files(path, pattern = "[.]out$")
fi <- file.info(files)$mtime
f2 <- file.path(path, files)
fi2 <- file.info(f2)$mtime
up <- fi > fi2
f <- files[!is.na(up) & up]
file.copy(f, file.path(path, f), overwrite = TRUE, copy.date = TRUE)

