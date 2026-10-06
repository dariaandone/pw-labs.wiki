# Indicii pentru Laboratorul 2

> [!TIP]
> Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

## Lab 2.1

Apache lângă Nginx.

<details>
<summary>Indiciul 1</summary>

Mesajul `could not bind to address 0.0.0.0:80` înseamnă că portul 80 este ocupat. `sudo ss -tlnp` vă arată de cine.

</details>

<details>
<summary>Indiciul 2</summary>

Portul apare în **două** fișiere: `/etc/apache2/ports.conf` (directiva `Listen`) și `/etc/apache2/sites-available/000-default.conf` (în `<VirtualHost *:80>`). Trebuie modificat în ambele.

</details>

<details>
<summary>Indiciul 3</summary>

Folderul `/var/www/apache` nu există. Creați-l, puneți în el `index.html`, apoi schimbați `DocumentRoot` în `000-default.conf`.

</details>

<details>
<summary>Arată soluția completă</summary>

Soluția folosește portul 8080, cel din exemplele paginilor următoare. Orice port liber, verificat cu `sudo ss -tlnp`, funcționează la fel.

```bash
sudo mkdir -p /var/www/apache
echo '<h1>Răspuns de la Apache</h1>' | sudo tee /var/www/apache/index.html
sudo nano /etc/apache2/ports.conf
```

`Listen 80` → `Listen 8080`

```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

`<VirtualHost *:80>` → `<VirtualHost *:8080>`
`DocumentRoot /var/www/html` → `DocumentRoot /var/www/apache`

```bash
sudo apache2ctl configtest
sudo service apache2 start
curl localhost:8080
```

Apache nu putea porni pentru că încerca să asculte pe `0.0.0.0:80`, combinație deja ocupată de Nginx.

</details>

## Lab 2.2

Reverse proxy.

<details>
<summary>Indiciul 1: directiva</summary>

Directiva este `proxy_pass`. Primește adresa serverului din spate, de exemplu `http://127.0.0.1:8080`. Blocul nou se pune în interiorul blocului `server { }` din `/etc/nginx/sites-available/default`, de exemplu imediat după acolada de închidere a blocului `location / { }`.

</details>

<details>
<summary>Indiciul 2: experimentul cu bara</summary>

Fără `/` la final, Nginx trimite adresa întreagă (`/apache/`). Cu `/` la final, înlocuiește partea potrivită de `location` (`/apache/`) cu `/`. Apache caută `/var/www/apache/apache/` în primul caz și `/var/www/apache/` în al doilea.

</details>

<details>
<summary>Indiciul 3: antetele</summary>

Directiva este `proxy_set_header NUME VALOARE;`. Variabilele Nginx potrivite: `$remote_addr` (adresa clientului), `$host` (numele cerut de client), `$scheme` (`http` sau `https`). În `LogFormat`, un antet al cererii se scrie `%{Nume-Antet}i`.

</details>

<details>
<summary>Arată soluția completă</summary>

În `/etc/nginx/sites-available/default`:

```nginx
	location /apache/ {
		proxy_pass http://127.0.0.1:8080/;
		proxy_set_header X-Forwarded-For $remote_addr;
		proxy_set_header X-Forwarded-Host $host;
		proxy_set_header X-Forwarded-Proto $scheme;
	}
```

În `/etc/apache2/sites-available/000-default.conf`, în locul liniei `CustomLog ... combined`:

```apache
	LogFormat "%h -> client real: %{X-Forwarded-For}i \"%r\" %>s" proxy
	CustomLog ${APACHE_LOG_DIR}/access.log proxy
```

Pentru experimentul cu `X-Forwarded-Host` și `X-Forwarded-Proto`, formatul extins:

```apache
	LogFormat "%h -> client real: %{X-Forwarded-For}i host: %{X-Forwarded-Host}i proto: %{X-Forwarded-Proto}i \"%r\" %>s" proxy
```

Prin HTTP, `X-Forwarded-Proto` este `http`. Dacă Nginx primește cererea prin HTTPS și o trimite mai departe prin HTTP, Apache vede o conexiune HTTP; doar antetul îi spune că, de fapt, clientul a folosit HTTPS, de exemplu ca să construiască adrese corecte în pagini.

```bash
sudo nginx -t && sudo service nginx reload
sudo apache2ctl configtest && sudo service apache2 reload
```

</details>

## Lab 2.3

Virtual hosts.

<details>
<summary>Indiciul 1</summary>

Aveți nevoie de **două** blocuri `server` în același fișier. Ambele au `listen 80;`, dar fiecare are alt `server_name` și alt `root`.

</details>

<details>
<summary>Indiciul 2</summary>

Fișierul din `sites-available` nu este folosit până nu creați legătura în `sites-enabled`:

```bash
sudo ln -s /etc/nginx/sites-available/vhosts /etc/nginx/sites-enabled/vhosts
```

</details>

<details>
<summary>Indiciul 3: numele necunoscut</summary>

Pe linia `listen` din `/etc/nginx/sites-available/default` apare un cuvânt în plus după port. Căutați în documentația directivei `listen` ce înseamnă.

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo mkdir -p /var/www/blog /var/www/magazin
echo '<h1>Blogul meu</h1>' | sudo tee /var/www/blog/index.html
echo '<h1>Magazinul meu</h1>' | sudo tee /var/www/magazin/index.html
sudo nano /etc/nginx/sites-available/vhosts
```

```nginx
server {
    listen 80;
    server_name blog.local;
    root /var/www/blog;
    index index.html;
}

server {
    listen 80;
    server_name magazin.local;
    root /var/www/magazin;
    index index.html;
}
```

```bash
sudo ln -s /etc/nginx/sites-available/vhosts /etc/nginx/sites-enabled/vhosts
sudo nginx -t && sudo service nginx reload
```

Pentru un nume necunoscut răspunde site-ul implicit, cel marcat cu `default_server` pe linia `listen`.

</details>

## Lab 2.4

Load balancing.

<details>
<summary>Indiciul 1: mecanismul</summary>

Un grup de servere se definește cu un bloc `upstream NUME { ... }`, care conține câte o linie `server ADRESA:PORT;` pentru fiecare backend. În `proxy_pass` scrieți apoi `http://NUME/`, în locul unei adrese.

</details>

<details>
<summary>Indiciul 2: unde se pun blocurile</summary>

Fișierul `balansare` poate conține atât blocul `upstream`, cât și blocul `server` pentru portul 8081. Blocul `location /echipa/` merge în site-ul implicit, lângă `location /apache/`.

</details>

<details>
<summary>Indiciul 3: eroarea de la nginx -t</summary>

`upstream` nu se pune în interiorul unui bloc `server`. Este un bloc separat, la același nivel cu `server`.

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo mkdir -p /var/www/serverb
echo '<h1>Răspuns de la Server B</h1>' | sudo tee /var/www/serverb/index.html
sudo nano /etc/nginx/sites-available/balansare
```

```nginx
upstream echipa {
    server 127.0.0.1:8080;
    server 127.0.0.1:8081;
}

server {
    listen 8081;
    root /var/www/serverb;
    index index.html;
}
```

În `/etc/nginx/sites-available/default`:

```nginx
	location /echipa/ {
		proxy_pass http://echipa/;
	}
```

```bash
sudo ln -s /etc/nginx/sites-available/balansare /etc/nginx/sites-enabled/balansare
sudo nginx -t && sudo service nginx reload
```

Cu Apache oprit, `/echipa/` merge (Nginx încearcă celălalt server), iar `/apache/` răspunde `502 Bad Gateway`: Nginx funcționează, dar serverul din spate nu răspunde. Dovada este în jurnalul de erori Nginx, o linie de tipul `connect() failed (111: Connection refused) while connecting to upstream`. În jurnalul Apache nu apare nimic: cererea nu a ajuns la el. Cu ambele oprite, și `/echipa/` răspunde `502`.

</details>

## Provocări Lab 2

<details>
<summary>1. weight</summary>

```nginx
upstream echipa {
    server 127.0.0.1:8080;
    server 127.0.0.1:8081 weight=3;
}
```

Din 8 cereri: 2 la Apache, 6 la Server B.

</details>

<details>
<summary>2. Cine a generat 404?</summary>

Jurnalul Apache arată cererile `/nu-exista` care au ajuns la el. Cererile către Server B apar în jurnalul Nginx de două ori: o dată pentru `/echipa/nu-exista` (primită de la client) și o dată pentru `/nu-exista` (primită de Server B de la Nginx). Pagina de eroare a lui Apache se recunoaște și după ultimul rând, `Apache/2.4... Server at...`.

</details>

<details>
<summary>3. Redirecționare 301</summary>

În `vhosts`:

```nginx
server {
    listen 80;
    server_name vechi.local;
    return 301 http://blog.local$request_uri;
}
```

`$request_uri` păstrează calea cerută (`/articol`). Fără el, toți vizitatorii ar ajunge pe pagina principală.

</details>

<details>
<summary>4. Apache doar local</summary>

În `/etc/apache2/ports.conf`: `Listen 127.0.0.1:8080`. În `ss -tlnp`, adresa se schimbă din `0.0.0.0:8080` (toate interfețele) în `127.0.0.1:8080` (doar local). Un client din exterior nu mai poate trimite direct un `X-Forwarded-For` fals.

</details>
