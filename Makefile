# Scrape -> Markdown -> PDF pipeline
#
#   make            build everything
#   make medium     build only the Medium article
#   make substack   build only the Substack article
#   make clean      remove generated files (keeps sources)

QUARTO   := quarto
SRC_DIR  := src
PROC_DIR := processed_files
OUT_DIR  := output

ARTICLES := medium substack

medium_QMD := $(SRC_DIR)/scrape_medium_article.qmd
medium_MD  := $(PROC_DIR)/data_science_consulting_projects.md
medium_PDF := $(OUT_DIR)/data_science_consulting_projects.pdf

substack_QMD := $(SRC_DIR)/scrape_substack_article.qmd
substack_MD  := $(PROC_DIR)/how_i_left_facebook_data_consulting.md
substack_PDF := $(OUT_DIR)/how_i_left_facebook_data_consulting.pdf

.PHONY: all clean $(ARTICLES)
.SECONDEXPANSION:

all: $(ARTICLES)

$(ARTICLES): %: $$($$*_PDF)

# Render each notebook: scrapes the article, writes its Markdown into
# processed_files/ as a side effect (see the `save-output` chunk in each
# .qmd), and renders the notebook's own HTML into processed_files/ too.
define SCRAPE_RULE
$($(1)_MD): $($(1)_QMD)
	$(QUARTO) render $$< --output-dir ../$(PROC_DIR)
endef

# quarto ignores --output-dir when rendering a bare .md to PDF, so render
# next to the source and move the result into place.
define PDF_RULE
$($(1)_PDF): $($(1)_MD)
	$(QUARTO) render $$< --to pdf
	mv $(PROC_DIR)/$$(notdir $$@) $$@
endef

$(foreach a,$(ARTICLES),$(eval $(call SCRAPE_RULE,$(a))))
$(foreach a,$(ARTICLES),$(eval $(call PDF_RULE,$(a))))

clean:
	rm -rf $(PROC_DIR)/*.html $(PROC_DIR)/*_files $(PROC_DIR)/*.md $(OUT_DIR)/*.pdf
	rm -rf $(SRC_DIR)/.quarto $(PROC_DIR)/.quarto
	rm -f $(SRC_DIR)/*.knit.md
