# Image Processing Makefile
# Converts jpg, tga, and ppm files to png and creates archive
# @author Felix T. && Mauro S.

# Default SIZE value
SIZE = 100

# Prevent make from deleting intermediate files
.SECONDARY:

# Find source files
JPG := $(wildcard *.jpg)
TGA := $(wildcard *.tga)
PPM := $(wildcard *.ppm)

# Generate target file names - use existing ppm files and convert jpg/tga to ppm
CONVERTED_PPM := $(JPG:.jpg=.ppm) $(TGA:.tga=.ppm)
ALL_PPM := $(CONVERTED_PPM) $(PPM)
SCALED := $(ALL_PPM:.ppm=.scaled)
PNG := $(ALL_PPM:.ppm=.png)
# Archive filename
ARCHIVE = archive.tgz

# Default target
all: $(ARCHIVE)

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
png: $(PNG)

# Archive target - alias for archive.tgz
archive: $(ARCHIVE)

# Create TGZ archive- -cf stands for create file.
$(ARCHIVE): $(PNG)
	tar --gzip -cf $@ $^

# Convert JPG to PPM
%.ppm: %.jpg
	jpegtopnm $< > $@

# Convert TGA to PPM
%.ppm: %.tga
	tgatoppm $< > $@

# Scale PPM files - fit into SIZE x SIZE box while preserving aspect ratio
%.scaled: %.ppm
	pnmscale -xysize $(SIZE) $(SIZE) $< > $@

# Convert scaled files to PNG
%.png: %.scaled
	pnmtopng $< > $@

# Clean target - remove all generated files. -f Forces the deletion.
clean:
	rm -f $(CONVERTED_PPM) $(SCALED) $(PNG) $(ARCHIVE)

# Declare phony targets
.PHONY: all help png archive clean