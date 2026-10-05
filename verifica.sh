#!/bin/bash
# Verificarea proiectului din Laboratorul 4
S=portofoliu.local
R="--resolve $S:443:127.0.0.1"
total=0; ok=0

verifica() {
    total=$((total + 1))
    if [ "$2" = "da" ]; then
        ok=$((ok + 1)); echo "[ OK ]  $1"
    else
        echo "[LIPSĂ] $1"
    fi
}

antete() { curl -sk $R -I "$@"; }
cod()    { curl -sk $R -o /dev/null -w "%{http_code}" "$@"; }

echo "Verific site-ul $S..."
echo

if [ ! -f /var/www/portofoliu/index.html ]; then
    echo "Nu există /var/www/portofoliu/index.html. Începeți cu pasul 1 din proiect."
    exit 1
fi
if [ "$(curl -sk $R https://$S/)" != "$(cat /var/www/portofoliu/index.html)" ]; then
    echo "https://$S/ nu afișează /var/www/portofoliu/index.html."
    echo "Verificați server_name, root și listen 443 ssl, apoi rulați: sudo nginx -t"
    exit 1
fi

h=$(curl -sI -H "Host: $S" http://localhost/)
echo "$h" | grep -q "^HTTP.* 301" && echo "$h" | grep -qi "^Location: https://" && r=da || r=nu
verifica "1. HTTP redirecționează spre HTTPS" $r

[ "$(cod https://$S/)" = "200" ] && r=da || r=nu
verifica "2. Pagina principală răspunde prin HTTPS" $r

[ "$(cod https://$S/despre.html)" = "200" ] && r=da || r=nu
verifica "3. Pagina despre.html există" $r

b=$(curl -sk $R https://$S/pagina-care-nu-exista)
[ "$(cod https://$S/pagina-care-nu-exista)" = "404" ] && ! echo "$b" | grep -q "<center>nginx" && r=da || r=nu
verifica "4. Pagina 404 este proprie și păstrează codul 404" $r

h=$(antete https://$S/vechi.html)
echo "$h" | grep -q "^HTTP.* 301" && echo "$h" | grep -qi "^Location:.*/despre.html" && r=da || r=nu
verifica "5. /vechi.html redirecționează permanent spre /despre.html" $r

[ "$(cod https://$S/admin/)" = "401" ] && r=da || r=nu
verifica "6. /admin/ cere utilizator și parolă" $r

antete https://$S/stil/stil.css | grep -qi "^Cache-Control: max-age" && r=da || r=nu
verifica "7. Fișierele din /stil/ au Cache-Control" $r

h=$(antete -H "Accept-Encoding: gzip" https://$S/stil/stil.css)
echo "$h" | grep -q "^HTTP.* 200" && echo "$h" | grep -qi "^Content-Encoding: gzip" && r=da || r=nu
verifica "8. CSS-ul este comprimat" $r

[ "$(cod https://$S/.env)" = "403" ] && r=da || r=nu
verifica "9. Fișierele ascunse sunt blocate" $r

[ -s /var/log/nginx/portofoliu.access.log ] && r=da || r=nu
verifica "10. Site-ul are jurnal propriu" $r

echo
echo "Rezultat: $ok din $total"
