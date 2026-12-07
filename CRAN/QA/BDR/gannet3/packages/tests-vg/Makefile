RDEV=~/R/R-devel-vg/bin/R
R_OPTS=--check-subdirs=yes-maybe --use-valgrind --extra-arch --no-stop-on-test-error
RLIBS=~/R/R-devel/site-library::~/R/test-BioCdata

.PHONY: all check clean veryclean unpack

include ../Makefile.common
REBayes-OPTS = --install=fake
Rmosek-OPTS = --install=fake

bio3d-OPTS = --no-tests

%.out: %.in
	@echo $* ...
	@rm -f $*/src/*.[s]o $*/src/*.a $*/src/*/*.o $*/src/*/*/*.o
	-+@R_LIBS=$(RLIBS) $($*-VARS) time -f "Time %E, %U + %S" $(RDEV) CMD check $(R_OPTS) $($*-OPTS) $* > $@ 2>&1
	@rm -rf $* $*.Rcheck/$*
	@echo ... $* done

dummy:
	@echo "dummy first target"

all:
	@make unpack
	@./RunScript
	@make process summary2 process2

check: $(OUTS)

process:
	@cp -p /vols/ftp/pub/bdr/memtests/README.txt /vols/ftp/pub/bdr/memtests/valgrind
	@/data/localhost/ripley/R/R-devel-vg/bin/Rscript summary.R
	@/data/localhost/ripley/R/R-devel-vg/bin/Rscript process.R
	@cp -p valgrind.csv ~/Rlogs/memtests
summary2:
	@/data/localhost/ripley/R/R-devel-vg/bin/Rscript summary2.R
process2:
	@/data/localhost/ripley/R/R-devel-vg/bin/Rscript process2.R

backup:
	@mkdir -p ../KEEP/tests-vg-keep
	@cp -p Makefile pkgdiff RunScript unpack.R *.out ../KEEP/tests-vg-keep

clean:
	find * -maxdepth 0 -type d -exec rm -rf {} \;
	rm -f *.in

veryclean: clean
	rm -f *.out

unpack:
	@/data/localhost/ripley/R/R-devel-vg/bin/Rscript unpack.R
