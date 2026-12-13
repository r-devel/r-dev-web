Check results using R-devel on an arm64 Mac running macOS 27.2.1
'Golden Gate' with Xcode/CLT 27.3 RC (hence Apple clang 21) and the
build of gfortran (a fork of 14.2) from
https://github.com/R-macos/gcc-14-branch/releases

[According to https://en.wikipedia.org/wiki/Xcode that version of Apple
clang corresponds to LLVM clang 21.1.6, but the correspondence seems loose.]

Historically these checks were first done in 2020 on M1 MBA and since
2021-11 on an M1 Pro MBP. 

Timezone Europe/London
Locale en_GB.UTF-8, LC_COLLATE=C

NB: in recent macOS in that locale the am/pm indicator is "a.m."  or
"p.m." and not AM/PM as in POSIX's C locale and all English locales on
most other platforms.

Details as in the R-admin manual, with config.site containing

CC="clang -mmacos-version-min=26"
OBJC=$CC
FC="/opt/gfortran/bin/gfortran -mmacosx-version-min=26"
CXX="clang++ -mmacos-version-min=26"
CFLAGS="-falign-functions=8 -g -O2 -Wall -pedantic -Wconversion -Wno-sign-conversion -Wstrict-prototypes"
C17FLAGS="-falign-functions=8 -g -O2 -Wall -pedantic -Wconversion -Wno-sign-conversion -Wno-strict-prototypes"
C90FLAGS=$C17FLAGS
C99FLAGS=$C17FLAGS
CXXFLAGS="-g -O2 -Wall -pedantic -Wconversion -Wno-sign-conversion"
CPPFLAGS='-isystem /opt/R/arm64/include'
FFLAGS="-g -O2 -Wall -pedantic"
LDFLAGS=-L/opt/R/arm64/lib
R_LD_LIBRARY_PATH=/opt/R/arm64/lib

and configured with

~/R/svn/R-devel/configure -C \
--enable-R-shlib --enable-memory-profiling \
--with-tcl-config=/opt/R/arm64/lib/tclConfig.sh \
--with-tk-config=/opt/R/arm64/lib/tkConfig.sh \
--without-lapack \
PKG_CONFIG_PATH=/opt/R/arm64/lib/pkgconfig:/usr/lib/pkgconfig

External libraries are downloaded from
https://mac.r-project.org/bin/darwin23/arm64/
or where possible installed via minor modifications to Simon Urbanek's
'recipes' at https://github.com/R-macos/recipes .  The main exceptions
are those which need to use dynamic libraries (such as openmpi and
libmariadb).  Some have been rebuilt to later versions, including

geos proj symphony

Currently this uses PROJ 9.9.0, GEOS 3.15.1, GDAL 3.13.3.  (GDAL needs
manual patching of gdal-config, so not installed via recipes.)

Prior to macOS 27 Apple provided iODBC libraries but no longer shipped
the headers, which can be found via
https://opensource.apple.com/releases/ .  (They had not changed for
many years, so for example

https://github.com/apple-oss-distributions/iodbc/archive/iodbc-42.6.tar.gz

continued to work.)

However, macOS 27 removed the iODBC libraries, but iODBC
can be installed from

https://www.iodbc.org/dataspace/doc/iodbc/wiki/iodbcWiki/Downloads

Or unixODBC could be used (available as a recipe).

Note the version specification in

CC="clang -mmacos-version-min=26"
FC="/opt/gfortran/bin/gfortran -mmacosx-version-min=26"
CXX="clang++ -mmacos-version-min=26"

R CMD INSTALL will link with one of these (unless perhaps the package
has a src/Makefile).  So if you do not use the macros in etc/Makefile
to compile your code (and Rust users often do not), you need to ensure
the minimum version is set when compiling.

pandoc is their binary arm64 Mac build, currently 3.14 (and updated often).

Java is 25.0.5 from https://adoptium.net

JAGS is a binary install from
https://sourceforge.net/projects/mcmc-jags/files/JAGS/5.x/macOS/

ghoatscript is 10.06.0 from MacTeX 2026, which provides the TeX
installation.

There is a testing service for the CRAN M1mac setup at
https://mac.r-project.org/macbuilder/submit.html .  Some ways in which
this may differ from the CRAN checks:

- Using R-devel not R 4.[56].x
- timezone is Europe/London not Pacific/Auckland (which does use AM/PM)
- OS and Command Line Tools are kept up-to-date.
   (According to https://cran.r-project.org/web/checks/check_flavors.html
   the CRAN check service for 'r-release' is running macOS 15.7.1 and
   Apple clang 17.0.0 (but the macOS 14.5 SDK), whereas the
  'r-oldrelease' checks use macOS 13.4 and Apple clang 14.0.0, but it
  seems actually macOS 13.7.8, clang 14.0.3 and the 11.3.1 SDK.) 
- The TeX installation (MacTeX, currently 2026) is updated daily.
  Apparently the CRAN checks use TinyTex.
- Later C/C++ compilers, different flags.
  Apple clang 14.0.3 was a major update from 14.0.0, with many aspects
    of LLVM clang 15/16 having been ported.
  Version 15.0.0 was a minor update from 14.0.3, includes support for C23.
  Version 16.0.0 ported some changes from LLVM clang 19.
  Version 17.0.0 ported some changes from LLVM clang 20, including
    accepting -std=gnu23.
- External software is (mainly) kept up-to-date -- see above.
    This includes Java 25 and cmake, currently 4.4.5 (a default
    install, so not on the path).
    OpenMPI is installed for Rmpi, bigGP, npRmpi, pbdMPI and pbdSLAP,
    currently 5.0.11.
- Package INLA is installed -- requires a binary install on Macs.
- Recently some CRAN arm64 checks have OpenMP enabled, which is
   OS-version-specific (and not done for the Intel checks).
- cargo/rustc are under ~/.cargo and not on the path.

Packages with non-default installs:

sf: --configure-args='--with-data-copy'

and for gdalraster terra vapour vol2birdR

Options used for 'R CMD check':

limit stacksize 20M
setenv _R_CHECK_FORCE_SUGGESTS_ FALSE
setenv LC_CTYPE en_GB.UTF-8
setenv RMPI_TYPE OPENMPI
setenv R_BROWSER false
setenv R_PDFVIEWER false
setenv _R_CHECK_INSTALL_DEPENDS_ true
#setenv _R_CHECK_SUGGESTS_ONLY_ true
setenv _R_CHECK_NO_RECOMMENDED_ true
setenv _R_CHECK_TIMINGS_ 10
setenv _R_CHECK_DEPRECATED_DEFUNCT_ true
setenv _R_CHECK_CODE_ASSIGN_TO_GLOBALENV_ true
setenv _R_CHECK_CODE_DATA_INTO_GLOBALENV_ true
setenv _R_CHECK_SCREEN_DEVICE_ warn
setenv _R_CHECK_S3_METHODS_NOT_REGISTERED_ true
setenv _R_CHECK_OVERWRITE_REGISTERED_S3_METHODS_ true
setenv _R_CHECK_NATIVE_ROUTINE_REGISTRATION_ true
setenv _R_CHECK_FF_CALLS_ registration
setenv _R_CHECK_PRAGMAS_ true
setenv _R_CHECK_COMPILATION_FLAGS_ true
setenv _R_CHECK_COMPILATION_FLAGS_KNOWN_ "-Wconversion -Wno-sign-conversion"
setenv _R_CHECK_THINGS_IN_TEMP_DIR_ true
setenv _R_CHECK_THINGS_IN_TEMP_DIR_EXCLUDE_ "^(ompi|dsymutil)"
setenv _R_CHECK_MATRIX_DATA_ TRUE
setenv _R_CHECK_ORPHANED_ true
setenv _R_CHECK_BROWSER_NONINTERACTIVE_ true
setenv _R_CHECK_MBCS_CONVERSION_FAILURE_ true
setenv _R_CHECK_BASHISMS_ true
setenv _R_CHECK_LIMIT_CORES_ true

setenv _R_CHECK_RD_VALIDATE_RD2HTML_ true
setenv _R_CHECK_RD_MATH_RENDERING_ true
setenv _R_CHECK_VALIDATE_UTF8_ true

setenv R_DEFAULT_INTERNET_TIMEOUT 600
setenv NOAWT 1
setenv RGL_USE_NULL true
setenv WNHOME /usr/local/wordnet-3.1

setenv _R_CHECK_XREFS_USE_ALIASES_FROM_CRAN_ TRUE

setenv _R_CHECK_RD_VALIDATE_RD2HTML_ true
setenv _R_CHECK_RD_MATH_RENDERING_ true
setenv _R_CHECK_VALIDATE_UTF8_ true

and cosmetically

setenv _R_CHECK_VIGNETTES_SKIP_RUN_MAYBE_ true
setenv _R_CHECK_TESTS_NLINES_ 0
setenv _R_CHECK_VIGNETTES_NLINES_ 0

A parallel make is used and packages are checked in parallel --
installing or checking a single package may use up to 8 CPUs.
