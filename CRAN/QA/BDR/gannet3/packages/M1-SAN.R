#! /usr/local/bin/Rscript

Sys.setlocale("LC_COLLATE", "C") -> junk

files <- list.dirs("/vols/ftp/pub/bdr/M1-SAN/",  recursive = FALSE, full.names = TRUE)
Package <- basename(files)
Versions <- character()
for(f in files) {
    ver <- grep("^[*] this is package", readLines(file.path(f, "00check.log"), n = 25), value = TRUE)
    ver <- sub(".*version ‘([^’]+)’.*", "\\1", ver)
    if(!length(ver)) ver <- NA_character_
    Versions <- c(Versions, ver)
}
DF <- data.frame(Package = Package,
		 Version = Versions,
                  kind = rep_len("M1-SAN", length(files)),
                  href = paste0("https://www.stats.ox.ac.uk/pub/bdr/M1-SAN/", basename(files)),
                  stringsAsFactors = TRUE)

write.csv(DF, "~/Rlogs/memtests/M1-SAN.csv", row.names = FALSE, quote = FALSE)

