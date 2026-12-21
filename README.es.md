# Personal Academic Curriculum Vitae

[English](README.md) | **Español**

CV académico en LaTeX (moderncv + multibib), en español e inglés, generado desde
una sola fuente. Produce ocho PDF:

| Documento              | Fuente              | Contenido                                          |
|------------------------|---------------------|----------------------------------------------------|
| `cv_es`, `cv_en`       | `CV.tex`            | CV completo                                        |
| `shortCV_es`, `shortCV_en` | `CV.tex`            | CV corto (publicaciones seleccionadas, menos apartados) |
| `pub_es`, `pub_en`     | `publicaciones.tex` | revisiones, métricas y lista de publicaciones      |
| `tesis_es`, `tesis_en` | `tesis.tex`         | tesis supervisadas                                 |

El idioma y la versión corta se deducen del nombre del documento: los que
terminan en `_es` salen en español y los que empiezan con `shortCV` en versión
corta.

## Requisitos

- TeX Live con LuaLaTeX y BibTeX (probado con TeX Live 2025).
- Paquetes: moderncv (estilo `casual`), babel (español e inglés), natbib,
  multibib, etaremune, academicons, fontawesome5 (lo carga moderncv),
  booktabs, needspace, microtype, geometry, footmisc, etoolbox, xstring.
- Bash, para `compile.sh` y `git.sh`.

## Compilar

```bash
./compile.sh                 # todos los documentos, en paralelo
./compile.sh cv_es pub_en    # solo los indicados
./compile.sh -s              # en serie (si hay poca memoria)
./compile.sh clean           # borra build/
```

Cada documento se compila en `build/<documento>/` (lualatex → bibtex →
lualatex, con pasadas extra si hacen falta) y el PDF final se copia a esta
carpeta. Al terminar se muestra el número de páginas y, si los hay, los avisos
de BibTeX.

Los estilos `english.bst` y `spanish.bst` no se editan directamente:
`compile.sh` los genera en `build/bst/` desde la carpeta `bst/`. Por eso hay que
compilar con `compile.sh`. Si se usa un editor (TeXstudio, Overleaf, …), antes
hay que correr `./compile.sh` una vez y apuntar BibTeX a `build/bst/`.

`./git.sh` hace commit de los fuentes con el mensaje "Updated <mes>, <año>" (se puede cambiar) y pregunta si
subirlos a GitHub. Los PDF no se versionan.

## Archivos

| Archivo                | Contenido                                                     |
|------------------------|---------------------------------------------------------------|
| `preamble.tex`         | preámbulo común: paquetes, datos personales, enlaces y macros |
| `CV.tex`               | contenido del CV                                              |
| `supervision.tex`      | resumen de tesis supervisadas                                 |
| `reviews.tex`          | revisiones para revistas, conferencias y proyectos            |
| `metrics.tex`          | tabla de métricas; lee `citations.txt`                        |
| `papers.tex`           | listas de publicaciones                                       |
| `publicaciones*.bib`   | publicaciones: `Sometido`, `Revista`, `Libro`, `Proceeding`, `Conferencia` |
| `supervisor*.bib`      | tesis terminadas: `Pregrado`, `Master`, `Doctorado`           |
| `citations.txt`        | métricas exportadas (ver más abajo)                           |
| `bst/cv.bst.in`        | estilo bibliográfico común                                    |
| `img/udec.png`         | escudo de la Universidad de Concepción (blanco y negro), ícono del perfil UdeC |
| `bst/english.lang`, `bst/spanish.lang` | textos de cada idioma: palabras del estilo, meses, ciudades, programas, títulos de tesis y revistas |

## Macros principales

| Macro                    | Uso                                                            |
|--------------------------|----------------------------------------------------------------|
| `\tr{español}{English}`  | texto según el idioma del documento                            |
| `\short{corto}{largo}`   | texto según si es la versión corta o la completa               |
| `\myurl{url}`            | enlace que muestra la propia URL                               |
| `\myurls{url}{texto}`    | enlace con texto                                               |
| `\profile{ícono}{url}{texto}` | ícono más texto enlazado, como en "Perfiles académicos" (url vacía: texto sin enlace) |
| `\monthyear`             | mes y año actuales, en el idioma del documento                 |
| `\review{tipo}{n}{url}{nombre}` | una revisión; ver `reviews.tex`                         |
| `\metric{fuente.dato}`   | un valor de `citations.txt`, p. ej. `\metric{google.citations}` (fuentes: `google`, `wos`, `scopus`, `researchgate`; datos: `articles`, `articles5`, `citations`, `hindex`) |
| `\pdfmeta{título}`       | título de las propiedades del PDF (publicaciones y tesis)      |

Los datos de contacto y los enlaces a perfiles (`\urlScholar`, `\urlOrcid`, …)
y los identificadores que se muestran en "Perfiles académicos" (`\idOrcid`,
`\idScopus`, `\idResearcherID`, `\idLinkedin`, `\idGithub`) están en `preamble.tex`. Ahí también está el cargo actual (`\cargo`,
`\cargodesde`, `\departamento`, `\universidad`, `\oficina`), que se usa en
"Información de contacto" y en "Posición actual": al cambiar de cargo basta con
editarlo ahí y agregar el cargo anterior a "Posiciones pasadas".

## Tareas habituales

### Agregar una publicación

1. Agregarla al `.bib` que corresponda. Las listas se imprimen en el orden del
   archivo y se numeran de forma descendente, así que lo más nuevo va al final.
2. La clave debe ser única entre **todos** los `.bib`. Convención:
   `Contreras<año><letra>` para revistas, `Contreras<año>C<letra>` para
   conferencias y proceedings, y `Contreras<año>S<letra>` para sometidos.
3. Escribir el nombre como `C. Contreras-Bolton`, sin `\bf`. El estilo pone en
   negrita el nombre y el año de las publicaciones propias.
4. En revistas indexadas, agregar el cuartil y el factor de impacto:
   `wos = {Q1, IF: 7.2}`. Se imprime como "Indexed in WoS, Q1, IF: 7.2".
5. En proceedings, `note = isi` o `note = scopus` agrega el enlace de indexación.

```bibtex
@article{Contreras26c,
  author  = {A. Autor and C. Contreras-Bolton and B. Autor},
  title   = {Título del artículo},
  journal = ejor,
  year    = {2026},
  volume  = {330},
  number  = {1},
  pages   = {1--15},
  doi     = {10.1016/j.ejor.2026.01.001},
  wos     = {Q1, IF: 6.0}
}
```

### Agregar una revista con enlace

El campo `journal` puede ser un texto o una macro con enlace (`ejor`, `eswa`,
`cor`, …). Para crear una macro nueva, agregarla en **los dos** archivos
`bst/english.lang` y `bst/spanish.lang`:

```
MACRO {ejor} {"\myurls{https://www.sciencedirect.com/journal/european-journal-of-operational-research}{European Journal of Operational Research}"}
```

### Pasar un artículo de sometido a publicado

Mover la entrada de `publicacionesSometido.bib` a `publicacionesRevista.bib`:

- quitar `note = submitted`;
- agregar volumen, páginas y DOI;
- cambiar la `S` de la clave.

En `publicacionesSometido.bib` las entradas se ocultan comentándolas (`%article{...`).

### Agregar una tesis terminada

En `supervisorPregrado.bib` (`@misc`) o `supervisorMaster.bib`
(`@mastersthesis`). El título es una macro (`BSC37`, `MSC10`, …) que hay que
definir en los dos `.lang` con el título traducido. Lo mismo vale para el
programa (`ICI-UDEC`, `MII-UDEC`, …) y el cotutor (`coAdvisorJO`, …), que va en
`address`.

```bibtex
@misc{tesis37,
  author       = {\myurls{https://www.linkedin.com/in/...}{Nombre Apellido}},
  title        = BSC37,
  howpublished = ICI-UDEC,
  address      = coAdvisorJO,
  year         = 2026,
  note         = {link: \myurls{https://...}{repositorio.personal}},
}
```

Los totales de tesis terminadas se cuentan solos desde los `.bib`.

### Actualizar datos que se mantienen a mano

- **Revisiones** (`reviews.tex`): una línea por revista o evento,
  `\review{journal|conference|project}{n.º}{url}{nombre}`. El total y la lista
  ordenada se calculan solos, y las líneas con 0 se omiten.
- **Métricas** (`citations.txt`): 16 números, uno por línea, en este orden:
  Google Scholar, WoS, Scopus y ResearchGate, y para cada fuente: artículos,
  artículos en los últimos 5 años, citas e índice h. Si falta un número o hay
  uno que no es numérico, LaTeX avisa y muestra `??`.
- **Tesis en curso y comisiones** (`supervision.tex`): `\PTp`, `\MTp`, `\DTp`
  (en curso) y `\MTr`, `\TMr`, `\TDr` (revisadas como comisión).

### Elegir las publicaciones seleccionadas del CV corto

Los CV cortos muestran una selección de artículos en vez de todas las
publicaciones. Las claves se editan en `\selectedkeys`, al inicio de `CV.tex`,
**de la más antigua a la más reciente**: se imprimen al revés, con la más
reciente arriba, igual que en el CV completo. El título muestra la cantidad
("10 de 26 artículos en revistas") automáticamente.

### Agregar o cambiar texto del CV

Todo texto visible va dentro de `\tr{…}{…}` para que salga en los dos idiomas.
Lo que no debe aparecer en el CV corto va en el segundo argumento de
`\short{}{…}`.

## Solución de problemas

- **`ERROR <documento> (LaTeX)`**: `compile.sh` muestra las primeras líneas del
  error. El registro completo está en `build/<documento>/<documento>.log`.
- **Avisos de BibTeX**: están en `build/<documento>/*.bibtex.log`. Suelen ser
  un campo obligatorio faltante o una macro no definida en los `.lang`.
- **Referencia con `??` o ausente**: revisar que la clave no esté repetida en
  otro `.bib` y que la macro usada (`journal = xyz`) exista en los dos `.lang`.
- **Resultados raros después de cambiar mucho**: `./compile.sh clean` y
  compilar de nuevo.

## Licencia

LaTeX Project Public License 1.3c (ver la cabecera de los `.tex`).
