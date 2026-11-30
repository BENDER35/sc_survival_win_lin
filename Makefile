VERSION := 1.0.0
ZIP := sc_survival_win_lin_v$(VERSION).zip

.PHONY: all test lint zip clean

all: test

test:
	bash tests/test_linux.sh
	pwsh -NoProfile -File tests/test_windows.ps1

lint:
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck install_survival.sh scripts/mirror.sh tests/test_linux.sh; \
	else \
		echo "shellcheck no está instalado; se omite el análisis estático"; \
	fi

zip:
	rm -f "$(ZIP)"
	zip -r -q "$(ZIP)" \
		install_survival.sh install_survival.ps1 \
		README.md README_EN.md README_AST.md \
		GUIA_DIDACTICA.md GUIA_DIDACTICA_EN.md GUIA_DIDACTICA_AST.md \
		RELEASE_NOTES.md LICENSE Makefile \
		scripts tests .github .gitlab-ci.yml .gitignore
	@echo "Creado $(ZIP)"

clean:
	rm -f "$(ZIP)" *.log
