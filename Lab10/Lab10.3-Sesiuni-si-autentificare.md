# 3. Sesiuni și autentificare

**Obiectiv:** protejați panoul de administrare cu o parolă, folosind o sesiune PHP, și vedeți unde stau datele sesiunii și ce trebuie păzit.

## 1. Ideea

Un cookie e scris de browser, deci nu dovedește nimic. Ce poate face serverul: să țină **el** informația („acest vizitator a dat parola corectă”) și să-i dea browserului doar un **număr de ordine**, lung și aleatoriu, imposibil de ghicit.

| Cookie obișnuit | Sesiune |
| --------------- | ------- |
| valoarea stă în browser: `admin=da` | valoarea stă **pe server**: `admin = true` |
| vizitatorul o poate schimba | vizitatorul are doar cheia: `PHPSESSID=k3j9...` |
| oricine poate scrie `admin=da` | o cheie validă se obține doar de la server, după parola corectă |

PHP face toată această muncă: `session_start()` citește cookie-ul `PHPSESSID` (sau creează unul nou), iar tabloul **`$_SESSION`** e păstrat pe server, separat pentru fiecare vizitator.

## 2. Parola

Parola nu se păstrează niciodată în clar în cod. Se păstrează un **hash**, rezultatul unei funcții care nu poate fi inversată. Generați hash-ul parolei `cafea-buna`:

```bash
php -r 'echo password_hash("cafea-buna", PASSWORD_DEFAULT), "\n";'
```

Rulați comanda de două ori.

**Predicție:** veți obține același rezultat?

<details>
<summary>Ce se întâmplă</summary>

Nu. Rezultatul începe de fiecare dată cu `$2y$10$`, dar restul diferă:

```text
$2y$10$AzL5v1rYHMFRqnLF8.l3tOziJu3UOcfpMx0xiSWWSJ1cDGW.1iaiq
```

* `$2y$` înseamnă **bcrypt**, același algoritm ca la `htpasswd -B` din [Lab 3.2](Lab3.2-Autentificare);
* `10` e „costul”: cât de lent e calculul, intenționat, ca un atacator să nu poată încerca miliarde de parole pe secundă;
* urmează o **sare** (*salt*) aleatorie, diferită de fiecare dată, apoi hash-ul propriu-zis.

Datorită sării, doi utilizatori cu aceeași parolă au hash-uri diferite. `password_verify` citește sarea din hash și verifică parola corect.

</details>

Creați `parti/config.php` și lipiți hash-ul **vostru**:

```php
<?php
// Hash-ul parolei de administrator, generat cu password_hash().
// Ghilimele simple: în ghilimele duble, PHP ar încerca să înlocuiască $2y, $10... ca variabile.
const PAROLA_ADMIN = 'LIPITI-AICI-HASH-UL';
```

> [!WARNING]
> Ghilimelele **simple** sunt obligatorii. În ghilimele duble, PHP ar citi `$2y` ca pe o variabilă, iar hash-ul ar fi stricat. Vă amintiți [Lab 8.2](Lab8.2-Primele-instructiuni).

**Întrebare:** de ce hash și nu parola în clar? Gândiți-vă la [Lab 8.1](Lab8.1-PHP-pe-server), când browserul a descărcat codul sursă.

## 3. Pornirea sesiunii

În `parti/functii.php`:

```php
// Lab 10: pornește sesiunea
function pornesteSesiunea()
{
    session_start();
}
```

Deocamdată funcția are o singură linie. La pasul 7 veți vedea de ce merită să fie o funcție.

## 4. Pagina de autentificare

Creați `admin/login.php`:

```php
<?php
require '../parti/functii.php';
require '../parti/config.php';
pornesteSesiunea();

$eroare = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (password_verify($_POST['parola'] ?? '', PAROLA_ADMIN)) {
        session_regenerate_id(true);
        $_SESSION['admin'] = true;
        header('Location: rezervari.php');
        exit;
    }
    $eroare = 'Parolă greșită.';
}

$titlu = 'Autentificare | Boabe';
$pagina = '';
require '../parti/antet.php';
?>
    <main>
        <h1>Panoul de administrare</h1>

<?php if ($eroare !== ''): ?>
        <p class="erori"><?= e($eroare) ?></p>
<?php endif; ?>

        <form action="login.php" method="post">
            <p>
                <label for="parola">Parolă</label>
                <input type="password" id="parola" name="parola" required>
            </p>
            <button type="submit">Intră</button>
        </form>
    </main>

<?php require '../parti/subsol.php'; ?>
```

Pagina face două lucruri, după metodă:

* **GET** (deschideți pagina): afișează formularul;
* **POST** (trimiteți formularul): dacă parola e corectă, notează în sesiune `admin = true` și trimite la panou; altfel, afișează din nou formularul, cu eroare.

`session_regenerate_id(true)` schimbă cheia sesiunii chiar în momentul autentificării. Dacă cineva ar fi reușit să vă „împrumute” o cheie înainte (de exemplu, printr-un link care o conține), după autentificare acea cheie nu mai e bună.

## 5. Protejarea panoului

Creați `parti/doar-admin.php`:

```php
<?php
// Se include la începutul fiecărei pagini de administrare.
// Cine nu s-a autentificat e trimis la login.php.
pornesteSesiunea();

if (empty($_SESSION['admin'])) {
    header('Location: login.php');
    exit;
}
```

`empty(...)` e adevărat dacă valoarea lipsește sau e goală. În `admin/rezervari.php`, chiar sub `require '../parti/functii.php';`:

```php
require '../parti/doar-admin.php';
```

Și ieșirea din panou, `admin/iesire.php`:

```php
<?php
require '../parti/functii.php';
pornesteSesiunea();

$_SESSION = [];
session_destroy();

header('Location: login.php');
exit;
```

În `admin/rezervari.php`, sub `<h1>`:

```html
        <p><a href="iesire.php">Ieșire din panou</a></p>
```

Testați tot drumul:

1. `http://IP:PORT_SITE/admin/rezervari.php` → ajungeți la autentificare;
2. o parolă greșită → „Parolă greșită.”;
3. `cafea-buna` → lista rezervărilor;
4. **Ieșire din panou** → din nou la autentificare; încercați apoi adresa panoului direct.

## 6. Experiment: unde e sesiunea?

Autentificați-vă. În DevTools → **Application → Cookies** vedeți un singur cookie nou: `PHPSESSID`, cu o valoare lungă și aleatorie. Nicăieri nu scrie `admin`.

Pe server:

```bash
sudo ls -l /var/lib/php/sessions/
```

Fiecare sesiune e un fișier `sess_` + cheia din cookie. Găsiți-l pe al vostru (aceeași valoare ca în DevTools) și afișați-l:

```bash
sudo cat /var/lib/php/sessions/sess_CHEIA_VOASTRA
```

```text
admin|b:1;
```

Adică `$_SESSION['admin']` e un boolean (`b`) cu valoarea `1` (adevărat). Fișierele aparțin lui `www-data` și au permisiunile `-rw-------`: nici voi nu le puteți citi fără `sudo`.

Acum schimbați în DevTools o literă din valoarea `PHPSESSID` și reîncărcați panoul.

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

Ajungeți la autentificare. Nu există nicio sesiune cu cheia nouă, deci `$_SESSION['admin']` nu există. Vizitatorul poate schimba cheia, dar nu poate schimba ce e scris pe server.

</details>

## 7. Experiment: cheia sesiunii

Autentificați-vă din nou și copiați valoarea `PHPSESSID` din DevTools. Apoi, din terminal:

```bash
curl -s -b "PHPSESSID=CHEIA_COPIATA" localhost/admin/rezervari.php | grep "rezervări,"
```

**Predicție:** `curl` nu a dat nicio parolă. Ce primește?

<details>
<summary>Ce se întâmplă</summary>

Lista rezervărilor. Pentru server, **cine are cheia e administratorul**. De aceea cheia trebuie păzită:

* **HTTPS** ([Lab 3.3](Lab3.3-HTTPS)), ca nimeni să nu o poată citi din rețea;
* **un script XSS nu trebuie să o poată citi.** Vă amintiți [Lab 9.2](Lab9.2-XSS): un script injectat poate citi cookie-urile.

</details>

Verificați a doua problemă. În DevTools → **Console**, scrieți:

```js
document.cookie
```

Apare și `PHPSESSID`. Un script XSS ar putea-o citi și trimite oriunde.

Modificați funcția din `parti/functii.php`:

```php
// Lab 10: pornește sesiunea, cu un cookie pe care JavaScript nu îl poate citi
function pornesteSesiunea()
{
    session_set_cookie_params(['httponly' => true, 'samesite' => 'Lax']);
    session_start();
}
```

| Opțiune | Ce face |
| ------- | ------- |
| `httponly` | browserul trimite cookie-ul la server, dar JavaScript din pagină nu îl poate citi |
| `samesite => Lax` | browserul nu trimite cookie-ul în cererile POST pornite de **alte** site-uri. Altfel, un site străin ar putea trimite, în numele vostru, un formular către panoul vostru |

O singură modificare, iar toate paginile care folosesc sesiunea au noile reguli: de aceea ați scris o funcție la pasul 3.

Ieșiți, autentificați-vă din nou și scrieți iar `document.cookie` în consolă. În **Application → Cookies**, coloana **HttpOnly** a lui `PHPSESSID` e bifată.

## 8. Experiment: lipsa lui `exit`

În `parti/doar-admin.php`, ștergeți linia `exit;`. Ieșiți din panou, apoi deschideți în browser `admin/rezervari.php`.

**Predicție:** panoul e încă protejat?

<details>
<summary>Ce se întâmplă</summary>

În browser pare protejat: ajungeți la autentificare. Dar uitați-vă cu `curl`:

```bash
curl -i localhost/admin/rezervari.php
```

```text
HTTP/1.1 302 Found
Location: login.php
...
<p>6 rezervări, 18 persoane.</p>
```

Răspunsul are `302` și `Location`, dar **și tabelul cu toate rezervările**. `header('Location: ...')` e doar o rugăminte către browser: „mergi în altă parte”. Browserul o respectă și nu afișează conținutul, dar programul PHP a mers mai departe și a trimis tot. `curl` nu urmează automat redirecționările, deci afișează conținutul.

</details>

Puneți `exit;` la loc și verificați din nou cu `curl -i`. După `header('Location: ...')`, **mereu** `exit`.

## Checkpoint

* Unde stă `$_SESSION['admin']`? Ce stă în browser?
* De ce parola se păstrează ca hash? De ce două hash-uri ale aceleiași parole diferă?
* Ce poate face cineva care v-a furat valoarea `PHPSESSID`? Cum o protejați?
* Ce face `httponly`?
* De ce `exit` după `header('Location: ...')` e obligatoriu?

**Pasul următor:** [4. Limitele unui fișier](Lab10.4-Limitele-fisierelor)
