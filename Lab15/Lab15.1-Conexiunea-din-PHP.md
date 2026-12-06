# 1. Conexiunea din PHP

**Obiectiv:** conectați programele PHP la MySQL cu utilizatorul aplicației și citiți primul rezultat dintr-un tabel.

## 1. Cine vorbește cu cine

```text
Browser ──HTTP──▶ Nginx ──▶ PHP-FPM ──SQL──▶ MySQL
                              │
                    rulează meniu.php,
                    care trimite SELECT
                    și primește rânduri
```

Până acum, voi erați cei care scriau comenzi SQL, în terminal. De azi, le scrie programul PHP. Rezultatul nu mai apare într-un tabel desenat cu `+---+`, ci într-un tablou PHP, cu care faceți ce ați învățat în Laboratoarele 8–10.

PHP vorbește cu MySQL prin **PDO** (*PHP Data Objects*), o parte a limbajului care știe să lucreze cu mai multe baze de date. Pachetul `php-mysql`, instalat de script, adaugă partea pentru MySQL. Verificați:

```bash
php -m | grep -i pdo
```

```text
PDO
pdo_mysql
```

## 2. Datele de conectare

Programul are nevoie de numele bazei, de utilizator și de parolă. Le puneți lângă hash-ul parolei de administrator, în `parti/config.php`. Adăugați la sfârșitul fișierului:

```php
// Lab 15: conectarea la MySQL, cu utilizatorul aplicației din Lab 14.3
const DB_NUME = 'cafenea';
const DB_UTILIZATOR = 'boabe_app';
const DB_PAROLA = 'Cafea-Buna-2026';
```

Utilizatorul e `boabe_app`, nu `root`: în [Lab 14.3](Lab14.3-Utilizatorul-aplicatiei) ați văzut de ce.

## 3. Funcția `db()`

Adăugați la sfârșitul fișierului `parti/functii.php`:

```php
// Lab 15: conexiunea la baza de date, creată o singură dată pe pagină
function db()
{
    static $pdo = null;
    if ($pdo === null) {
        require_once __DIR__ . '/config.php';
        $pdo = new PDO(
            'mysql:host=localhost;dbname=' . DB_NUME . ';charset=utf8mb4',
            DB_UTILIZATOR,
            DB_PAROLA,
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            ]
        );
    }
    return $pdo;
}
```

| Cod | Ce face |
| --- | ------- |
| `new PDO(...)` | deschide conexiunea la MySQL |
| `'mysql:host=localhost;dbname=...;charset=utf8mb4'` | la ce server, la ce bază și cu ce codificare. `utf8mb4`, ca diacriticele să ajungă întregi, la fel ca în [Lab 11](Lab11.0-Pregatire) |
| `ERRMODE_EXCEPTION` | o comandă SQL greșită oprește programul cu o eroare clară, în loc să meargă mai departe în tăcere |
| `FETCH_ASSOC` | fiecare rând vine ca tablou cu nume de coloane: `$rand['nume']`, ca în [Lab 8.3](Lab8.3-Tablouri-si-bucle) |
| `static $pdo` | o variabilă care **ține minte** valoarea între apelurile funcției. Prima dată e `null`, iar funcția deschide conexiunea. Data următoare, o refolosește |
| `require_once __DIR__ . '/config.php'` | include `config.php` doar dacă nu a fost deja inclus. `__DIR__` e folderul fișierului curent, `parti/` |

O pagină poate cere `db()` de zece ori, dar conexiunea se deschide o singură dată.

## 4. Prima interogare din PHP

Creați `~/site/test-db.php`:

```php
<?php
require 'parti/functii.php';

$rand = db()->query('SELECT COUNT(*) AS cate FROM rezervari')->fetch();

echo '<pre>';
var_dump($rand);
echo '</pre>';
echo '<p>Rezervări în baza de date: ' . $rand['cate'] . '</p>';
```

Deschideți `http://IP:PORT_SITE/test-db.php`.

```text
array(1) {
  ["cate"]=>
  int(48)
}

Rezervări în baza de date: 48
```

| Cod | Ce face |
| --- | ------- |
| `db()->query('SELECT ...')` | trimite comanda la MySQL. `->` folosește o funcție a obiectului PDO |
| `->fetch()` | ia **următorul rând** din rezultat, ca tablou |
| `AS cate` | numele coloanei, ca să puteți scrie `$rand['cate']` în loc de `$rand['COUNT(*)']` |

## 5. Experiment: ce tip au valorile?

Schimbați comanda din `test-db.php`:

```php
$rand = db()->query('SELECT nume, pret, disponibil FROM produse LIMIT 1')->fetch();
```

**Predicție:** ce tip PHP are `pret`, coloana `DECIMAL(6,2)`?

<details>
<summary>Ce se întâmplă</summary>

```text
array(3) {
  ["nume"]=>
  string(8) "Espresso"
  ["pret"]=>
  string(5) "10.00"
  ["disponibil"]=>
  int(1)
}
```

Numerele întregi vin ca `int`, dar `DECIMAL` vine ca **text**: `"10.00"`. PHP nu are un tip care să păstreze exact zecimalele, așa că MySQL le trimite ca text, ca să nu piardă nimic ([Lab 11.3](Lab11.3-Tipuri-de-date)). Veți vedea efectul pe pagina meniului.

</details>

## 6. Experiment: parola greșită

În `parti/config.php`, schimbați o literă din `DB_PAROLA`. Reîncărcați `test-db.php`.

**Predicție:** ce vede vizitatorul? Ce scrie în jurnal?

<details>
<summary>Ce se întâmplă</summary>

Browserul primește `500` și o pagină goală. În jurnalul de erori:

```text
PHP Fatal error:  Uncaught PDOException: SQLSTATE[HY000] [1045] Access denied for user 'boabe_app'@'localhost' (using password: YES) in /home/student/site/parti/functii.php:61
#0 /home/student/site/parti/functii.php(61): PDO->__construct()
```

E aceeași eroare `1045` ca în terminal, la [Lab 14.3](Lab14.3-Utilizatorul-aplicatiei). Parola nu apare în jurnal: PHP o ascunde intenționat.

</details>

Puneți parola corectă la loc și verificați că `test-db.php` merge din nou.

Ștergeți `test-db.php`: a fost doar pentru încercări.

```bash
rm ~/site/test-db.php
```

## Checkpoint

* Ce este PDO? Ce pachet adaugă partea pentru MySQL?
* De ce se conectează site-ul cu `boabe_app`, nu cu `root`?
* Ce face `static $pdo` în funcția `db()`?
* Ce face `fetch()`? Cum arată un rând?
* De ce `pret` vine ca text?

**Pasul următor:** [2. Meniul din baza de date](Lab15.2-Meniul-din-baza-de-date)
