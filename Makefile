# Makefile for Tongji Thesis Template

###################
# Configuration
###################

# Basename of thesis
THESIS = main

# Basenames of the standalone administrative documents (task book, opening
# report, mid-term report) — each is its own tongjithesis document, sharing
# chapters/metadata.tex but selected via the doctype= class option.
FORMS = taskbook proposal midterm

# Basenames of the master's or doctoral thesis and its spine (graduate theses;
# graduate.tex sets degree=master or degree=doctor, spine.tex doctype=spine).
GRADUATE = graduate spine

# Basename of the thesis written in English (language=english), built by `make english`.
ENGLISH = main-en

# LaTeX engines options
ENGINES = -xelatex -lualatex
ENGINE ?= -xelatex  # Default engine to XeLaTeX

# Check if engine is valid
# $(MAKECMDGOALS) is empty for a bare `make`, which still builds the default `all`
# goal — treat that as a build invocation so ENGINE is validated there too.
ifneq ($(filter all pvc thesis taskbook proposal midterm forms graduate spine english, $(or $(MAKECMDGOALS),all)), )
    ifeq ($(filter $(ENGINES), $(ENGINE)), )
        $(info Error: Expected $$ENGINE in {$(ENGINES)}, Got "$(ENGINE)")
        $(info Setting default $$ENGINE to "-xelatex")
        override ENGINE = -xelatex
    endif
endif

# LaTeXmk options
LATEXMK_OPT = \
    -quiet \
    -file-line-error \
    -halt-on-error \
    -interaction=nonstopmode \
    -shell-escape \
    -synctex=1 \
    -recorder \
    -usepretex="\listfiles" \
    $(ENGINE)

# Preview continuous mode options
LATEXMK_OPT_PVC = $(LATEXMK_OPT) -pvc

###################
# OS Detection
###################

# Detect OS and set commands accordingly
ifdef SystemRoot
    # Windows
    RM = del /Q
    RMDIR = rmdir /S /Q
    MKDIR = mkdir
    OPEN = start
else
    # Unix-like systems (Linux, macOS)
    RM = rm -f
    RMDIR = rm -rf
    MKDIR = mkdir -p
    ifeq ($(shell uname),Darwin)
        # macOS
        OPEN = open
    else
        # Linux and others
        OPEN = xdg-open
    endif
endif

###################
# Targets
###################

.PHONY: all thesis pvc view wordcount clean cleanall help FORCE_MAKE forms taskbook proposal midterm graduate spine english fonts update check-latexmk check-texcount

# Legacy alias
thesis: all

# Default target
all: $(THESIS).pdf

# Force remake (pattern rule: also matches the forms, graduate.pdf and spine.pdf below)
%.pdf: %.tex FORCE_MAKE | check-latexmk
	@echo "Building $@ with $(ENGINE)..."
	@latexmk $(LATEXMK_OPT) $<

# Standalone administrative documents (task book / opening report / mid-term report)
taskbook: taskbook.pdf
proposal: proposal.pdf
midterm: midterm.pdf
forms: $(addsuffix .pdf,$(FORMS))

# Master's or doctoral thesis and its spine
graduate: graduate.pdf
spine: spine.pdf

# Thesis written in English
english: $(ENGLISH).pdf

# Preview continuous mode
pvc: $(THESIS).tex | check-latexmk
	@echo "Starting preview continuous mode..."
	@latexmk $(LATEXMK_OPT_PVC) $(THESIS)

# View PDF
view: $(THESIS).pdf
	@echo "Opening $(THESIS).pdf..."
	$(OPEN) $<

# Word count
count-text = texcount "$<" -inc -total $(1) | awk -v label='$(2)' '\
    /^(Words|Letters) in text:/ && NF >= 4 { print label "\t:", $$4; found = 1; exit } \
    END { if (!found) { print "Error: Could not determine word count." > "/dev/stderr"; exit 1 } }'

wordcount: $(THESIS).tex | check-texcount
	@echo "Counting words in $(THESIS).tex..."
	@if grep -q -e '^[^%]*\\documentclass\[[^%[]*english' -e '^[^%]*language *= *english' "$<"; then \
		$(call count-text,-char-only,英文字符数 (Latin characters)); \
	else \
		$(call count-text,-ch-only,纯中文字数 (Chinese characters)); \
	fi
	@$(call count-text,-chinese,总字数 (Total characters))

# Download a font set into fonts/, where the class loads it (FONTSET=windows|founder|adobe|fandol)
FONTSET ?= windows
fonts:
	@bash scripts/fetch-fonts.sh $(FONTSET) fonts

# Update the template's own files (scripts/template-files.txt) to the latest
# release, or to VERSION=vX.Y.Z; FORCE=1 also replaces the ones you changed.
# Both are read only from the command line: make also imports the environment,
# where a VERSION or FORCE set for something else must not choose or force an update.
cli = $(if $(filter command line,$(origin $(1))),$($(1)))
update:
	@bash scripts/update.sh $(if $(filter 1,$(call cli,FORCE)),--force) $(call cli,VERSION)

# Clean auxiliary files
clean: | check-latexmk
	@echo "Cleaning auxiliary files..."
	-@latexmk -c -bibtex -silent $(THESIS).tex 2> /dev/null
	-@for f in $(FORMS) $(GRADUATE) $(ENGLISH); do latexmk -c -bibtex -silent $$f.tex 2> /dev/null; done
	@echo "Clean complete."

# Clean all generated files
cleanall: | check-latexmk
	@echo "Cleaning all generated files..."
	-@latexmk -C -bibtex -silent $(THESIS).tex 2> /dev/null
	-@for f in $(FORMS) $(GRADUATE) $(ENGLISH); do latexmk -C -bibtex -silent $$f.tex 2> /dev/null; done
	@echo "Clean complete."

# Help target
help:
	@echo "Available targets:"
	@echo "  all       - Build PDF (default)"
	@echo "  pvc       - Preview continuously"
	@echo "  view      - Open PDF"
	@echo "  wordcount - Count words in Chinese and English"
	@echo "  clean     - Remove auxiliary files"
	@echo "  cleanall  - Remove all generated files"
	@echo "  taskbook  - Build taskbook.pdf (毕业设计（论文）任务书)"
	@echo "  proposal  - Build proposal.pdf (毕业设计（论文）开题报告)"
	@echo "  midterm   - Build midterm.pdf (毕业设计（论文）中期报告)"
	@echo "  forms     - Build taskbook.pdf, proposal.pdf, and midterm.pdf"
	@echo "  graduate  - Build graduate.pdf (硕士/博士学位论文, master's or doctoral thesis)"
	@echo "  spine     - Build spine.pdf (研究生学位论文书脊, the graduate thesis's spine)"
	@echo "  english   - Build main-en.pdf (英文论文, the thesis written in English)"
	@echo "  fonts     - Download the Word template's fonts into fonts/ (FONTSET=windows|founder|adobe|fandol)"
	@echo "  update    - Update the template's files to the latest release (VERSION=vX.Y.Z, FORCE=1)"
	@echo "  thesis    - Legacy alias for 'all'"
	@echo "  help      - Show this help message"
	@echo ""
	@echo "Available engines (use ENGINE=<option>):"
	@echo "  -xelatex (default)"
	@echo "  -lualatex"
	@echo ""
	@echo "Example usage:"
	@echo "  make"
	@echo "  make ENGINE=-lualatex"
	@echo "  make pvc"
	@echo "  make forms"

# Force remake
FORCE_MAKE:

check-latexmk check-texcount:
	@command -v $(@:check-%=%) >/dev/null || { echo "Error: $(@:check-%=%) not found in PATH" >&2; exit 1; }
