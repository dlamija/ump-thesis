#---------------------------------------------------------#
#  Makefile — Markdown (Pandoc) -> LaTeX -> PDF            #
#                                                          #
#    make md    tukar md/*.md  ->  gen/*.tex (mod pandoc sahaja)
#    make pdf   compile main.tex -> main.pdf (ikut mod \umpWorkflow)
#    make clean buang fail sementara                       #
#                                                          #
#  Mod dibaca daripada baris aktif \umpWorkflow{...} dalam  #
#  main.tex (komen % diabaikan). Hanya mod pandoc bergantung #
#  pada pandoc; mod latex/markdown tidak memerlukannya.      #
#---------------------------------------------------------#

PANDOC   ?= pandoc
MAIN     := main
MD_DIR   := md
GEN_DIR  := gen

MD_FILES := $(wildcard $(MD_DIR)/*.md)
GEN_TEX  := $(patsubst $(MD_DIR)/%.md,$(GEN_DIR)/%.tex,$(MD_FILES))

# Mod penulisan daripada baris AKTIF dalam main.tex (buang komen dahulu).
WF := $(shell sed 's/%.*//' $(MAIN).tex 2>/dev/null | \
        grep -oE '\\umpWorkflow\{[a-z]+\}' | head -1 | \
        sed 's/.*{\(.*\)}/\1/')
# Hanya mod pandoc perlukan penjanaan gen/ (dan pandoc itu sendiri).
PDF_DEPS :=
ifeq ($(WF),pandoc)
PDF_DEPS := md
endif

# --top-level-division=chapter : '#' jadi \chapter{...}
# --natbib                     : [@key] jadi \citep{key}
# Highlighting: '--syntax-highlighting' hanya wujud dalam pandoc yang lebih
# baharu; pandoc 3.1.11 menolaknya (Unknown option). Kesan sekali sahaja.
PANDOC_HL := $(shell $(PANDOC) --help 2>/dev/null | grep -q -- '--syntax-highlighting' && echo --syntax-highlighting=none || echo --no-highlight)

PANDOC_FLAGS := -f markdown -t latex \
                --top-level-division=chapter \
                --natbib \
                $(PANDOC_HL)

.PHONY: all check md pdf clean distclean

all: pdf

# Setiap .md -> .tex (hanya bila .md lebih baru)
$(GEN_DIR)/%.tex: $(MD_DIR)/%.md | $(GEN_DIR)
	$(PANDOC) $(PANDOC_FLAGS) -o $@ $<

$(GEN_DIR):
	mkdir -p $(GEN_DIR)

# Gagal awal kalau pandoc tiada. Tanpa ini, `make md` pada mesin tanpa
# pandoc hanya cetak "Nothing to be done" bila gen/ sudah wujud (diam).
check:
	@command -v $(PANDOC) >/dev/null 2>&1 || \
	  { echo "FAIL: $(PANDOC) tidak dijumpai -- mod pandoc perlukan pandoc dalam PATH"; exit 1; }

md: check $(GEN_TEX)

pdf: $(PDF_DEPS)
	latexmk -pdf -interaction=nonstopmode $(MAIN).tex

# -c (huruf kecil): buang fail bantu Sahaja, PDF kekal.
# JANGAN guna -C: ia memadam SEMUA *.pdf dalam folder, termasuk
# Panduan-Format-PSM-UMP.pdf.
clean:
	latexmk -c $(MAIN).tex 2>/dev/null || true

distclean: clean
	rm -rf $(GEN_DIR)
