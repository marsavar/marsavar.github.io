#!/usr/bin/env sh
# Usage: ./deploy.sh            build, split and upload
#        ./deploy.sh --no-upload  build and split into out/ only

set -e

HOME_URL="https://www.mariosavarese.com"
BLOG_URL="https://blog.mariosavarese.com"
REMOTE_HOST="marsavar"

zola build

rm -rf out
mkdir -p out/blog
mv public/blog/* out/blog/
mv public/tags out/blog/tags
rmdir public/blog
cp -R public/style.css public/fog32x32.png public/images public/404.html out/blog/
mv public out/home

# Top-level home pages ship as name.html (served at /name, as with the old Astro
# build), so the server must try $uri.html.
for dir in out/home/*/; do
  [ -f "${dir}index.html" ] || continue
  page="${dir%/}"
  mv "$page/index.html" "$page.html"
  rmdir "$page"
  find out -type f \( -name '*.html' -o -name '*.xml' \) -exec perl -pi -e "s|\Q$HOME_URL/${page#out/home/}/\E|$HOME_URL/${page#out/home/}|g" {} +
done

# The blog is built as the /blog section of the main site but served from its
# own subdomain. This only catches every link because the templates emit
# absolute URLs (get_url, permalinks); a root-relative "/blog/..." link would slip through.
find out -type f \( -name '*.html' -o -name '*.xml' \) -exec perl -pi -e "
  s|\Q$HOME_URL/blog/\E|$BLOG_URL/|g;
  s|\Q$HOME_URL/tags/\E|$BLOG_URL/tags/|g;
" {} +

if [ "$1" = "--no-upload" ]; then
  echo "Built out/home and out/blog"
  exit 0
fi

echo "➡️ Copying home to $REMOTE_HOST:/var/www/home..."
scp -r out/home/* "$REMOTE_HOST:/var/www/home/"
echo "➡️ Copying blog to $REMOTE_HOST:/var/www/blog..."
scp -r out/blog/* "$REMOTE_HOST:/var/www/blog/"
