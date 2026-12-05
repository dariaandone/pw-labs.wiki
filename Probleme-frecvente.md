# Probleme frecvente

Căutați **simptomul**, adică ce vedeți, nu laboratorul. Pentru metoda generală, vedeți [Cum depanezi un server web](Depanare).

Pagina nu vă dă reparația gata făcută. Pentru fiecare simptom găsiți ce înseamnă, ce să verificați și ce ipoteze să testați. Reparația o alegeți după ce ați găsit dovada.

## Simptomele principale

### `Connection refused`

**Ce înseamnă:** conexiunea a fost refuzată înainte de orice cerere HTTP. Niciun program nu ascultă pe acea adresă și acel port. Nu există cod HTTP, pentru că nimeni nu a răspuns.

**Ce verificați:** rulează serverul? Pe ce port ascultă de fapt? Ați încercat portul corect?

**Comenzi:**

```bash
curl -v http://localhost:PORT
sudo ss -tlnp
service nginx status
```

**Jurnal:** `/var/log/nginx/error.log`, pentru erori de la pornire.

**Ipoteze posibile:**

* serviciul este oprit (de exemplu după repornirea containerului);
* serverul ascultă pe alt port decât cel încercat;
* site-ul nu este activat în `sites-enabled` sau nu s-a făcut `reload`;
* (prin `proxy_pass`) Nginx primește `Connection refused` de la backend și îl transformă în `502`, vedeți mai jos.

### `Address already in use`

**Ce înseamnă:** un server nu poate porni pentru că altcineva ascultă deja pe aceeași combinație adresă IP + port. Apare ca `bind() ... failed (98: Address already in use)` la Nginx sau `could not bind to address` la Apache.

**Ce verificați:** cine ocupă portul? Pe ce port încearcă să asculte serverul care nu pornește și unde este stabilit acel port în configurația lui?

**Comenzi:**

```bash
sudo ss -tlnp
grep -rn "Listen" /etc/apache2/
grep -rn "listen" /etc/nginx/sites-enabled/
```

**Jurnal:** mesajul afișat la `service ... start`, `/var/log/nginx/error.log`, `/var/log/apache2/error.log`.

**Ipoteze posibile:**

* două servere diferite configurate pe același port;
* același port definit în două fișiere ale aceluiași server;
* o instanță veche a serverului încă rulează.

### `403 Forbidden`

**Ce înseamnă:** serverul a înțeles cererea, dar refuză să o servească, oricine ați fi.

**Ce verificați:** ce scrie în jurnalul de erori pentru această cerere? Poate `www-data` să citească fișierul și să traverseze **toate** folderele de pe drum? Există o regulă care blochează cererea?

**Comenzi:**

```bash
curl -I localhost/CALE
ls -l /var/www/.../fisier
ls -ld /var/www/.../folder
namei -l /var/www/.../fisier
```

**Jurnal:** `sudo tail -n 3 /var/log/nginx/error.log`. Mesajul diferă după cauză:

| Mesaj în jurnal                    | Direcția de investigat                       |
| ---------------------------------- | -------------------------------------------- |
| `Permission denied`                | permisiunile fișierului sau ale folderelor   |
| `directory index ... is forbidden` | ați cerut un folder fără fișier de index     |
| `access forbidden by rule`         | o regulă `deny` din configurație             |

**Ipoteze posibile:** fișier fără drept de citire pentru „ceilalți”, folder fără `x`, folder fără `index.html`, regulă `deny`.

### `404 Not Found`

**Ce înseamnă:** serverul nu a găsit resursa cerută. Atenție: nu spune **care** server și nici **de ce**.

**Ce verificați:** cererea ajunge la site-ul corect? Ce cale a căutat serverul pe disc? Cine a generat 404-ul, Nginx sau un backend?

**Comenzi:**

```bash
curl -v -H "Host: NUME" localhost/CALE
sudo nginx -T | grep -n "server_name\|root"
namei -l /var/www/.../fisier
```

**Jurnal:** `/var/log/nginx/error.log` (de exemplu `open() ... failed (2: No such file or directory)` sau `stat() ... failed (13: Permission denied)`), iar pentru `proxy_pass` și jurnalul backend-ului, de exemplu `/var/log/apache2/access.log`.

**Ipoteze posibile:**

* a răspuns alt site (`server_name`, antetul `Host`, `default_server`);
* `root` indică alt folder;
* un folder de pe drum nu are drept de traversare, iar `try_files` raportează asta ca `404`;
* cu `proxy_pass`, backend-ul a primit altă cale decât credeți (bara de la final).

### `401 Unauthorized`

**Ce înseamnă:** zona cere autentificare, iar cererea nu a trimis date valide. „Nu știu cine sunteți”, spre deosebire de `403`.

**Ce verificați:** răspunsul conține antetul `WWW-Authenticate`? Cererea trimite antetul `Authorization`? Utilizatorul există în fișierul de parole?

**Comenzi:**

```bash
curl -v localhost/admin/
curl -v -u utilizator:parola localhost/admin/
sudo cat /etc/nginx/.htpasswd
```

**Jurnal:** `/var/log/nginx/error.log` (de exemplu `user "..." was not found` sau `password mismatch`), iar în `access.log` utilizatorul apare pe a treia coloană.

**Ipoteze posibile:**

* nu s-au trimis utilizatorul și parola;
* fișierul de parole a fost suprascris (un al doilea utilizator creat tot cu `-c`);
* `auth_basic_user_file` indică alt fișier;
* browserul retrimite o parolă veche, ținută minte (testați într-o fereastră privată).

### `429 Too Many Requests`

**Ce înseamnă:** clientul a trimis mai multe cereri decât permite limita. Este un răspuns al lui Nginx, nu al backend-ului. Dacă limita e configurată fără un cod explicit, Nginx răspunde `503 Service Unavailable`.

**Ce verificați:** există o limită pe acest `location`? Ce rată permite? Ce cod e configurat pentru cererile respinse?

**Comenzi:**

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/CALE; done; echo
sudo nginx -T | grep -n "limit_req"
```

**Jurnal:** în `/var/log/nginx/error.log` apare `limiting requests ... by zone "..."`.

**Ipoteze posibile:** limita este comportamentul dorit; limita e prea strictă pentru utilizatori reali; mai mulți clienți ies prin aceeași adresă IP.

### `502 Bad Gateway`

**Ce înseamnă:** Nginx funcționează, dar nu a primit un răspuns valid de la serverul din spate. Codul este generat de Nginx.

**Ce verificați:** rulează backend-ul? Ascultă pe adresa și portul din `proxy_pass` sau `upstream`? Răspunde dacă îl întrebați direct?

**Comenzi:**

```bash
curl -v http://localhost:PORT_BACKEND
sudo ss -tlnp
service apache2 status
```

**Jurnal:** în `/var/log/nginx/error.log` apare de obicei `connect() failed (111: Connection refused) while connecting to upstream`. În jurnalul backend-ului cererea nu apare deloc.

**Ipoteze posibile:** backend oprit, port greșit în `proxy_pass` sau `upstream`, toate serverele unui grup căzute.

## Alte simptome

### `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!`

Containerul a fost recreat și are altă amprentă SSH decât cea memorată de calculatorul vostru:

```bash
ssh-keygen -R "[IP]:PORT_SSH"
```

Conectați-vă din nou și răspundeți `yes`.

### `curl` în PowerShell dă o eroare despre parametrul `-H`

În PowerShell, `curl` este alt program. Folosiți `curl.exe`.

### `nginx -t` afișează o eroare

Mesajul indică fișierul și linia. Cauze frecvente: lipsește `;`, o acoladă nu are pereche, o directivă e scrisă greșit sau e pusă în locul greșit (de exemplu `upstream` sau `limit_req_zone` în interiorul unui `server`). Nu rulați `reload` până nu trece testul.

### `duplicate upstream` sau `conflicting server name`

Același nume e definit de două ori, de obicei într-un fișier copiat sau o legătură creată de două ori:

```bash
ls -l /etc/nginx/sites-enabled
```

### `400 The plain HTTP request was sent to HTTPS port`

Ați accesat portul HTTPS cu `http://`. Folosiți `https://`.

### `SSL_ERROR_RX_RECORD_TOO_LONG`, `ERR_SSL_PROTOCOL_ERROR` sau `curl: (35)`

Invers: ați accesat cu `https://` un port care vorbește HTTP simplu. Verificați portul și că `listen 443` este urmat de `ssl`.

### `405 Not Allowed`

Ați trimis date (`POST`) către un fișier static. Un server static nu are ce face cu ele.

### Apare alt site decât cel configurat

Răspunde site-ul implicit. Verificați `server_name`, legătura din `sites-enabled` și `reload`. Testați cu `-H "Host: nume"` sau, pentru HTTPS, cu `--resolve nume:443:127.0.0.1`.

### O redirecționare duce la o adresă fără port, care nu se deschide

În laborator, portul extern (`PORT_SITE`, `PORT_HTTPS`) diferă de cel intern (80, 443). Când Nginx construiește singur o adresă (de exemplu de la `/apache` la `/apache/`), pune portul intern. Soluții:

* adăugați `absolute_redirect off;` în blocul `server`;
* în `return 301`, scrieți explicit portul extern.

### Modificarea nu apare

* După modificarea **configurației**: ați rulat `reload`? Așteptați o secundă după el.
* După modificarea unui **fișier**: încercați Ctrl + F5. Dacă fișierul are `Cache-Control: max-age`, browserul nu îl cere din nou până la expirare.

### `If-None-Match` primește tot `200`

`ETag`-ul trebuie copiat exact, cu ghilimele, iar antetul pus între apostrofuri: `-H 'If-None-Match: "..."'`.

### Dimensiunea e aceeași cu și fără gzip

Tipul fișierului nu e în `gzip_types` sau fișierul e prea mic. Verificați cu `sudo nginx -T | grep gzip`.

## Instrumente

### `htpasswd: command not found`

```bash
sudo apt install -y apache2-utils
```

### `tcpdump: ... Operation not permitted`

Rulați cu `sudo`. Dacă eroarea persistă, containerul nu are dreptul de a captura trafic: anunțați cadrul didactic.

### `curl: (6) Could not resolve host`

Numele nu există în DNS. Folosiți `-H "Host: nume"` (HTTP) sau `--resolve nume:443:127.0.0.1` (HTTPS).

### Avertismentul de securitate din browser

Normal pentru un certificat auto-semnat: conexiunea e criptată, dar identitatea serverului nu e garantată de nimeni. Alegeți **Avansat → Continuați**.

## HTML și CSS

### Diacriticele apar ca `Äƒ`, `È™` sau `�`

Lipsește `<meta charset="UTF-8">` din `<head>` sau e scris greșit. Verificați să fie prima linie din `<head>`. Dacă fișierul a fost creat în alt program decât VS Code, verificați și codificarea lui: în VS Code, în bara de jos, trebuie să scrie `UTF-8`.

### Modificarea nu apare în browser

Verificați, în ordine:

1. Ați salvat fișierul? În VS Code, un punct alb pe fila fișierului înseamnă modificări nesalvate.
2. Ați modificat fișierul din container (`/home/student/site`), nu o copie de pe laptop?
3. Browserul a cerut fișierul din nou? Reîncărcați cu **Ctrl+F5**. Vedeți [Lab 5.4](Lab5.4-Cache).

### CSS-ul nu se aplică deloc

Fișierul CSS nu se încarcă. DevTools → **Network** → reîncărcați pagina: cererea pentru `stil.css` are codul `404`? Verificați calea din `<link href="...">` față de locul paginii: `css/stil.css`, nu `stil.css` sau `/site/css/stil.css`.

### O singură regulă CSS nu se aplică

Inspect pe element → **Styles**:

* regula **apare tăiată**: se potrivește, dar o bate o regulă mai specifică sau scrisă mai jos. Vedeți [Lab 5.2](Lab5.2-Selectori);
* regula **nu apare deloc**: selectorul nu se potrivește elementului. Verificați `.` pentru clasă și `#` pentru `id`, literele mari și mici, greșelile de scriere;
* lângă proprietate apare un **semn de avertizare**: valoarea e greșită, de exemplu lipsește unitatea (`padding: 12` în loc de `12px`) sau `;` de pe linia anterioară.

### Imaginea nu apare

Uitați-vă în jurnal sau în **Network**: cererea pentru imagine are `404`? Verificați calea și **literele mari și mici**: pe Linux, `Logo.svg` și `logo.svg` sunt fișiere diferite.

### `403 Forbidden` pentru tot site-ul

În folderul cerut nu există `index.html` (de exemplu, l-ați redenumit), iar Nginx nu are voie să listeze folderul. Sau `www-data` nu poate intra în `/home/student`. Rulați din nou scriptul din pagina de Pregătire: reface configurația, iar site-ul vostru e păstrat în `site-vechi-...`.

### VS Code nu poate salva: `Permission denied` sau `EACCES`

Fișierul a fost creat cu `sudo`, deci aparține lui `root`. Redați-vă fișierele:

```bash
sudo chown -R student:student ~/site
```

### `405 Not Allowed` la trimiterea formularului

Formularul are `method="post"`, iar Nginx, ca server static, nu acceptă POST pentru un fișier. E normal până la laboratorul de PHP. Vedeți [Lab 7.3](Lab7.3-GET-si-POST). Din Laboratorul 8, verificați că `action` duce la un fișier `.php`, nu `.html`.

### Pe telefon, pagina apare micșorată

Lipsește `<meta name="viewport" content="width=device-width, initial-scale=1">` din `<head>`. Vedeți [Lab 6.3](Lab6.3-Responsive).

### Scriptul de pregătire se oprește

* `Could not get lock /var/lib/dpkg/lock`: altă instalare rulează în același timp. Așteptați un minut și rulați din nou comanda.
* `curl: (6) Could not resolve host`: containerul nu are acces la internet. Chemați profesorul.
* `nginx: [emerg]`: citiți mesajul, apoi chemați profesorul; scriptul ar fi trebuit să funcționeze pe un container nou.

## PHP

### Browserul descarcă fișierul `.php` sau afișează codul

Nginx nu trimite fișierele `.php` la PHP-FPM: lipsește blocul `location ~ \.php$` sau nu s-a făcut `reload`. Verificați cu `sudo nginx -T | grep -A3 "location ~"`. Vedeți [Lab 8.1](Lab8.1-PHP-pe-server). Până rezolvați, oricine poate citi codul vostru.

### `502 Bad Gateway` la paginile `.php`

PHP-FPM nu rulează. Paginile `.html` și imaginile merg, doar cele `.php` dau eroare. Containerul nu are `systemd`, deci după o repornire PHP-FPM trebuie pornit de mână:

```bash
sudo service php8.3-fpm start
```

### Pagină goală sau `500 Internal Server Error`

Eroare în codul PHP. Browserul nu o afișează intenționat; o găsiți în jurnal:

```bash
sudo tail -n 5 /var/log/nginx/error.log
```

* `Parse error: syntax error, unexpected ...`: o greșeală de scriere. Lipsește de obicei un `;`, o paranteză sau o ghilimea pe linia indicată **sau pe cea de dinainte**. Verificați fără browser: `php -l fisier.php`.
* `Failed opening required '...'`: calea din `require` e greșită. Din folderul `admin/`, căile spre `parti/` încep cu `../`.
* `Call to undefined function`: numele funcției e scris greșit sau lipsește `require 'parti/functii.php';`.
* `Allowed memory size ... exhausted`: programul încarcă prea multe date în memorie. Vedeți [Lab 10.4](Lab10.4-Limitele-fisierelor).

### `Warning: Undefined variable` sau `Undefined array key` în jurnal

Folosiți o variabilă care nu a fost creată sau o cheie care nu există în tablou. Pentru `$_GET`, `$_POST` și `$_COOKIE`, folosiți `?? ''`: `$_GET['q'] ?? ''`. Dacă variabila e `$titlu` sau `$pagina`, pagina nu le-a stabilit înainte de `require 'parti/antet.php'`.

### `fopen(...): Failed to open stream: Permission denied`

Codul PHP rulează ca `www-data`, care nu are voie să scrie acolo. Nu dați `chmod 777` folderului site-ului. Datele stau în `~/date`, cu grupul `www-data` și permisiunile `770`. Vedeți [Lab 9.4](Lab9.4-Salvarea-rezervarilor).

### Ora afișată de PHP e cu 2-3 ore în urmă

Serverul lucrează în UTC. Lipsește `date_default_timezone_set('Europe/Bucharest');` sau fișierul care îl conține nu e inclus. Vedeți [Lab 8.2](Lab8.2-Primele-instructiuni).

### Căutarea nu găsește produsele care încep cu textul căutat

`mb_stripos` întoarce `0` când textul e găsit chiar la început, iar `if (0)` e fals. Comparați cu `!== false`. Vedeți [Lab 9.1](Lab9.1-Datele-formularului).

### Autentificarea nu reușește niciodată, deși parola e corectă

Hash-ul din `parti/config.php` e scris între ghilimele **duble**, iar PHP a înlocuit `$2y`, `$10`... ca variabile. Folosiți ghilimele simple. Sau hash-ul a fost copiat incomplet: trebuie să aibă 60 de caractere.

### După autentificare, panoul trimite tot la `login.php`

Sesiunea nu se păstrează. Verificați în DevTools → **Application → Cookies** dacă există `PHPSESSID`. Fiecare pagină de administrare trebuie să pornească sesiunea (prin `doar-admin.php` sau `pornesteSesiunea()`) înainte să folosească `$_SESSION`.
