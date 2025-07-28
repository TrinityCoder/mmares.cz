#!/bin/bash

set -o errexit

# Takes the first command-line parameter and uses it as a title for a newly generated post
# (the newly generated post is created inside _post/ directory).

DATE="$(date +'%Y-%m-%d')"
readonly DATE

read -r INPUT
readonly ASCII_TITLE="$(iconv -f utf-8 -t ascii//translit <<<"$INPUT" | tr -d ',.?' | tr '[:space:]' '-'  | tr '[:upper:]' '[:lower:]')"
readonly FILE_NAME="_posts/${DATE}-${ASCII_TITLE}.md"

touch "$FILE_NAME"

cat - <<EOF > "$FILE_NAME"
---
layout: post
title:  $INPUT
date:   $DATE $(date +"%H:%M:%S %z")
categories: []
comments: true
---

Here is the content.
EOF
