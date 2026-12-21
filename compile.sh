#!/bin/bash
#
# Carlos Contreras Bolton
# Script para latex CV
#
# Uso:
#   ./compile.sh                 compila todos los documentos (en paralelo)
#   ./compile.sh cv_en cv_es     compila solo los indicados
#   ./compile.sh -s ...          compila en serie (útil si hay poca memoria)
#   ./compile.sh clean           borra la carpeta build/
#
# Cada documento se compila en su propia carpeta build/<documento>/, porque los
# .aux de multibib (Revista.aux, Master.aux, ...) no llevan el nombre del documento
# y chocarían entre sí. Así se pueden compilar en paralelo sin ensuciar esta carpeta.
# Los PDF finales se copian aquí; los registros quedan en build/<documento>/.
#
# Los estilos english.bst y spanish.bst se generan en build/bst/ a partir de
# bst/cv.bst.in (común) y bst/<idioma>.lang (textos traducidos). Edita esos archivos.

cd "$(dirname "$0")" || exit 1
SRC=$(pwd)
BUILD="$SRC/build"

PUBS="Sometido Revista Libro Proceeding Conferencia"
TESIS="Pregrado Master Doctorado"

# documento -> archivo .tex y bibliografías que usa
declare -A TEX=(  [cv_en]=CV.tex [shortCV_en]=CV.tex [cv_es]=CV.tex [shortCV_es]=CV.tex
                  [pub_en]=publicaciones.tex [pub_es]=publicaciones.tex
                  [tesis_en]=tesis.tex [tesis_es]=tesis.tex )
declare -A BIBS=( [cv_en]=$PUBS [shortCV_en]=Seleccionadas [cv_es]=$PUBS [shortCV_es]=Seleccionadas
                  [pub_en]=$PUBS [pub_es]=$PUBS
                  [tesis_en]=$TESIS [tesis_es]=$TESIS )
ALL="cv_en shortCV_en cv_es shortCV_es pub_en pub_es tesis_en tesis_es"

# gen_bst: arma build/bst/<idioma>.bst reemplazando la línea %%IDIOMA%% de la plantilla
gen_bst() {
    local lang
    mkdir -p "$BUILD/bst"
    for lang in english spanish; do
        sed -e "/^%%IDIOMA%%$/{r bst/$lang.lang" -e 'd}' bst/cv.bst.in > "$BUILD/bst/$lang.bst"
    done
}

# lualatex <documento>: compila en build/<documento>/ y devuelve error si LaTeX falla.
# Se ejecuta dentro de esa carpeta (y no con -output-directory) porque, ante un error
# fatal, LuaTeX con -output-directory borra el PDF anterior de esta carpeta.
run_latex() {
    ( cd "$BUILD/$1" && TEXINPUTS="$SRC:" lualatex -interaction=nonstopmode \
          -halt-on-error -jobname="$1" "$SRC/${TEX[$1]}" > /dev/null )
}

# build <documento>: lualatex -> bibtex -> lualatex (repite si LaTeX pide otra pasada)
build() {
    local job=$1 dir="$BUILD/$1" b pass
    mkdir -p "$dir"
    run_latex "$job" || { fail "$job" "LaTeX"; return 1; }
    for b in ${BIBS[$job]}; do
        # solo si la bibliografía se imprime (el .aux contiene \bibdata)
        grep -q '\\bibdata' "$dir/$b.aux" 2>/dev/null || continue
        ( cd "$dir" && BIBINPUTS="$SRC:" BSTINPUTS="$BUILD/bst:$SRC:" bibtex "$b" > "$b.bibtex.log" 2>&1 )
    done
    for pass in 1 2 3; do
        run_latex "$job" || { fail "$job" "LaTeX"; return 1; }
        grep -q 'Rerun to get' "$dir/$job.log" || break
    done
    cp "$dir/$job.pdf" "$SRC/"
    local warn
    warn=$(cat "$dir"/*.bibtex.log 2>/dev/null | grep -c "^You can't\|^Warning--")
    printf '  ok  %-11s %3s páginas%s\n' "$job" \
        "$(grep -oP 'Output written on .*\(\K[0-9]+' "$dir/$job.log")" \
        "$([[ $warn -gt 0 ]] && echo ", $warn avisos de bibtex (build/$job/*.bibtex.log)")"
}

fail() {
    echo "  ERROR $1 ($2), ver build/$1/$1.log:"
    grep -A3 '^! ' "$BUILD/$1/$1.log" | sed 's/^/      /' | head -8
}

# --- argumentos ---
PARALLEL=1
JOBS=()
for arg in "$@"; do
    case $arg in
        clean) rm -rf "$BUILD"; echo "build/ eliminado"; exit 0 ;;
        -s)    PARALLEL=0 ;;
        *)     [[ -n ${TEX[$arg]} ]] || { echo "Documento desconocido: $arg (opciones: $ALL)"; exit 1; }
               JOBS+=("$arg") ;;
    esac
done
[[ ${#JOBS[@]} -eq 0 ]] && read -ra JOBS <<< "$ALL"

# --- compilación ---
start=$SECONDS
gen_bst
status=0
if [[ $PARALLEL -eq 1 ]]; then
    pids=()
    for job in "${JOBS[@]}"; do build "$job" & pids+=($!); done
    for pid in "${pids[@]}"; do wait "$pid" || status=1; done
else
    for job in "${JOBS[@]}"; do build "$job" || status=1; done
fi
echo "Listo en $((SECONDS - start)) s."
exit $status
