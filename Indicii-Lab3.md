# Indicii pentru Laboratorul 3

> [!TIP]
> Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

## Lab 3.1

Permisiuni.

<details>
<summary>Indiciul 1: pagina secretă</summary>

`600` înseamnă `rw-------`: doar proprietarul (`root`) poate citi. `www-data` intră la „ceilalți”, care au nevoie de `r`.

</details>

<details>
<summary>Indiciul 2: raportul dispărut</summary>

În rezultatul lui `namei -l`, căutați folderul care nu are `x` pentru „ceilalți”. Fără `x`, `www-data` nu poate intra în folder, deci nu poate ajunge la fișier, oricare ar fi permisiunile fișierului.

</details>

<details>
<summary>Indiciul 3: 404 în loc de 403</summary>

Site-ul implicit conține `try_files $uri $uri/ =404;`. Ce face `try_files` când nu poate verifica dacă un fișier există? Comparați nivelul mesajului din jurnal (`[crit]`) cu cel de la pagina secretă (`[error]`).

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo chmod 644 /var/www/html/secret.html
sudo chmod 755 /var/www/html/rapoarte/2026
```

`644` = `rw-r--r--`, iar `755` = `rwxr-xr-x`: toată lumea poate citi și traversa, doar proprietarul poate scrie.

Pentru raport, Nginx primește `Permission denied` chiar când încearcă să verifice dacă fișierul există. Configurația implicită (`try_files $uri $uri/ =404`) tratează asta ca „nu există” și răspunde `404`. Doar jurnalul de erori (`[crit] stat() ... failed (13: Permission denied)`) arată cauza reală.

| Incident        | Cod  | Mesaj în jurnal                              |
| --------------- | ---- | -------------------------------------------- |
| Pagina secretă  | 403  | `open() ... failed (13: Permission denied)`  |
| Raportul        | 404  | `stat() ... failed (13: Permission denied)`  |
| Folderul        | 403  | `directory index of ... is forbidden`        |

`parole-vechi.txt` rămâne accesibil cu listarea dezactivată: dacă cineva îi știe sau îi ghicește numele, îl poate cere direct. Fișierele care nu sunt pentru public nu au ce căuta în folderul site-ului.

</details>

## Lab 3.2

Autentificare.

<details>
<summary>Indiciul 1</summary>

Blocul `location /admin/ { }` merge în site-ul implicit și conține cele două directive `auth_basic`.

</details>

<details>
<summary>Indiciul 2</summary>

`auth_basic` primește între ghilimele textul afișat de browser, iar `auth_basic_user_file` calea completă către fișierul creat cu `htpasswd`. Antetul cu parola este `Authorization`, iar valoarea lui începe cu `Basic`.

</details>

<details>
<summary>Arată soluția completă</summary>

```nginx
	location /admin/ {
		auth_basic "Zona de administrare";
		auth_basic_user_file /etc/nginx/.htpasswd;
	}
```

```bash
sudo nginx -t && sudo service nginx reload
```

Fără parolă: `401 Unauthorized`, cu antetul `WWW-Authenticate: Basic realm="Zona de administrare"`. Antetul îi spune browserului să ceară utilizatorul și parola. `401` înseamnă „nu știu cine sunteți”, `403` înseamnă „nu aveți voie, oricine ați fi”.

Browserul ține minte utilizatorul și parola și le retrimite automat, în `Authorization`, la fiecare cerere către acel site.

</details>

## Lab 3.3

HTTPS.

<details>
<summary>Indiciul 1</summary>

Blocul `server` din fișierul `https` seamănă cu cel al celui de-al doilea site din Lab 1.6: `listen`, `root`, `index`. Adăugați directivele `ssl_` și blocul `location /admin/` copiat din site-ul implicit.

</details>

<details>
<summary>Indiciul 2</summary>

Nu uitați legătura din `sites-enabled` și `ssl` după `listen 443`. Fără `ssl`, Nginx vorbește HTTP simplu pe portul 443.

</details>

<details>
<summary>Arată soluția completă</summary>

```nginx
server {
    listen 443 ssl;

    ssl_certificate     /etc/ssl/certs/laborator.crt;
    ssl_certificate_key /etc/ssl/private/laborator.key;

    root /var/www/html;
    index index.html;

    location /admin/ {
        auth_basic "Zona de administrare";
        auth_basic_user_file /etc/nginx/.htpasswd;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/https /etc/nginx/sites-enabled/https
sudo nginx -t && sudo service nginx reload
```

Cu certificatul auto-semnat, datele sunt criptate, dar identitatea serverului nu este garantată de nimeni: `subject` și `issuer` sunt identice. La GitHub, emitentul este o autoritate de certificare în care browserul are încredere.

În captura HTTPS se văd în continuare adresele, porturile, momentul și dimensiunea pachetelor, dar nu și conținutul: nici adresa paginii, nici antetele, nici parola.

Experimentul cu `tcpdump` demonstrează direct **confidențialitatea**. Integritatea nu a fost testată (nu ați modificat date pe drum), iar autentificarea serverului nu funcționează cu un certificat auto-semnat: `curl` l-a respins până ați folosit `-k`.

</details>

## Lab 3.4

Limitarea cererilor.

<details>
<summary>Indiciul 1: modulul</summary>

Modulul este `ngx_http_limit_req_module`. Are două directive principale: una care **definește** regula (o zonă de memorie, cheia după care se numără și rata) și una care o **aplică** într-un `location`.

</details>

<details>
<summary>Indiciul 2: unde se pun directivele</summary>

`limit_req_zone` este permisă doar în contextul `http`, deci nu într-un bloc `server`. Puneți-o într-un fișier nou din `/etc/nginx/conf.d/`. `limit_req` se pune în `location /echipa/`. Cheia pentru „un client” este adresa lui: `$binary_remote_addr`.

</details>

<details>
<summary>Indiciul 3: codul de răspuns</summary>

Implicit, Nginx respinge cererile peste limită cu `503 Service Unavailable`. Codul se schimbă cu directiva `limit_req_status`.

</details>

<details>
<summary>Arată soluția completă</summary>

`/etc/nginx/conf.d/limitare.conf`:

```nginx
limit_req_zone $binary_remote_addr zone=lent:10m rate=2r/s;
```

În site-ul implicit:

```nginx
	location /echipa/ {
		limit_req zone=lent;
		limit_req_status 429;
		proxy_pass http://echipa/;
	}
```

```bash
sudo nginx -t && sudo service nginx reload
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

| Parte                 | Ce înseamnă                                                 |
| --------------------- | ----------------------------------------------------------- |
| `$binary_remote_addr` | Limita se aplică separat pentru fiecare adresă IP           |
| `zone=lent:10m`       | Numele regulii (`lent`) și memoria folosită pentru evidență |
| `rate=2r/s`           | Cel mult 2 cereri pe secundă                                |

Nginx măsoară rata la nivel de milisecunde: `2r/s` înseamnă o cerere la fiecare 500 ms. De aceea, într-o rafală trimisă cât de repede posibil, trece de obicei doar prima cerere, nu două.

Fără `limit_req_status`, Nginx răspunde `503`, ceea ce sugerează greșit că serverul e defect. În jurnalul de erori apare `limiting requests, excess: ... by zone "lent"`. Cererile respinse nu apar în jurnalul Apache: Nginx le oprește înainte. Limita pe adresă IP îi tratează ca pe un singur client pe toți cei care ies prin aceeași adresă.

</details>

## Provocări Lab 3

<details>
<summary>1. Rafale permise</summary>

În site-ul implicit, în `location /echipa/`:

```nginx
		limit_req zone=lent burst=5 nodelay;
```

`burst=5` permite până la 5 cereri peste rată. Cu `nodelay`, ele sunt servite imediat; fără `nodelay`, Nginx le pune în așteptare și le trimite mai departe în ritmul ratei (una la 500 ms), deci clientul le primește întârziat. Din 20 de cereri în rafală trec aproximativ 6 (prima plus cele 5 din rafală), restul primesc `429`.

</details>

<details>
<summary>2. Parola doar prin HTTPS</summary>

În site-ul implicit, conținutul blocului `/admin/` devine:

```nginx
	location /admin/ {
		return 301 https://$host:PORT_HTTPS$request_uri;
	}
```

`PORT_HTTPS` se înlocuiește cu numărul vostru. `$host` conține doar numele, fără port. Browserul nu mai primește `401` pe HTTP, deci nu mai trimite parola acolo (decât dacă o ținea minte de la o vizită anterioară).

</details>

<details>
<summary>3. Doar din interior</summary>

În `https`, în `location /admin/`:

```nginx
        allow 127.0.0.1;
        deny all;
```

Din browser primiți direct `403`, fără fereastra de parolă. Nginx verifică întâi adresa. Un atacator din afară nu ajunge nici să încerce parole.

</details>

<details>
<summary>4. Fișierele ascunse</summary>

```nginx
	location ~ /\. {
		deny all;
	}
```

`~` înseamnă că după el urmează o expresie regulată. `/\.` potrivește orice cale care conține `/` urmat de punct. Și `/.nu-exista` primește `403`: regula se aplică înainte ca Nginx să caute fișierul.

</details>

<details>
<summary>5. Colecția de coduri</summary>

```bash
curl -kI https://localhost/admin/              # 401, Nginx: lipsește parola
curl -I localhost/documente/                   # 403, Nginx: folder fără index
curl -I localhost/nu-exista                    # 404, Nginx: fișierul nu există
for i in $(seq 1 5); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done   # 429, Nginx: limita
sudo service apache2 stop; curl -I localhost/apache/; sudo service apache2 start          # 502, Nginx: Apache nu răspunde
```

</details>
