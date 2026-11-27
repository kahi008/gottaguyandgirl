#!/usr/bin/env bash
# Checks DNS and every page of the live site after the move to GitHub Pages.
D="${1:-gottaguyandgirl.com}"
echo "== DNS"; for h in "$D" "www.$D"; do echo "-- $h A:"; dig +short "$h" A; echo "-- $h CNAME:"; dig +short "$h" CNAME; done
for t in CAA AAAA TXT; do echo "-- $t $D:"; dig +short "$D" $t; done; echo "-- auth NS answer for www:"; dig +short www.$D A @lorna.ns.cloudflare.com
echo "== redirects"
for u in "http://$D/" "https://$D/" "http://www.$D/"; do echo "$u -> $(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' "$u")"; done
echo "== https cert"; echo | openssl s_client -connect "www.$D:443" -servername "www.$D" 2>/dev/null | openssl x509 -noout -subject -issuer -dates 2>&1 | head -4
echo "== pages (served from github?)"
for p in $(cd docs && find . -name index.html | sed -E 's#^\.##; s#index.html$##' | sort); do
  for s in https http; do
    r=$(curl -s -o /tmp/p.html -w '%{http_code} %{size_download}' -H 'Cache-Control: no-cache' "$s://www.$D$p" 2>/dev/null) && break
  done
  same=$(cmp -s /tmp/p.html "docs${p}index.html" && echo same || echo DIFF)
  echo "$p $r $same"
done
echo "== assets"
for a in $(cd docs && ls assets); do echo "$a $(curl -s -o /tmp/a -w '%{http_code}' "https://www.$D/assets/$a" || curl -s -o /tmp/a -w '%{http_code}' "http://www.$D/assets/$a") $(cmp -s /tmp/a docs/assets/$a && echo same || echo DIFF)"; done
# rerun 23:31Z
