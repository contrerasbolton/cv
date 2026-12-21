#!/bin/bash
#
# Carlos Contreras Bolton
# Script para git para CV

cd "$(dirname "$0")" || exit 1

# Mes en inglés independiente del idioma del sistema (evita el error de bash con "08" y "09")
tag1="Updated $(LC_ALL=C date +'%b, %Y')"

git add ./*.tex ./*.bib bst/ img/ compile.sh git.sh citations.txt .gitignore README.md README.es.md
git status
echo
echo "Is this tag for the commit correct?: $tag1"
read -r -p "sure? y/n: " response
while [[ "$response" == "n" ]]; do
    read -r -p "Insert tag for the commit: " tag1
    echo "git commit -m \"$tag1\""
    read -r -p "sure? y/n: " response
done
git commit -m "$tag1" || exit 1

read -r -p "do push? y/n: " response
if [[ "$response" == "y" ]]; then
    echo "git push -u origin master"
    git push -u origin master
else
    echo "Push skipped."
fi
