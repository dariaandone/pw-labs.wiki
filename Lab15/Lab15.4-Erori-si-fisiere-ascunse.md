# 4. Erori și fișiere ascunse

**Obiectiv:** faceți site-ul să răspundă politicos când MySQL nu merge și blocați accesul din browser la fișierele cu parole.

## 1. Experiment: MySQL oprit

Opriți serverul MySQL:

```bash
sudo service mysql stop
```

Deschideți pe rând pagina principală, meniul și panoul.

**Predicție:** ce pagini merg?

<details>
<summary>Ce se întâmplă</summary>

Pagina principală și contactul merg: nu folosesc baza de date. Meniul și panoul dau `500`, cu o pagină goală. În jurnal:

```text
PHP Fatal error:  Uncaught PDOException: SQLSTATE[HY000] [2002] No such file or directory
```

`2002` e eroarea din [Lab 11.1](Lab11.1-Serverul-MySQL): nu ascultă nimeni la socketul MySQL.

</details>

Un vizitator nu are ce face cu o pagină goală. Nici nu știe dacă a greșit el sau site-ul.

## 2. Un mesaj pentru vizitator

În `parti/functii.php`, puneți crearea conexiunii într-un bloc `try`. Funcția `db()` devine:

```php
// Lab 15: conexiunea la baza de date, creată o singură dată pe pagină
function db()
{
    static $pdo = null;
    if ($pdo === null) {
        require_once __DIR__ . '/config.php';
        try {
            $pdo = new PDO(
                'mysql:host=localhost;dbname=' . DB_NUME . ';charset=utf8mb4',
                DB_UTILIZATOR,
                DB_PAROLA,
                [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                ]
            );
        } catch (PDOException $eroare) {
            // Detaliile merg în jurnal, vizitatorul primește un mesaj scurt
            error_log('Conectarea la MySQL a eșuat: ' . $eroare->getMessage());
            http_response_code(503);
            exit('Site-ul nu este disponibil acum. Reveniți în câteva minute.');
        }
    }
    return $pdo;
}
```

| Cod | Ce face |
| --- | ------- |
| `try { ... }` | încearcă să ruleze blocul |
| `catch (PDOException $eroare) { ... }` | dacă în bloc apare o eroare PDO, programul nu se oprește, ci sare aici. `$eroare` conține detaliile |
| `$eroare->getMessage()` | textul erorii, de exemplu `SQLSTATE[HY000] [2002] ...` |
| `error_log(...)` | scrie un mesaj în jurnalul de erori |
| `503` | *Service Unavailable*: serviciul nu e disponibil acum, dar va fi. Diferit de `500`, care înseamnă o greșeală în program |

Reîncărcați meniul:

```bash
curl -i localhost/meniu.php
```

```text
HTTP/1.1 503 Service Unavailable
...
Site-ul nu este disponibil acum. Reveniți în câteva minute.
```

Vizitatorul primește o propoziție. Voi primiți detaliile, în jurnal. Mesajul de eroare al MySQL nu ajunge niciodată în browser: el poate conține numele bazei, al utilizatorului, al serverului.

Porniți MySQL la loc:

```bash
sudo service mysql start
```

## 3. Experiment: fișierul cu parola

`parti/config.php` conține acum parola utilizatorului MySQL. Încercați să-l deschideți din browser sau din terminal:

```bash
curl -i localhost/parti/config.php
```

**Predicție:** ce primiți?

<details>
<summary>Ce se întâmplă</summary>

`200 OK` și o pagină goală. Nginx a trimis fișierul la PHP-FPM, care l-a rulat. Fișierul doar definește constante, fără să afișeze nimic.

Parola nu s-a văzut, dar **numai** pentru că PHP-FPM a rulat fișierul. În [Lab 8.1](Lab8.1-PHP-pe-server), înainte de legătura dintre Nginx și PHP, browserul descărca fișierele `.php` cu tot cu cod. O greșeală de configurare, o actualizare, un `location` șters din greșeală, și parola ajunge la oricine o cere.

</details>

Fișierele din `parti/` nu sunt pagini. Nu au de ce să fie accesibile din browser. Blocați tot folderul.

## 4. Blocarea folderului `parti/`

Deschideți configurația Nginx:

```bash
sudo nano /etc/nginx/sites-available/default
```

Adăugați, înaintea blocului `location ~ \.php$`:

```nginx
    location /parti/ {
        deny all;
    }
```

Testați și aplicați:

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/parti/
curl -I localhost/parti/config.php
```

**Predicție:** ce cod primesc cele două adrese?

<details>
<summary>Ce se întâmplă</summary>

`403` pentru `/parti/`, dar **tot `200`** pentru `/parti/config.php`.

Nginx alege `location`-ul în doi pași:

1. caută `location`-ul obișnuit cel mai lung care se potrivește cu adresa: `/parti/`. Îl ține minte;
2. verifică apoi `location`-urile cu expresii regulate (`~`). `\.php$` se potrivește cu `config.php` și **câștigă**.

Deci `/parti/config.php` merge tot la PHP-FPM, iar `deny all` nu se aplică.

</details>

Adăugați `^~` înainte de cale:

```nginx
    location ^~ /parti/ {
        deny all;
    }
```

`^~` îi spune lui Nginx: dacă adresa începe cu `/parti/`, folosește acest bloc și **nu mai verifica** expresiile regulate.

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/parti/config.php
curl -I localhost/meniu.php
```

Acum `403` pentru `config.php` și `200` pentru meniu. Paginile includ în continuare fișierele din `parti/`: `require` citește fișierul direct de pe disc, nu trece prin Nginx.

> [!IMPORTANT]
> În Tema 2, cerința S3 cere exact asta pentru folderul `inc/`: `curl -I` pe fișierul de conexiune trebuie să dea `403` sau `404`, nu `200`. Fără `^~`, fișierele `.php` din folder rămân accesibile.

## Checkpoint

* Ce vede vizitatorul când MySQL e oprit? Ce vedeți voi, în jurnal?
* Ce fac `try` și `catch`?
* De ce mesajul de eroare al MySQL nu se afișează în browser?
* De ce `/parti/config.php` dădea `200`, deși folderul era blocat?
* Ce face `^~` într-un `location`?

**Pasul următor:** [Provocări opționale](Lab15-Provocari)

**Laboratorul următor:** [Laborator 16: Pregătire](Lab16.0-Pregatire)
