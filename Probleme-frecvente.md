# Probleme frecvente

Căutați **simptomul**, adică ce vedeți, nu laboratorul. Pentru metoda generală, vedeți [Cum depanezi un server web](Depanare).

## Conectarea

### `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!`

Containerul a fost recreat și are altă amprentă SSH decât cea memorată de calculatorul vostru:

```bash
ssh-keygen -R "[IP]:PORT_SSH"
```

Conectați-vă din nou și răspundeți `yes`.

### `curl` în PowerShell dă o eroare despre parametrul `-H`

În PowerShell, `curl` este alt program. Folosiți `curl.exe`.

## Nu primesc niciun răspuns HTTP

### `Connection refused`

Niciun program nu ascultă pe acel port.

* Rulează serverul? `service nginx status`
* Ascultă pe portul pe care îl încercați? `sudo ss -tlnp`
* Ați activat site-ul (legătura din `sites-enabled`) și ați rulat `reload`?

### Serverul nu pornește: `Address already in use`

Alt program folosește deja portul:

```bash
sudo ss -tlnp
```

La Apache, portul apare în două fișiere: `ports.conf` și `000-default.conf`.

### `nginx -t` afișează o eroare

Mesajul indică fișierul și linia. Cauze frecvente: lipsește `;`, o acoladă nu are pereche, o directivă e scrisă greșit sau e pusă în locul greșit (de exemplu `upstream` sau `limit_req_zone` în interiorul unui `server`). Nu rulați `reload` până nu trece testul.

### `duplicate upstream` sau `conflicting server name`

Același nume e definit de două ori, de obicei într-un fișier copiat sau o legătură creată de două ori:

```bash
ls -l /etc/nginx/sites-enabled
```

## Răspunde, dar cu eroare

### `400 The plain HTTP request was sent to HTTPS port`

Ați accesat portul HTTPS cu `http://`. Folosiți `https://`.

### `SSL_ERROR_RX_RECORD_TOO_LONG`, `ERR_SSL_PROTOCOL_ERROR` sau `curl: (35)`

Invers: ați accesat cu `https://` un port care vorbește HTTP simplu. Verificați portul și că `listen 443` este urmat de `ssl`.

### `401 Unauthorized`

Zona cere parolă.

* Ați trimis utilizatorul și parola? (`curl -u utilizator:parola`)
* Parola corectă e refuzată? Dacă ați creat un al doilea utilizator tot cu `-c`, fișierul a fost suprascris. Verificați cu `sudo cat /etc/nginx/.htpasswd`.
* În browser, parola veche e ținută minte până la închidere. Folosiți o fereastră privată.

### `403 Forbidden`

Uitați-vă în jurnalul de erori: `sudo tail -n 3 /var/log/nginx/error.log`.

* `Permission denied` → `www-data` nu poate citi fișierul. Verificați cu `ls -l` și `namei -l`.
* `directory index ... is forbidden` → ați cerut un folder fără `index.html`.
* `access forbidden by rule` → o regulă `deny` blochează cererea.

### `404 Not Found`, deși fișierul există

* Cererea ajunge la site-ul corect? Verificați antetul `Host` și `server_name`.
* `root` din configurație indică folderul corect?
* În jurnalul de erori apare `stat() ... Permission denied`? Un folder de pe drum nu are drept de traversare (`x`). Verificați cu `namei -l`.
* Cu `proxy_pass`, cine a generat 404-ul? Verificați jurnalul serverului din spate.

### `405 Not Allowed`

Ați trimis date (`POST`) către un fișier static. Un server static nu are ce face cu ele.

### `429 Too Many Requests` sau `503 Service Unavailable` la cereri repetate

Ați atins limita de cereri (`limit_req`). Este comportamentul dorit. În jurnalul de erori apare `limiting requests`.

### `502 Bad Gateway`

Nginx funcționează, dar serverul din spate nu răspunde. Testați-l direct:

```bash
curl -v http://localhost:8080
service apache2 status
```

## Răspunde, dar nu ce aștept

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
