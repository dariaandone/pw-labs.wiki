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

Directiva este `proxy_set_header NUME VALOARE;`. Variabila Nginx care conține adresa clientului este `$remote_addr`. În `LogFormat`, un antet al cererii se scrie `%{Nume-Antet}i`.

</details>

<details>
<summary>Arată soluția completă</summary>

În `/etc/nginx/sites-available/default`:

```nginx
	location /apache/ {
		proxy_pass http://127.0.0.1:8080/;
		proxy_set_header X-Forwarded-For $remote_addr;
	}
```

În `/etc/apache2/sites-available/000-default.conf`, în locul liniei `CustomLog ... combined`:

```apache
	LogFormat "%h -> client real: %{X-Forwarded-For}i \"%r\" %>s" proxy
	CustomLog ${APACHE_LOG_DIR}/access.log proxy
```


</details>

## Lab 2.3

Virtual hosts.

<details>
<summary>Indiciul 1</summary>

Aveți nevoie de **două** blocuri `server` în același fișier. Ambele au `listen 80;` și `listen [::]:80;`, dar fiecare are alt `server_name` și alt `root`.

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
    listen [::]:80;
    server_name blog.local;
    root /var/www/blog;
    index index.html;
}

server {
    listen 80;
    listen [::]:80;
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
<summary>Indiciul 1: eroarea "upstream" directive is not allowed here</summary>

Ați pus blocul `upstream` în interiorul blocului `server`. Deschideți `/etc/nginx/sites-available/balansare` și verificați acoladele: fișierul trebuie să aibă două blocuri separate, unul sub altul.

```nginx
upstream echipa {
    ...
}

server {
    ...
}
```

Numărul liniei din mesajul lui `nginx -t` vă arată unde a găsit Nginx directiva.

</details>

<details>
<summary>Indiciul 2: alte erori la nginx -t</summary>

* `host not found in upstream "echipa"`: Nginx nu găsește grupul. Verificați că legătura `balansare` există în `/etc/nginx/sites-enabled/` și că numele din `upstream` este scris exact ca în `proxy_pass`.
* `unexpected "}"` sau `unexpected end of file`: lipsește un `;` la finalul unei linii sau o acoladă.

</details>

<details>
<summary>Indiciul 3: experimentul 2</summary>

Când Nginx încearcă să se conecteze la un server din grup și conexiunea este refuzată, nu trimite eroarea clientului. Încearcă imediat următorul server din `upstream`. Clientul primește răspunsul de la serverul care a funcționat, fără să afle că a existat o problemă.

Pentru `/apache/` nu există un „următor server”: `proxy_pass` are o singură adresă.

</details>

<details>
<summary>Arată soluția completă</summary>

**Experimentul 1.** Răspunsurile alternează: Apache, Server B, Apache, Server B, Apache, Server B. Fiecare server primește 3 cereri din 6. Aceasta este metoda **round robin**, cea implicită în `upstream`.

Dacă ordinea nu este perfect alternativă, cauza este că Nginx rulează mai multe procese worker și fiecare ține propria evidență a rândului. Pe ansamblu, cererile se împart tot în mod egal.

**Experimentul 2 (Apache oprit).**

* `/echipa/`: toate cele 6 cereri primesc pagina **Răspuns de la Server B**. Clientul nu vede nicio eroare. Nginx a încercat Apache, conexiunea a fost refuzată, iar cererea a fost trimisă la Server B. După un eșec, Nginx consideră serverul indisponibil pentru 10 secunde și nici nu mai încearcă să-l contacteze.
* `/apache/`: `HTTP/1.1 502 Bad Gateway`. Antetul `Server` este `nginx`.
* În `/var/log/nginx/error.log` apar linii de tipul:

  ```text
  connect() failed (111: Connection refused) while connecting to upstream, ... upstream: "http://127.0.0.1:8080/"
  ```

  `111: Connection refused` înseamnă că pe portul 8080 nu ascultă nimeni. Liniile apar și pentru cererile `/echipa/`, chiar dacă acolo clientul a primit pagina corect.

* În jurnalul Apache nu apare nimic: cererile nu au ajuns la el.

**Experimentul 3 (ambele oprite).**

* `curl localhost:8081` afișează `Failed to connect ... Connection refused`.
* `/echipa/` răspunde tot `502 Bad Gateway`. În jurnal apar încercările eșuate pentru ambele adrese (8080 și 8081). Dacă repetați cererea în mai puțin de 10 secunde, poate apărea în schimb `no live upstreams while connecting to upstream`: Nginx știe deja că niciun server nu funcționează și nici nu mai încearcă.

**Ce înseamnă 502.** `502 Bad Gateway` este generat de **Nginx**, nu de serverul din spate. Nginx funcționează și a primit cererea, dar nu a obținut un răspuns valid de la serverul către care trebuia să o trimită. Un `502` vă spune să căutați problema în spatele proxy-ului, nu în Nginx.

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
    listen [::]:80;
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
