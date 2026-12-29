PDFLATEX ?= pdflatex
BIBTEX ?= bibtex

.PHONY: all clean
all: main.pdf extended-results.pdf

main.pdf: main.tex references.bib $(wildcard sections/*.tex) $(wildcard appendices/*.tex) figures/tradeoff.pdf
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error main.tex
	$(BIBTEX) main
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error main.tex
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error main.tex

extended-results.pdf: extended-results.tex references.bib
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error extended-results.tex
	$(BIBTEX) extended-results
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error extended-results.tex
	$(PDFLATEX) -interaction=nonstopmode -halt-on-error extended-results.tex

clean:
	rm -f main.aux main.bbl main.blg main.log main.out main.toc extended-results.aux extended-results.bbl extended-results.blg extended-results.log extended-results.out
