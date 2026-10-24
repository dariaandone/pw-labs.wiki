# 4. Cerere și răspuns

**Obiectiv:** observați o cerere HTTP și răspunsul serverului, atât în terminal, cât și în jurnalul Nginx.

Când un client, cum ar fi un browser, solicită o pagină, trimite o **cerere HTTP** către server. Serverul procesează cererea și trimite un **răspuns HTTP**.

În această secțiune veți observa aceste cereri și răspunsuri direct în terminal.

## Toată conversația

Până acum ați văzut doar răspunsul serverului. Cu opțiunea `-v` (verbose), `curl` arată toată conversația:

```bash
curl -v localhost
```

| Liniile care încep cu | Ce reprezintă                                 |
| --------------------- | --------------------------------------------- |
| `*`                   | Informații de la `curl`: conexiune, adresă, port |
| `>`                   | Cererea trimisă de `curl` către server        |
| `<`                   | Antetele răspunsului primit de la server      |
| fără prefix           | Conținutul răspunsului (pagina)              |

Identificați în rezultat:

* la ce adresă și pe ce port s-a conectat `curl`;
* metoda și adresa cerută (`GET /`);
* codul de răspuns;
* programul care a răspuns (antetul `Server`).

`curl -v` va fi instrumentul vostru principal de depanare în toate laboratoarele.

## Antetele răspunsului

### 1. Cereți doar antetele

Executați:

```bash
curl -I localhost
```

Veți vedea un răspuns asemănător cu:

```text
HTTP/1.1 200 OK
Server: nginx
Content-Type: text/html
```

`200 OK` indică faptul că cererea a fost procesată cu succes.

`Server: nginx` indică faptul că răspunsul a fost generat de Nginx.

### 2. Cereți o pagină care nu există

**Predicție:** ce cod de răspuns veți primi? Va mai apărea linia `Server: nginx`?

Executați:

```bash
curl -I http://localhost/nu-exista
```

De această dată veți primi:

```text
HTTP/1.1 404 Not Found
```

Serverul funcționează, dar resursa solicitată nu există.

## Codurile de răspuns

| Cod          | Semnificație                       |
| ------------ | ---------------------------------- |
| `200`        | Cererea a fost procesată cu succes |
| `301`, `302` | Redirecționare către o altă adresă |
| `403`        | Accesul la resursă este interzis   |
| `404`        | Resursa solicitată nu există       |
| `500`        | A apărut o eroare pe server        |

Nu este necesar să memorați toate codurile HTTP. În acest laborator sunt importante în special `200` și `404`.

## Jurnalul Nginx

Nginx înregistrează cererile primite în:

```text
/var/log/nginx/access.log
```

### 3. Urmăriți jurnalul în timp real

Executați:

```bash
sudo tail -f /var/log/nginx/access.log
```

Terminalul va rămâne deschis și va afișa noile cereri pe măsură ce acestea apar.

**Lăsați acest terminal deschis.**

### 4. Generați cereri

În browser, accesați:

```text
http://IP:PORT_SITE
```

Reîmprospătați pagina de câteva ori folosind **F5**.

Apoi accesați:

```text
http://IP:PORT_SITE/nu-exista
```

În terminal ar trebui să apară câte o linie pentru fiecare cerere.

### 5. Opriți urmărirea jurnalului

Apăsați:

**Ctrl + C**

pentru a opri comanda `tail -f`.

## Cum se citește o linie din jurnal

O linie din `access.log` poate arăta astfel:

```text
172.17.0.1 - - [03/Oct/2026:10:15:32 +0000] "GET / HTTP/1.1" 200 615 "-" "Mozilla/5.0 ..."
```

| Parte                          | Ce înseamnă                                       |
| ------------------------------ | ------------------------------------------------- |
| `172.17.0.1`                   | Adresa de la care Nginx vede cererea              |
| `[03/Oct/2026:10:15:32 +0000]` | Data și ora cererii                               |
| `GET / HTTP/1.1`               | Metoda HTTP, resursa solicitată și versiunea HTTP |
| `200`                          | Codul de răspuns                                  |
| `615`                          | Dimensiunea răspunsului, în octeți                |
| `Mozilla/5.0 ...`              | Informații despre client/browser                  |

În exemplul de mai sus:

* `GET` este metoda HTTP;
* `/` reprezintă pagina principală;
* `HTTP/1.1` este versiunea protocolului;
* `200` indică un răspuns cu succes.

> [!NOTE]
> Adresa IP afișată în jurnal pentru cererile din browser poate fi o adresă internă Docker, de exemplu `172.x.x.x`. Cererea trece prin Docker înainte să ajungă la Nginx.

## Întrebări

* Comparați `curl localhost`, `curl -I localhost` și `curl -v localhost`. Ce informație vedeți cu fiecare și ce lipsește?

* Ce cod de răspuns ați primit pentru pagina principală?
* Ce cod de răspuns ați primit pentru `/nu-exista`?
* Ați observat o cerere pentru `favicon.ico`? De ce credeți că browserul solicită această resursă?
* Ce adresă apare în jurnal pentru cererile făcute cu `curl localhost`?
* Ce adresă apare pentru cererile făcute din browser?

**Pasul următor:** [5. Pagina dumneavoastră](Lab1/Lab1.5-Pagina-ta)
