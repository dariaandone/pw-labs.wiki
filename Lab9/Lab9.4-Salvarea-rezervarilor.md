# 4. Salvarea rezervărilor

**Obiectiv:** salvați rezervările corecte într-un fișier, într-un loc unde programul are voie să scrie și unde vizitatorii nu pot ajunge. Apoi rezolvați problema rezervărilor dublate la reîmprospătare.

## 1. Un fișier CSV

Până la laboratorul de MySQL, rezervările stau într-un fișier text, câte o rezervare pe linie, cu valorile despărțite prin virgulă. Formatul se numește **CSV** (*comma-separated values*) și se deschide și în Excel:

```text
"2026-11-24 14:05:12",2026-11-28,18:00,2,terasa,"Ana Popescu",0722123456,,,,nu
```

PHP are funcții gata făcute pentru CSV: `fputcsv` scrie o linie, `fgetcsv` citește una. Ele pun singure ghilimele acolo unde un text conține virgule.

## 2. Salvarea în folderul site-ului

În `rezerva.php`, înlocuiți `echo 'Datele sunt corecte.';` cu:

```php
// 4. Datele sunt bune: adaugam un rand la sfarsitul fisierului
$rand = [date('Y-m-d H:i:s'), $data, $ora, $persoane, $zona, $nume, $telefon, $email, $ocazie, $mesaj, $newsletter];

$fisier = fopen('rezervari.csv', 'a');
fputcsv($fisier, $rand);
fclose($fisier);

echo 'Rezervarea a fost salvată.';
```

| Cod | Ce face |
| --- | ------- |
| `fopen('rezervari.csv', 'a')` | deschide fișierul pentru adăugare (`a`, *append*): scrie la sfârșit; dacă fișierul nu există, îl creează |
| `fputcsv($fisier, $rand)` | scrie tabloul `$rand` ca o linie CSV |
| `fclose($fisier)` | închide fișierul |

Prima valoare din rând e momentul în care s-a făcut rezervarea.

Trimiteți o rezervare corectă din formular.

**Predicție:** unde va apărea fișierul `rezervari.csv`? Va apărea?

<details>
<summary>Ce se întâmplă</summary>

`500`. În jurnal:

```text
PHP Warning:  fopen(rezervari.csv): Failed to open stream: Permission denied
PHP Fatal error:  Uncaught TypeError: fputcsv(): Argument #1 ($stream) must be of type resource, false given
```

Programul a încercat să creeze `rezervari.csv` în folderul paginii, `~/site`. Dar codul îl rulează `www-data` ([Lab 8.1](Lab8.1-PHP-pe-server)), iar `~/site` e al vostru:

```bash
ls -ld ~/site
```

`drwxr-xr-x student student`: doar `student` are `w`. A doua eroare e o consecință a primei: `fopen` a întors `false`, iar `fputcsv` nu are în ce să scrie.

</details>

## 3. Experiment: drept de scriere pentru toți

Prima idee care vine în minte e „dau drept de scriere tuturor”:

```bash
chmod o+w ~/site
```

Trimiteți din nou rezervarea. Merge. Acum deschideți în browser:

```text
http://IP:PORT_SITE/rezervari.csv
```

**Întrebare:** cine mai poate deschide această adresă? Ce date vede?

<details>
<summary>Răspuns</summary>

Oricine. Fișierul e în folderul site-ului, deci Nginx îl trimite oricui îl cere: numele și telefoanele tuturor clienților. Numele `rezervari.csv` e ușor de ghicit, iar programele automate încearcă exact astfel de nume. E aceeași problemă ca fișierele uitate în folderul site-ului din [Laboratorul 3](Lab3.1-Permisiuni).

Și mai e o problemă: `www-data` poate acum scrie **oriunde** în `~/site`, deci și în fișierele PHP. O greșeală într-un program PHP i-ar putea permite unui atacator să-și pună propriul cod pe site.

</details>

Anulați imediat:

```bash
chmod o-w ~/site
rm ~/site/rezervari.csv
```

## 4. Un folder pentru date, în afara site-ului

Datele stau **lângă** site, nu în el: în `~/date`, unde nicio adresă din browser nu poate ajunge, pentru că `root`-ul lui Nginx e `~/site`.

```bash
mkdir ~/date
sudo chgrp www-data ~/date
chmod 770 ~/date
ls -ld ~/date
```

| Comandă | Ce face |
| ------- | ------- |
| `sudo chgrp www-data ~/date` | grupul folderului devine `www-data` (doar `root` poate da un fișier altui grup din care nu faceți parte) |
| `chmod 770 ~/date` | `rwx` pentru proprietar (`student`) și grup (`www-data`), nimic pentru ceilalți |

Rezultatul: `drwxrwx--- student www-data`. Voi și PHP puteți scrie în folder, nimeni altcineva nu poate nici măcar să se uite în el.

Calea fișierului o puneți **o singură dată**, în `parti/functii.php`, ca **constantă**, o valoare care nu se schimbă:

```php
// Lab 9: fisierul cu rezervari, in afara folderului site-ului
const FISIER_REZERVARI = '/home/student/date/rezervari.csv';
```

În `rezerva.php`:

```php
$fisier = fopen(FISIER_REZERVARI, 'a');
```

Trimiteți o rezervare, apoi:

```bash
cat ~/date/rezervari.csv
ls -l ~/date
```

Fișierul aparține lui `www-data`, care l-a creat. Voi îl puteți citi, pentru că are `r` pentru ceilalți.

## 5. Experiment: F5 după trimitere

După ce apare „Rezervarea a fost salvată.”, apăsați **F5**.

**Predicție:** ce vă întreabă browserul? Ce se întâmplă dacă acceptați?

<details>
<summary>Ce se întâmplă</summary>

Browserul întreabă dacă vreți să **retrimiteți** formularul (*Confirm Form Resubmission*). Dacă acceptați, cererea POST se repetă, deci rezervarea se salvează a doua oară:

```bash
wc -l ~/date/rezervari.csv
```

Ați văzut întrebarea în [Lab 7.3](Lab7.3-GET-si-POST). Atunci nu avea consecințe, acum dublează rezervări.

</details>

## 6. Post/Redirect/Get

Soluția standard: după ce salvează, programul nu afișează nimic, ci trimite browserul la altă pagină. Înlocuiți `echo 'Rezervarea a fost salvată.';` cu:

```php
// 5. Trimitem browserul la pagina de multumire (Post/Redirect/Get)
header('Location: multumim.php');
exit;
```

```mermaid
sequenceDiagram
    participant B as Browser
    participant S as Server
    B->>S: POST /rezerva.php (datele)
    Note over S: verifică, salvează
    S->>B: 302, Location: multumim.php
    B->>S: GET /multumim.php
    S->>B: 200, pagina de mulțumire
```

Ultima cerere a browserului e acum un GET simplu. F5 repetă doar acel GET: pagina de mulțumire se reîncarcă, fără să se salveze nimic.

Verificați: trimiteți o rezervare, apăsați F5 de câteva ori, apoi `wc -l ~/date/rezervari.csv`. În DevTools → **Network** (bifați **Preserve log**) vedeți cele două cereri: `rezerva.php` cu `302` și `multumim.php` cu `200`.

<details>
<summary><code>rezerva.php</code> complet</summary>

```php
<?php
// Primeste formularul de rezervare: verifica datele, le salveaza, trimite la pagina de multumire
require 'parti/functii.php';

// Aici se ajunge doar prin trimiterea formularului
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: rezervare.php');
    exit;
}

// 1. Citim datele. Daca un camp lipseste, ?? pune in loc un text gol.
$nume     = trim($_POST['nume'] ?? '');
$telefon  = trim($_POST['telefon'] ?? '');
$email    = trim($_POST['email'] ?? '');
$data     = $_POST['data'] ?? '';
$ora      = $_POST['ora'] ?? '';
$persoane = $_POST['persoane'] ?? '';
$zona     = $_POST['zona'] ?? '';
$ocazie   = $_POST['ocazie'] ?? '';
$mesaj    = trim($_POST['mesaj'] ?? '');
$newsletter = isset($_POST['newsletter']) ? 'da' : 'nu';

// 2. Verificam fiecare camp, cu aceleasi reguli ca in formular
$erori = [];

if ($nume === '' || mb_strlen($nume) > 100) {
    $erori[] = 'Scrieți numele (cel mult 100 de caractere).';
}
if (!preg_match('/^0[0-9]{9}$/', $telefon)) {
    $erori[] = 'Telefonul trebuie să aibă 10 cifre și să înceapă cu 0.';
}
if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    $erori[] = 'Adresa de e-mail nu este validă.';
}
if (!preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/', $data) || $data < date('Y-m-d')) {
    $erori[] = 'Alegeți o dată de azi încolo.';
}
if (!preg_match('/^[0-9]{2}:[0-9]{2}$/', $ora) || $ora < '07:30' || $ora > '19:30') {
    $erori[] = 'Alegeți o oră între 07:30 și 19:30.';
}
if (!ctype_digit($persoane) || $persoane < 1 || $persoane > 10) {
    $erori[] = 'Numărul de persoane trebuie să fie între 1 și 10.';
}
if (!in_array($zona, ['interior', 'terasa'])) {
    $erori[] = 'Alegeți înăuntru sau pe terasă.';
}
if (!in_array($ocazie, ['', 'aniversare', 'afaceri'])) {
    $erori[] = 'Ocazia aleasă nu există.';
}
if (mb_strlen($mesaj) > 500) {
    $erori[] = 'Mesajul poate avea cel mult 500 de caractere.';
}

// 3. Date gresite: afisam erorile si ne oprim
if (count($erori) > 0) {
    http_response_code(422);
    $titlu = 'Rezervare | Boabe';
    $pagina = 'rezervare.php';
    require 'parti/antet.php';
    ?>
    <main>
        <h1>Rezervarea nu a fost trimisă</h1>
        <ul class="erori">
<?php foreach ($erori as $eroare): ?>
            <li><?= e($eroare) ?></li>
<?php endforeach; ?>
        </ul>
        <p>Apăsați butonul <strong>Înapoi</strong> al browserului și corectați.</p>
    </main>
    <?php
    require 'parti/subsol.php';
    exit;
}

// 4. Datele sunt bune: adaugam un rand la sfarsitul fisierului
$rand = [date('Y-m-d H:i:s'), $data, $ora, $persoane, $zona, $nume, $telefon, $email, $ocazie, $mesaj, $newsletter];

$fisier = fopen(FISIER_REZERVARI, 'a');
fputcsv($fisier, $rand);
fclose($fisier);

// 5. Trimitem browserul la pagina de multumire (Post/Redirect/Get)
header('Location: multumim.php');
exit;
```

</details>

## 7. Rezumat

```text
Browser ── POST ──► Nginx ──► PHP-FPM ──► rezerva.php
                                            │ verifică (422 dacă e greșit)
                                            │ salvează în ~/date/rezervari.csv
                                            ▼
Browser ◄── 302 Location: multumim.php ─────┘
```

Semnul de întrebare din [Laboratorul 7](Lab7.3-GET-si-POST) are acum un răspuns. Proprietarul cafenelei mai are o cerere din [Laboratorul 3](Lab3.5-Server-static): să vadă lista rezervărilor într-un panou de administrare, protejat. Asta faceți în laboratorul următor.

> **Întrebare pentru data viitoare:** ce s-ar întâmpla dacă doi clienți ar trimite o rezervare exact în aceeași clipă? Dar dacă fișierul ar avea un milion de rânduri și ați vrea doar rezervările de mâine?

## Checkpoint

* De ce PHP nu a putut scrie în `~/site`?
* De ce `chmod o+w ~/site` e o soluție greșită? Numiți două motive.
* De ce `~/date` nu poate fi accesat din browser?
* Ce face `chmod 770` combinat cu grupul `www-data`?
* Ce problemă rezolvă Post/Redirect/Get?

**Pasul următor:** [Provocări opționale](Lab9-Provocari)

**Laboratorul următor:** [Laborator 10: Pregătire](Lab10.0-Pregatire)
