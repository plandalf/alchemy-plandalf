#!/bin/sh
set -eu
cd "$(dirname "$0")"
. .sandbox/env
root=$PWD
app=$BASE/school
file=$root/dist/alchemy-plandalf-1.0.0.gem
ruby -S gem build alchemy-plandalf.gemspec --output "$file"
ruby -rrubygems/package -e 'files=Gem::Package.new(ARGV.first).spec.files; puts files; abort if files.any? { |f| f.match?(%r{^/|\.\./|sandbox|STORE}) || File.binread(f).match?(%r{/Users/|/private/tmp/}) }' "$file"
trap './sandbox.sh stop' EXIT
for phase in remove install reinstall uninstall restore; do
 case "$phase" in
 remove|uninstall)
  sed -i '' '/^gem "alchemy-plandalf"/d' "$app/Gemfile"
  (cd "$app" && ruby -S bundle install --local)
  ruby -S gem uninstall alchemy-plandalf --version 1.0.0 --ignore-dependencies --executables;;
 *)
  ruby -S gem install --local --no-document "$file"
  grep -q '^gem "alchemy-plandalf"' "$app/Gemfile" || echo 'gem "alchemy-plandalf"' >>"$app/Gemfile"
  (cd "$app" && ruby -S bundle install --local && ruby bin/rails g alchemy_plandalf:install && ruby bin/rails runner ../../test.rb)
  test "$(grep -c 'AlchemyPlandalf.script' "$app/app/views/layouts/application.html.erb")" = 1;;
 esac
 (cd "$app" && ruby bin/rails tmp:cache:clear)
 ./sandbox.sh start
 for page in buy inline timer plain; do
  out=$BASE/$phase-$page.html
  curl -fsS -D "$BASE/$phase-$page.headers" "http://127.0.0.1:19044/$page" >"$out"
  grep -q 'Aperture School' "$out"
  grep -q '249' "$out"
  if test "$phase" = remove || test "$phase" = uninstall || test "$page" = plain; then
    if grep -Eq 'data-plandalf-|plandalf-sdk.js|Routing Error' "$out"; then exit 1; fi
  else
    test "$(grep -o 'plandalf-sdk.js' "$out" |wc -l)" -eq 1
    grep -q 'webflow-review-studio.plandalf.dev/js/plandalf-sdk.js' "$out"
    grep -qi 'https://hooks.stripe.com' "$BASE/$phase-$page.headers"
    case $page in
      buy) grep -q 'data-plandalf-present="photography-course-bundle-ZJqYbR5lP36"' "$out";;
      inline) grep -q 'data-plandalf-mount="photography-course-bundle-ZJqYbR5lP36"' "$out";;
      timer) grep -q 'data-plandalf-promo="spring"' "$out";;
    esac
    if test "$page" != timer; then grep -q 'data-plandalf-mode="test"' "$out"; fi
  fi
 done
 echo "$phase passed"
 ./sandbox.sh stop
done
