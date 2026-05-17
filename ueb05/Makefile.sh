# Image Processing Makefile
# Converts jpg, tga, and ppm files to png and creates archive
# Default SIZE value
SIZE = 100
# Prevent make from deleting intermediate files
.SECONDARY:
# Find source files
jpg := $(wildcard *.jpg)
tga := $(wildcard *.tga)
ppm := $(wildcard *.ppm)
# Generate target file names
jpg-ppm := $(jpg:.jpg=.ppm)
tga-ppm := $(tga:.tga=.ppm)
all-ppm := $(jpg-ppm) $(tga-ppm) $(ppm)
scaled := $(all-ppm:.ppm=.scaled)
png := $(all-ppm:.ppm=.png)
# Default target
all: archive.tgz
# Help target
help:
    @echo "Makefile which scales and converts jpg, tga and ppm files to png and generates an archive"
    @echo ""
    @echo "VARIABLES"
    @echo "  SIZE     - specifies the largest image size (default=100)"
    @echo ""
    @echo "TARGETS"
    @echo "  all      - default target, does the same as tar target"
    @echo "  archive  - scale and convert all jpg, tga and ppm files to png and create an archive.tgz"
    @echo "  png      - scale and convert all jpg, tga and ppm files to png"
    @echo "  help     - display this help and exit"
    @echo "  clean    - remove all generated files"
# PNG target - convert all images to PNG
png: $(png)
# Archive target - alias for archive.tgz
archive: archive.tgz
# Create TGZ archive
archive.tgz: $(png)
    tar --gzip -cf $@ $^
# Convert JPG to PPM
%.ppm: %.jpg
    jpegtopnm $< > $@
# Convert TGA to PPM
%.ppm: %.tga
    tgatoppm $< > $@
# Scale PPM files
%.scaled: %.ppm
    pnmscale -xysize $(SIZE) $(SIZE) $< > $@
# Convert scaled files to PNG
%.png: %.scaled
    pnmtopng $< > $@
# Clean target - remove all generated files
clean:
    rm -f $(jpg-ppm) $(tga-ppm) $(scaled) $(png) archive.tgz
# Declare phony targets
.PHONY: all help png archive clean