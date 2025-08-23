#!/usr/bin/env bash

set -o errexit

# Directory where this script is located
SCRIPT_DIR="$(readlink -f "$(dirname "$0")")"

# Takes the first command-line parameter and uses it as a title for a newly generated post
# (the newly generated post is created inside _post/ directory).

DATE="$(date +'%Y-%m-%d')"
readonly DATE
TIME="$(date +"%H:%M:%S %z")"
readonly TIME

read -r INPUT
readonly ASCII_TITLE="$(iconv -f utf-8 -t ascii//translit <<<"$INPUT" | tr -d ',.?' | tr '[:space:]' '-'  | tr '[:upper:]' '[:lower:]')"
readonly FILE_NAME="_posts/${DATE}-${ASCII_TITLE}.md"

if [ -e "$FILE_NAME" ]; then
  echo "[ERROR]: File already exists: $FILE_NAME"
  exit 1
fi

echo "[INFO]: Creating new post: $FILE_NAME"

cat - <<EOF > "$FILE_NAME"
---
layout: post
title:  $INPUT
date:   $DATE $TIME
categories: []
comments: true
---

Here is the content.

<!-- more -->

The rest of the content.
EOF
