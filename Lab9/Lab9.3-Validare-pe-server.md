# 3. Validare pe server

**Obiectiv:** faceți `rezerva.php` să verifice fiecare câmp cu aceleași reguli ca formularul și să refuze datele greșite, oricum ar fi trimise.

## 1. De unde pornim

În [Lab 7.2](Lab7.2-Validare) ați ocolit validarea din browser de două ori: o dată ștergând `required` din DevTools și o dată cu `curl`, fără browser. Concluzia a fost:

| Validarea din browser | Validarea pe server |
| --------------------- | ------------------- |
| ajută vizitatorul cinstit să nu greșească | protejează aplicația de **orice** date |
| se poate ocoli ușor | nu se poate ocoli: rulează pe serverul vostru |

Acum scrieți coloana a doua.

## 2. Citiți datele

Înlocuiți partea cu `print_r` din `rezerva.php` (păstrați `require` și verificarea metodei de la început) cu:

```php
// 1. Citim datele. Dacă un câmp lipsește, ?? pune în loc un text gol.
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
```

Ultima linie folosește operatorul `? :`, un `if` scurt: „dacă e bifată căsuța, `'da'`, altfel `'nu'`”.

## 3. Lista de erori

Ideea: porniți cu o listă goală de erori și adăugați câte un mesaj pentru fiecare regulă încălcată.

```php
// 2. Verificăm fiecare câmp, cu aceleași reguli ca în formular
$erori = [];

if ($nume === '' || mb_strlen($nume) > 100) {
    $erori[] = 'Scrieți numele (cel mult 100 de caractere).';
}
if (!preg_match('/0[0-9]{9}/', $telefon)) {
    $erori[] = 'Telefonul trebuie să aibă 10 cifre și să înceapă cu 0.';
}
```

| Cod | Ce face |
| --- | ------- |
| `mb_strlen($nume)` | numărul de litere din text (cu `mb_`, `ă` e o literă, nu doi octeți) |
| `!` | „nu”: inversează condiția |
| `preg_match('/model/', $text)` | `1` dacă textul se potrivește cu modelul, `0` dacă nu |

Modelul e cel din `pattern`-ul formularului, `0[0-9]{9}`, scris între `/` și `/`.

Pentru un test rapid, adăugați temporar la sfârșit:

```php
echo '<pre>';
print_r($erori);
echo '</pre>';
```

Trimiteți din terminal un telefon greșit:

```bash
curl -d "nume=Ana&telefon=abc0722123456xyz" localhost/rezerva.php
```

**Predicție:** apare eroarea pentru telefon?

<details>
<summary>Ce se întâmplă</summary>

Nu apare. `preg_match` caută modelul **oriunde** în text, iar în `abc0722123456xyz` există `0722123456`. În HTML, atributul `pattern` verifică automat **toată** valoarea. În PHP, trebuie să cereți asta explicit:

```php
if (!preg_match('/^0[0-9]{9}$/', $telefon)) {
```

`^` înseamnă „începutul textului”, `$` înseamnă „sfârșitul textului”. Acum modelul trebuie să acopere textul întreg. Repetați testul.

</details>

## 4. Exercițiu: restul regulilor

Scrieți câte un `if` pentru fiecare regulă de mai jos. Folosiți tabelul de funcții.

| Câmp | Regula |
| ---- | ------ |
| `email` | opțional, dar dacă e completat, trebuie să fie o adresă validă |
| `data` | în formatul `AAAA-LL-ZZ`, de azi încolo |
| `ora` | în formatul `HH:MM`, între `07:30` și `19:30` |
| `persoane` | doar cifre, între 1 și 10 |
| `zona` | doar `interior` sau `terasa` |
| `ocazie` | doar `''`, `aniversare` sau `afaceri` |
| `mesaj` | cel mult 500 de caractere |

| Funcție | Ce face |
| ------- | ------- |
| `filter_var($email, FILTER_VALIDATE_EMAIL)` | întoarce adresa dacă e validă, `false` dacă nu |
| `date('Y-m-d')` | data de azi, de exemplu `2026-11-24` |
| `ctype_digit($text)` | `true` dacă textul conține doar cifre (și cel puțin una) |
| `in_array($valoare, [...])` | `true` dacă valoarea e una dintre cele din listă |

Câteva indicii:

* Datele în formatul `AAAA-LL-ZZ` se compară corect ca text, din același motiv ca orele din [Lab 8.2](Lab8.2-Primele-instructiuni). Vă amintiți întrebarea din [Lab 7.2](Lab7.2-Validare), despre datele din trecut? Pe server răspunsul e o comparație.
* De ce verificați `zona` și `ocazie`, dacă vizitatorul doar alege din listă? Gândiți-vă la DevTools.

<details>
<summary>Soluție</summary>

```php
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
```

`zona` și `ocazie` folosesc o **listă albă**: acceptați doar valorile pe care le cunoașteți. Din DevTools, oricine poate schimba `value="terasa"` în orice altceva.

</details>

## 5. Afișați erorile

Ștergeți `print_r`-ul de test și adăugați după reguli:

```php
// 3. Date greșite: afișăm erorile și ne oprim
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

echo 'Datele sunt corecte.';
```

`http_response_code(422)` schimbă codul răspunsului. **`422 Unprocessable Content`** înseamnă „am înțeles cererea, dar datele nu sunt bune”. E un cod `4xx`: problema e la cel care a trimis cererea. Ultima linie e temporară: în pagina următoare, aici se va salva rezervarea.

În `css/stil.css`:

```css
/* Lab 9: mesajele de eroare */
.erori {
    padding: 12px 12px 12px 32px;
    border-left: 4px solid #b00020;
    background-color: #fbe9eb;
}
```

## 6. Testarea validării

Repetați atacurile din [Lab 7.2](Lab7.2-Validare), acum cu destinația `rezerva.php`:

```bash
curl -i -d "nume=&telefon=abc&persoane=-5&email=nu-e-email" localhost/rezerva.php
```

Apoi, în browser, ștergeți din DevTools `required` de la nume și `max="10"` de la persoane, și trimiteți un formular cu nume gol și 50 de persoane.

**Predicție:** ce cod primiți? Câte erori apar?

<details>
<summary>Ce se întâmplă</summary>

`422` și lista de erori. Cu `curl` apar aproape toate: `curl` nu a trimis nici data, nici ora, nici zona. Serverul nu mai depinde de ce a făcut browserul.

</details>

Trimiteți la final și o rezervare corectă, din formular: trebuie să apară „Datele sunt corecte.”

## Checkpoint

* De ce validarea din browser nu ajunge?
* Ce înseamnă `^` și `$` într-un model `preg_match`? De ce în HTML nu sunt necesare?
* Ce e o listă albă? Pentru ce câmpuri o folosiți?
* Ce înseamnă codul `422`?

**Pasul următor:** [4. Salvarea rezervărilor](Lab9.4-Salvarea-rezervarilor)
