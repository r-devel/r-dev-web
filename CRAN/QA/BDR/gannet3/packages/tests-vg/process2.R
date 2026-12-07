files <- list.files("~/R/memtests/valgrindExtra", pattern = "[.](out|log)$", full.names = TRUE)
Package <- sub("[.](out|log)$", "", basename(files))
Versions <- character()
for(f in files) {
    f <- sub("log$", "out", f)
    ver <- grep("^[*] this is package", readLines(f, 20), value = TRUE, useBytes = TRUE)
    ver <- sub(".*version ‘([^’]+)’.*", "\\1", ver)
    if(length(ver) == 0L) ver <-NA
    Versions <- c(Versions, ver)
}
DF <- data.frame(Package = Package, Version = Versions,
                 kind = rep_len("valgrindExtra", length(files)),
                 href = paste0("https://www.stats.ox.ac.uk/pub/bdr/memtests/valgrindExtra/", basename(files)),
                 stringsAsFactors = TRUE)
write.csv(DF, "~/Rlogs/memtests/valgrindExtra.csv", row.names = FALSE, quote = FALSE)

