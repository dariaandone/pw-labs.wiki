# 1. PHP pe server

**Obiectiv:** legați Nginx de PHP și urmăriți drumul unei cereri care nu mai cere un fișier, ci rularea unui program.

## 1. Punctul de plecare

La finalul [Laboratorului 7](Lab7.3-GET-si-POST) a rămas un semn de întrebare:

```text
Browser ──── POST nume=Ana&telefon=... ────► Nginx ──► ???
```

Nginx știe doar să trimită fișiere. Pentru a primi date, a le verifica și a le salva, e nevoie de un **program** care rulează pe server la fiecare cerere. Programul acesta îl veți scrie în **PHP**, un limbaj creat chiar pentru pagini web.

## 2. PHP în terminal

PHP este, înainte de toate, un program care citește cod PHP și îl execută:

```bash
php -r 'echo 2 + 3;'
```

`-r` înseamnă „rulează codul scris aici”. Rezultatul, `5`, apare chiar înaintea promptului, pentru că `echo` nu trece singur pe rândul următor.

```bash
php -r 'echo date("H:i"), "\n";'
```

Ce oră afișează? Rețineți răspunsul, îl folosiți în pagina 2.

## 3. Primul fișier PHP

În VS Code, creați în `~/site` fișierul `test.php`:

```php
<?php
$parola = "cafea-secreta";
echo "Salut din PHP!";
```

Deschideți `http://IP:PORT_SITE/test.php`.

**Predicție:** ce vedeți în browser: textul „Salut din PHP!”, codul de mai sus sau altceva?

<details>
<summary>Ce se întâmplă</summary>

Browserul **descarcă** fișierul `test.php`. Deschideți fișierul descărcat: e chiar codul vostru, cu tot cu parola.

Verificați și din terminal:

```bash
curl -i localhost/test.php
```

Antetul `Content-Type: application/octet-stream` înseamnă „octeți oarecare, nu știu ce sunt”. Nginx nu știe ce e un fișier `.php`, așa că îl trimite ca pe orice alt fișier, exact cum e pe disc.

</details>

> [!WARNING]
> Asta nu e doar o curiozitate de laborator. Un server configurat greșit trimite oricui **codul sursă** al aplicației, cu parolele bazei de date, cheile și tot ce e scris în el. Înainte să puneți un fișier PHP pe un server, verificați că PHP chiar rulează.

## 4. Legați Nginx de PHP-FPM

Fișierele PHP nu le rulează Nginx, ci un alt server, **PHP-FPM** (*FastCGI Process Manager*). Scriptul de pregătire l-a pornit deja. PHP-FPM așteaptă cereri de la Nginx printr-un fișier special, un *socket*:

```bash
ls -l /run/php/
```

Linia care începe cu `s` (`php8.3-fpm.sock`) e socketul: un fel de port, dar sub forma unui fișier, prin care comunică două programe de pe același calculator.

Acum îi spuneți lui Nginx să trimită fișierele `.php` către PHP-FPM:

```bash
sudo nano /etc/nginx/sites-available/default
```

Modificați linia `index` și adăugați blocul `location ~ \.php$`, ca fișierul să arate așa:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /home/student/site;
    index index.php index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    }
}
```

| Linie | Ce face |
| ----- | ------- |
| `index index.php index.html;` | la cererea unui folder (de exemplu `/`), caută întâi `index.php`, apoi `index.html` |
| `location ~ \.php$` | se aplică adreselor care se termină în `.php`. `~` anunță o expresie regulată, `\.` e chiar caracterul punct, iar `$` înseamnă „aici se termină” |
| `include snippets/fastcgi-php.conf;` | setările standard pentru PHP, venite cu Nginx: ce fișier să ruleze, ce date să-i dea |
| `fastcgi_pass unix:/run/php/php8.3-fpm.sock;` | trimite cererea la PHP-FPM, prin socket |

Verificați și aplicați, ca de fiecare dată:

```bash
sudo nginx -t
sudo service nginx reload
```

Reîncărcați `http://IP:PORT_SITE/test.php`. Acum vedeți **Salut din PHP!**.

Apăsați **Ctrl+U** (sursa paginii). Unde e codul PHP? Unde e parola?

<details>
<summary>Ce se întâmplă</summary>

Sursa paginii conține doar `Salut din PHP!`. Browserul primește **rezultatul** programului, nu programul. Codul PHP și variabila `$parola` rămân pe server.

</details>

## 5. Drumul cererii

```mermaid
sequenceDiagram
    participant B as Browser
    participant N as Nginx
    participant F as PHP-FPM
    B->>N: GET /test.php
    Note over N: adresa se termină în .php
    N->>F: rulează /home/student/site/test.php
    Note over F: execută codul și adună tot ce scrie echo
    F->>N: Salut din PHP!
    N->>B: 200 OK, Content-Type: text/html
```

Pentru `index.html` sau `css/stil.css` nu se schimbă nimic: Nginx le trimite singur, ca până acum. Doar fișierele `.php` ajung la PHP-FPM.

## 6. Utilizatorul care rulează PHP

```bash
ps -eo user,cmd | grep [p]hp-fpm
```

**Predicție:** ce utilizator rulează codul vostru PHP: `student`, `root` sau altul?

<details>
<summary>Ce se întâmplă</summary>

```text
root     php-fpm: master process (/etc/php/8.3/fpm/php-fpm.conf)
www-data php-fpm: pool www
www-data php-fpm: pool www
```

Procesul principal rulează ca `root`, dar codul vostru îl rulează procesele `pool www`, ca utilizatorul **`www-data`**, același ca Nginx în [Laboratorul 3](Lab3.1-Permisiuni). Programul PHP poate citi și scrie doar ce are voie `www-data`. O să conteze în laboratorul următor, când veți salva rezervări.

</details>

## 7. Experiment: PHP-FPM oprit

```bash
sudo service php8.3-fpm stop
```

**Predicție:** ce primiți acum pentru `test.php`? Dar pentru `index.html`?

```bash
curl -i localhost/test.php
curl -I localhost/index.html
```

<details>
<summary>Ce se întâmplă</summary>

* `test.php`: **`502 Bad Gateway`**. Nginx funcționează, dar serverul din spatele lui nu răspunde. E aceeași situație ca la `proxy_pass` către un server oprit: vedeți [Probleme frecvente](Probleme-frecvente).
* `index.html`: `200 OK`. Fișierele statice nu au nevoie de PHP.

Cauza o găsiți în jurnalul de erori:

```bash
sudo tail -n 1 /var/log/nginx/error.log
```

```text
connect() to unix:/run/php/php8.3-fpm.sock failed (2: No such file or directory)
```

Socketul a dispărut odată cu PHP-FPM.

</details>

Porniți-l la loc și verificați că `test.php` merge din nou:

```bash
sudo service php8.3-fpm start
```

> [!NOTE]
> Containerul nu are `systemd`, deci PHP-FPM nu pornește singur după o repornire a containerului. Dacă primiți `502` la începutul unui laborator, porniți-l cu comanda de mai sus.

Ștergeți fișierul de test, ca parola să nu rămână pe server:

```bash
rm ~/site/test.php
```

## Checkpoint

* De ce browserul a descărcat `test.php` înainte de configurare? De ce e periculos?
* Ce rol are PHP-FPM? Cum comunică Nginx cu el?
* Ce vede browserul din codul PHP?
* Ce cod primiți când PHP-FPM e oprit? Unde căutați cauza?

**Pasul următor:** [2. Primele instrucțiuni](Lab8.2-Primele-instructiuni)
