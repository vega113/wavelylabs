#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "$*" >&2
  exit 1
}

require_text() {
  grep -Fq "$2" "$1" || fail "$1 is missing $2"
}

for page in index.html about.html privacy.html terms.html; do
  require_text "$page" 'class="site-header"'
  require_text "$page" 'class="site-nav"'
  require_text "$page" 'src="assets/wavelylabs-logo.webp"'
  require_text "$page" 'https://www.linkedin.com/in/yuri-zelikov-8aa9167/'
  require_text "$page" 'mailto:hello@wavelylabs.com'
  require_text "$page" 'href="/privacy"'
  require_text "$page" 'href="/terms"'
  require_text "$page" 'href="styles.css?'
  header=$(sed -n '/<header/,/<\/header>/p' "$page")
  [[ "$header" == *'href="https://x.com/vega113t"'* ]] || fail "$page is missing Yuri’s X profile in the header"
  grep -Eq '<a href="/about"[^>]*>About</a>' <<< "$header" || fail "$page is missing About in the header"
  [[ "$header" != *'#projects'* ]] || fail "$page still links to Projects in the header"
  if grep -Eiq 'SlidesLab|Tube2Web|Keldura|Threadfold|KindChat|Emosig' <<< "$header"; then
    fail "$page lists individual projects in the header"
  fi
done

require_text index.html '<h1>WavelyLabs</h1>'
require_text index.html 'Yuri Zelikov'
if grep -Eiq 'Tel([[:space:]]|&nbsp;|-)+Aviv' index.html about.html; then
  fail "Keep location details on the legal pages only"
fi
require_text index.html 'id="projects"'
require_text index.html 'id="products"'
require_text index.html '<summary>Earlier projects</summary>'
require_text index.html 'id="archive"'
[[ "$(grep -c 'class="card"' index.html)" == 2 ]] || fail "Expected two current projects"

for product in keldura threadfold; do
  require_text index.html "class=\"card\" href=\"https://$product.ai/\""
  require_text about.html "href=\"https://$product.ai/\""
done
require_text index.html 'src="assets/keldura.svg"'
require_text index.html 'src="assets/threadfold-x-header-1500x500.png"'
require_text index.html 'alt="Threadfold"'
if grep -Eq 'glass\.webp|copper\.webp|threadfold\.svg' index.html styles.css; then
  fail "Obsolete project illustration or Threadfold tile found"
fi

archive=$(sed -n '/<details>/,/<\/details>/p' index.html)
for item in SlidesLab Tube2Web KindChat Emosig https://slideslab.ai/ https://tube2web.ai/; do
  [[ "$archive" == *"$item"* ]] || fail "Missing earlier project or link: $item"
done
if sed '/<details>/,/<\/details>/d' index.html | grep -Ei 'SlidesLab|Tube2Web|KindChat|Emosig'; then
  fail "Earlier projects must stay in the collapsed archive"
fi
if grep -Ei 'billing|pricing|public beta|checkout|lightbox|product examples|wavelylabs-header' index.html about.html; then
  fail "Obsolete launch or gallery content found"
fi

require_text about.html 'About WavelyLabs'
require_text about.html 'href="https://x.com/vega113t">Yuri on X</a>'
require_text about.html 'https://x.com/wavelylabs'
require_text about.html 'https://www.linkedin.com/company/wavelylabs/'
require_text about.html 'href="/#archive"'
require_text privacy.html 'Data We Collect'
require_text terms.html 'Limitation of Liability'
for page in privacy.html terms.html; do
  require_text "$page" 'Last updated: February 12, 2026'
  require_text "$page" 'SlidesLab, Tube2Web, and Keldura'
done

for asset in wavelylabs-logo.webp inter.woff2 Inter-OFL.txt keldura.svg threadfold-x-header-1500x500.png; do
  [[ -s "assets/$asset" ]] || fail "Missing asset: $asset"
done
require_text styles.css 'assets/inter.woff2'
echo "site content checks passed"
