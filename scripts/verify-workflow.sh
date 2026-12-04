#!/usr/bin/env bash
# Uji satu mod penulisan dari awal dalam salinan bersih.
set -euo pipefail
MODE="${1:?usage: verify-workflow.sh latex|markdown-luatex|markdown-pandoc}"
case "$MODE" in latex|markdown-luatex|markdown-pandoc) ;; *) echo "FAIL: mod tidak dikenali '$MODE'"; exit 2 ;; esac

# Pra-penerbangan: alat yang benar-benar digunakan oleh mod ini
for tool in python3 pdftotext; do
  command -v "$tool" > /dev/null 2>&1 || { echo "FAIL: '$tool' tidak dijumpai"; exit 1; }
done
ENGINE=pdflatex
EXTRA=()
if [ "$MODE" = markdown-luatex ]; then ENGINE=lualatex; EXTRA=(-shell-escape); fi
command -v "$ENGINE" > /dev/null 2>&1 || { echo "FAIL: enjin '$ENGINE' tidak dijumpai"; exit 1; }
if [ "$MODE" = markdown-pandoc ]; then
  for tool in make pandoc; do
    command -v "$tool" > /dev/null 2>&1 || { echo "FAIL: '$tool' tidak dijumpai (diperlukan mod markdown-pandoc)"; exit 1; }
  done
fi

SRC="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -R "$SRC/." "$WORK/report"
cd "$WORK/report"
rm -rf gen _markdown_main
rm -f main.aux main.bbl main.blg main.out main.fls main.fdb_latexmk \
      main.toc main.lof main.lot main.pdf main.sym main.abbr main.app main.log

# Tukar mod pada baris AKTIF sahaja (bukan yang dikomen). Gagal jika tiada baris aktif.
python3 - "$MODE" <<'PY' || { echo "FAIL: tidak dapat set mod dalam main.tex (perlu baris aktif: \\umpWorkflow{latex|markdown-luatex|markdown-pandoc})"; exit 1; }
import re, sys
mode = sys.argv[1]
pat = re.compile(r'^(\s*)\\umpWorkflow\{[a-z-]+\}')
lines = open('main.tex', encoding='utf-8').read().splitlines(keepends=True)
out, found = [], False
for line in lines:
    if not line.lstrip().startswith('%'):
        m = pat.match(line)
        if m:
            line = m.group(1) + '\\umpWorkflow{' + mode + '}' + line[m.end():]
            found = True
    out.append(line)
open('main.tex', 'w', encoding='utf-8').writelines(out)
sys.exit(0 if found else 1)
PY

if [ "$MODE" = markdown-pandoc ]; then
  make md > /dev/null || { echo "FAIL: make md gagal"; exit 1; }
fi

for pass in 1 2 3; do
  $ENGINE ${EXTRA[@]+"${EXTRA[@]}"} -interaction=nonstopmode main.tex > /dev/null \
    || { echo "FAIL: $MODE tidak compile (pass $pass)"; exit 1; }
done
bibtex main > /dev/null 2>&1 || true
for pass in 4 5; do
  $ENGINE ${EXTRA[@]+"${EXTRA[@]}"} -interaction=nonstopmode main.tex > /dev/null \
    || { echo "FAIL: $MODE tidak compile (pass $pass)"; exit 1; }
done

# Bukti khusus mod: log LaTeX mesti menunjukkan fail sumber yang betul telah dibaca.
# Ini membuktikan suis benar-benar mengubah laluan, bukan sekadar berjaya compile.
[ -f main.log ] || { echo "FAIL: main.log tidak dijana"; exit 1; }
case "$MODE" in
  markdown-pandoc) grep -qF '(./gen/'             main.log || { echo "FAIL: mod markdown-pandoc tidak membaca gen/ (suis tidak berkesan)"; exit 1; } ;;
  latex)    grep -qF '(./tex/'             main.log || { echo "FAIL: mod latex tidak membaca tex/ (suis tidak berkesan)"; exit 1; } ;;
  markdown-luatex) grep -qF '_markdown_main/'     main.log || { echo "FAIL: mod markdown-luatex tidak membaca md/ melalui pakej markdown"; exit 1; } ;;
esac
case "$MODE" in
  markdown-pandoc) [ -f gen/introduction.tex ] || { echo "FAIL: markdown-pandoc tidak menjana gen/introduction.tex"; exit 1; } ;;
  latex)    if [ -d gen ] || [ -d _markdown_main ]; then
              echo "FAIL: mod latex menggunakan laluan mod lain"; exit 1
            fi ;;
  markdown-luatex) [ -d _markdown_main ] || { echo "FAIL: pakej markdown tidak dijalankan"; exit 1; } ;;
esac

[ -f main.pdf ] || { echo "FAIL: main.pdf tidak dijana"; exit 1; }
TEXT="$(pdftotext -layout main.pdf -)" || { echo "FAIL: pdftotext gagal"; exit 1; }
for marker in "DEDICATION" "ACKNOWLEDGEMENTS" "ABSTRAK" "ABSTRACT" "CHAPTER 1" "CHAPTER 2" "CHAPTER 3"; do
  case "$TEXT" in
    *"$marker"*) ;;
    *) echo "FAIL: $MODE kehilangan '$marker'"; exit 1 ;;
  esac
done
echo "PASS: $MODE"
