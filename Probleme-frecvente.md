# Probleme frecvente

Înainte să cereți ajutorul, căutați aici mesajul de eroare pe care îl vedeți. Problemele sunt grupate pe laborator.

> [!TIP]
> Majoritatea problemelor de configurare se găsesc cu două comenzi: `sudo nginx -t` (sau `sudo apache2ctl configtest`) și ultimele linii din jurnalul de erori.

## Lab 1

### `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!`

Containerul a fost recreat și are o amprentă SSH nouă, diferită de cea memorată de calculatorul vostru. Ștergeți amprenta veche:

```bash
ssh-keygen -R "[IP]:PORT_SSH"
```

Apoi conectați-vă din nou și răspundeți `yes`.

### `nginx -t` afișează o eroare

Mesajul indică fișierul și linia. Cele mai frecvente cauze:

* lipsește `;` la finalul unei directive;
* o acoladă `{` nu are pereche `}`;
* o directivă este scrisă greșit.

Corectați, apoi rulați din nou `sudo nginx -t`. Nu rulați `reload` până când testul nu trece.

### Modificarea nu apare în browser

* După modificarea **configurației**, ați rulat `sudo service nginx reload`?
* După modificarea unui **fișier HTML**, nu este nevoie de reload. Încercați **Ctrl + F5**, care ocolește memoria cache a browserului.

## Lab 2

### Apache nu pornește: `Address already in use`

Alt program folosește deja portul. Verificați cine:

```bash
sudo ss -tlnp
```

Verificați că ați modificat portul în **ambele** fișiere: `ports.conf` și `000-default.conf`.

### `AH00558: Could not reliably determine the server's fully qualified domain name`

Este doar un avertisment și nu împiedică pornirea lui Apache. Dacă vreți să dispară:

```bash
echo "ServerName localhost" | sudo tee /etc/apache2/conf-available/servername.conf
sudo a2enconf servername
sudo service apache2 reload
```

### `502 Bad Gateway`

Nginx funcționează, dar serverul către care trimite cererea nu răspunde. Verificați că Apache rulează:

```bash
service apache2 status
curl localhost:8080
```

### `/apache` fără `/` la final nu funcționează din browser

Când accesați `/apache`, Nginx vă redirecționează automat spre `/apache/`. În redirecționare, însă, Nginx scrie portul pe care îl cunoaște el (80), nu portul extern al containerului vostru, așa că browserul ajunge la o adresă greșită.

Scrieți adresa direct cu `/` la final. Pe un server obișnuit, unde porturile interne și externe coincid, problema nu apare.

Soluția definitivă: adăugați `absolute_redirect off;` în blocul `server`. Nginx va trimite doar calea (`/apache/`), iar browserul păstrează singur adresa și portul.

### `curl` în PowerShell dă o eroare despre parametrul `-H`

În PowerShell, `curl` este un alias pentru o altă comandă. Folosiți `curl.exe`.

### `duplicate upstream "echipa"` sau `conflicting server name`

Același nume a fost definit de două ori, de obicei pentru că un fișier a fost copiat sau o legătură din `sites-enabled` a fost creată de două ori. Verificați:

```bash
ls -l /etc/nginx/sites-enabled
grep -rn "echipa\|server_name" /etc/nginx/sites-enabled
```

## Lab 3

### `403 Forbidden` pentru un fișier care există

Verificați jurnalul de erori:

```bash
sudo tail -n 3 /var/log/nginx/error.log
```

* `Permission denied` → utilizatorul `www-data` nu poate citi fișierul. Rulați `sudo chmod 644 fisier`.
* `directory index ... is forbidden` → ați cerut un folder fără `index.html`, iar listarea este dezactivată.

### `htpasswd: command not found`

Comanda vine din pachetul `apache2-utils`, instalat odată cu Apache în Laboratorul 2. Dacă nu ați instalat Apache:

```bash
sudo apt install -y apache2-utils
```

### Parola corectă este refuzată

* Ați creat al doilea utilizator tot cu `-c`? Opțiunea suprascrie fișierul, iar primul utilizator a fost șters. Verificați cu `sudo cat /etc/nginx/.htpasswd`.
* Calea din `auth_basic_user_file` este aceeași cu cea a fișierului creat?

### Browserul nu mai cere parola, deși am schimbat-o

Browserul ține minte parola veche până la închidere. Folosiți o fereastră privată (incognito) sau închideți complet browserul.

### `400 The plain HTTP request was sent to HTTPS port`

Ați accesat portul HTTPS cu `http://`. Scrieți adresa cu `https://`.

### `SSL_ERROR_RX_RECORD_TOO_LONG` sau `ERR_SSL_PROTOCOL_ERROR`

Situația inversă: ați accesat cu `https://` un port pe care serverul vorbește HTTP simplu. Verificați că folosiți `PORT_HTTPS` și că blocul `server` conține `listen 443 ssl` (cu `ssl`).

### Avertismentul de securitate din browser

Este normal pentru un certificat auto-semnat. Conexiunea este criptată, dar browserul nu poate verifica identitatea serverului. Alegeți **Avansat → Continuați**.

### `tcpdump: ... Operation not permitted`

* Ați rulat comanda cu `sudo`?
* Dacă eroarea persistă, containerul nu are dreptul de a captura trafic. Anunțați cadrul didactic.

### `limit_req_zone directive is not allowed here`

Linia `limit_req_zone` trebuie pusă în `/etc/nginx/conf.d/limitare.conf`, nu în interiorul unui bloc `server` sau `location`. În blocul `location` se pune doar `limit_req zone=lent;`.

### Configurația nouă pare ignorată imediat după `reload`

După `reload`, Nginx termină cererile în curs cu configurația veche. Așteptați o secundă și încercați din nou.

## Lab 4

### `If-None-Match` primește tot `200`, nu `304`

Valoarea `ETag` trebuie copiată exact, **cu ghilimele**, iar antetul pus între apostrofuri: `-H 'If-None-Match: "6ac38068-1c"'`. Dacă ați modificat fișierul între timp, `ETag`-ul s-a schimbat.

### Dimensiunea este aceeași cu și fără gzip

* Pentru fișiere CSS sau JavaScript, verificați `/etc/nginx/conf.d/compresie.conf` și rulați `reload`.
* Fișierele foarte mici nu sunt comprimate. Testați cu fișierul mare din Lab 4.1.

### `duplicate directive "gzip_types"`

Directiva apare deja în altă parte. Căutați-o:

```bash
grep -rn gzip_types /etc/nginx
```

Păstrați-o într-un singur loc.

### `curl: (6) Could not resolve host: portofoliu.local`

Ați uitat `--resolve portofoliu.local:443:127.0.0.1`. Fără el, `curl` caută numele în DNS, unde nu există.

### `verifica.sh` spune că pagina principală nu este afișată

Răspunde alt site în locul celui nou. Verificați, pe rând:

* există legătura în `sites-enabled`? (`ls -l /etc/nginx/sites-enabled`)
* `server_name portofoliu.local;` este scris corect în **ambele** blocuri `server`?
* blocul HTTPS are `listen 443 ssl;` și `root /var/www/portofoliu;`?
* ați rulat `sudo nginx -t` și `sudo service nginx reload`?

### Pagina 404 proprie apare, dar `verifica.sh` spune `LIPSĂ`

Verificați că pagina se numește exact ca în `error_page` și că directiva este în blocul HTTPS, nu în cel de pe portul 80.
