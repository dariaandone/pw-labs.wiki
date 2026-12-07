# 4. Include și funcții

**Obiectiv:** scrieți antetul și subsolul site-ului **o singură dată**, pentru toate paginile, și mutați codul care se repetă în funcții.

## 1. Punctul de plecare

Fiecare pagină conține același antet: logo, meniul de navigare cu patru linkuri, apoi același subsol. Pentru o pagină nouă, ar trebui să modificați meniul în **cinci** fișiere. Și deja aveți o problemă: `index.html` și `meniu.html` au devenit `.php`, dar linkurile din meniu duc încă la `.html`.

PHP poate lipi mai multe fișiere într-o singură pagină, cu `require`.

## 2. Toate paginile devin PHP

```bash
cd ~/site
mv contact.html contact.php
mv rezervare.html rezervare.php
mv multumim.html multumim.php
mkdir parti
ls
```

În folderul `parti` puneți bucățile de pagină comune. Ele nu sunt pagini întregi, ci **părți** din care se construiesc paginile.

## 3. Funcțiile

Creați `parti/functii.php`:

```php
<?php
// Functiile folosite pe toate paginile site-ului

date_default_timezone_set('Europe/Bucharest');

// Pretul afisat: 12 -> "12 lei"; fara pret -> "-"
function pret($lei)
{
    if ($lei === null) {
        return '-';
    }
    return $lei . ' lei';
}

// Este cafeneaua deschisa acum?
function esteDeschis()
{
    $zi = date('N');     // ziua saptamanii: 1 = luni ... 7 = duminica
    $ora = date('H:i');  // ora, de exemplu 14:05

    if ($zi <= 5) {
        return $ora >= '07:30' && $ora < '20:00';
    }
    return $ora >= '09:00' && $ora < '18:00';
}
```

| Cod | Ce înseamnă |
| --- | ----------- |
| `function pret($lei) { ... }` | definește o funcție cu numele `pret`, care primește o valoare, numită `$lei` în interiorul ei |
| `return` | întoarce rezultatul și **oprește** funcția. Liniile de după nu mai rulează |
| `pret(12)` | apelează funcția; rezultatul, `'12 lei'`, ia locul apelului |

`esteDeschis()` e codul din pagina 2, mutat într-o funcție. Rezultatul ei e `true` sau `false`. Variabilele `$zi` și `$ora` există doar în interiorul funcției.

## 4. Antetul comun

Creați `parti/antet.php`. Deschideți `index.php` și **mutați** în acest fișier tot de la `<!DOCTYPE html>` până la `</header>` inclusiv. Apoi modificați-l să arate așa:

```php
<?php
// Inceputul fiecarei pagini. Inainte de include, pagina stabileste $titlu si $pagina.
$linkuri = [
    'index.php' => 'Acasă',
    'meniu.php' => 'Meniu',
    'contact.php' => 'Contact',
    'rezervare.php' => 'Rezervare',
];
?>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= $titlu ?></title>
    <link rel="stylesheet" href="/css/stil.css">
</head>
<body>
    <header>
        <img src="/imagini/logo.svg" alt="Boabe" width="64" height="64">
        <nav>
            <ul>
<?php foreach ($linkuri as $adresa => $text): ?>
<?php if ($adresa == $pagina): ?>
                <li><a href="/<?= $adresa ?>" class="activ"><?= $text ?></a></li>
<?php else: ?>
                <li><a href="/<?= $adresa ?>"><?= $text ?></a></li>
<?php endif; ?>
<?php endforeach; ?>
            </ul>
        </nav>
    </header>
```

Trei lucruri noi:

* **Meniul e un tablou:** cheia e adresa, valoarea e textul linkului. `foreach ($linkuri as $adresa => $text)` vă dă la fiecare pas și cheia, și valoarea.
* **`$titlu` și `$pagina`** nu sunt definite aici. Le stabilește fiecare pagină **înainte** să includă antetul. Linkul paginii curente primește clasa `activ`.
* **Căile încep cu `/`:** `/css/stil.css`, nu `css/stil.css`. Antetul va fi inclus și în pagini din subfoldere (în Laboratorul 10, `admin/`), iar o cale relativă s-ar calcula de la folderul acelei pagini. Vă amintiți diferența din [Lab 4.3](Lab4.3-Linkuri-si-imagini).

## 5. Subsolul comun

Creați `parti/subsol.php`. Mutați în el `footer`-ul din `index.php` și ce urmează după el, plus anul curent:

```php
    <footer>
        <p>Strada Teilor nr. 12 · Luni - Vineri: 7:30 - 20:00 · Sâmbătă - Duminică: 9:00 - 18:00</p>
        <p>© <?= date('Y') ?> Boabe</p>
    </footer>
</body>
</html>
```

## 6. Pagina principală

`index.php` rămâne acum doar cu partea care îi aparține. Înlocuiți blocul PHP de la început cu:

```php
<?php
require 'parti/functii.php';
$titlu = 'Boabe, cafenea de cartier';
$pagina = 'index.php';
require 'parti/antet.php';
?>
```

La sfârșitul fișierului, după `</main>`:

```php
<?php require 'parti/subsol.php'; ?>
```

Iar codul care decide „deschis sau închis” devine:

```php
<?php
if (esteDeschis()) {
    echo '<p class="stare deschis">Acum suntem deschiși</p>';
} else {
    echo '<p class="stare inchis">Acum suntem închiși</p>';
}
?>
```

Reîncărcați pagina principală. Apăsați **Ctrl+U**.

**Predicție:** poate browserul să-și dea seama că pagina a fost lipită din patru fișiere?

<details>
<summary>Ce se întâmplă</summary>

Nu. `require` lipește fișierele **pe server**, înainte ca răspunsul să plece. Browserul primește o singură pagină HTML, la fel ca înainte.

</details>

## 7. Restul paginilor

Faceți la fel pentru `meniu.php`, `contact.php`, `rezervare.php` și `multumim.php`: la început `require` pentru funcții, `$titlu`, `$pagina` și antet; în mijloc doar `main`; la sfârșit subsolul.

| Pagina | `$titlu` | `$pagina` |
| ------ | -------- | --------- |
| `meniu.php` | `'Meniu \| Boabe'` | `'meniu.php'` |
| `contact.php` | `'Contact \| Boabe'` | `'contact.php'` |
| `rezervare.php` | `'Rezervare \| Boabe'` | `'rezervare.php'` |
| `multumim.php` | `'Mulțumim \| Boabe'` | `''` (nu e în meniu) |

În `meniu.php`, înlocuiți celulele de preț cu funcția `pret()`. Cele șapte linii pentru flat white devin:

```php
                    <td><?= pret($produs['mare']) ?></td>
```

În `multumim.php`, linkul „Înapoi la pagina principală” duce acum la `index.php`.

<details>
<summary>Soluție: <code>meniu.php</code> complet</summary>

```php
<?php
require 'parti/functii.php';

$cafea = [
    ['nume' => 'Espresso',   'mic' => 9,  'mare' => 12],
    ['nume' => 'Cappuccino', 'mic' => 12, 'mare' => 15],
    ['nume' => 'Latte',      'mic' => 13, 'mare' => 16],
    ['nume' => 'Flat white', 'mic' => 14, 'mare' => null],
];

$deserturi = [
    ['nume' => 'Cheesecake cu vișine', 'pret' => 18],
    ['nume' => 'Brioșă cu afine',      'pret' => 11],
    ['nume' => 'Tartă cu lămâie',      'pret' => 16],
];

$titlu = 'Meniu | Boabe';
$pagina = 'meniu.php';
require 'parti/antet.php';
?>
    <main>
        <h1>Meniu</h1>

        <table>
            <caption>Cafea</caption>
            <thead>
                <tr>
                    <th>Produs</th>
                    <th>Mic</th>
                    <th>Mare</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($cafea as $produs): ?>
                <tr>
                    <td><?= $produs['nume'] ?></td>
                    <td><?= pret($produs['mic']) ?></td>
                    <td><?= pret($produs['mare']) ?></td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>

        <table>
            <caption>Deserturi</caption>
            <thead>
                <tr>
                    <th>Produs</th>
                    <th>Porție</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($deserturi as $produs): ?>
                <tr>
                    <td><?= $produs['nume'] ?></td>
                    <td><?= pret($produs['pret']) ?></td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>

        <p>Prețurile includ TVA.</p>
    </main>

<?php require 'parti/subsol.php'; ?>
```

</details>

Treceți prin toate paginile, din meniu. Fiecare link funcționează? Linkul paginii curente e subliniat?

## 8. Experiment: `require` și `include`

În `contact.php`, scrieți greșit numele antetului: `require 'parti/antet.ph';`. Reîncărcați pagina.

Apoi înlocuiți `require` cu `include` (tot cu numele greșit) și reîncărcați din nou.

**Predicție:** ce diferență va fi între cele două?

<details>
<summary>Ce se întâmplă</summary>

* cu `require`: `500`, pagină goală. În jurnal: `PHP Fatal error: Uncaught Error: Failed opening required 'parti/antet.ph'`. Programul se oprește.
* cu `include`: pagina apare, dar fără antet, fără CSS și fără meniu. În jurnal: un `PHP Warning`, iar programul continuă.

Pentru părți fără de care pagina nu are sens (antetul, funcțiile), folosiți `require`: e mai bine să vedeți imediat o eroare decât o pagină pe jumătate.

</details>

Reparați linia: `require 'parti/antet.php';`.

## 9. Destinația formularului

În `rezervare.php`, schimbați destinația formularului:

```html
<form action="multumim.php" method="post">
```

Completați și trimiteți o rezervare.

**Predicție:** mai primiți `405 Not Allowed`, ca în [Laboratorul 7](Lab7.3-GET-si-POST)?

<details>
<summary>Ce se întâmplă</summary>

Nu: pagina de mulțumire apare, cu `200`. Cererea POST ajunge acum la PHP, care o acceptă.

Dar unde e rezervarea? Nicăieri: `multumim.php` nu citește datele primite. Asta faceți în laboratorul următor.

</details>

## Checkpoint

* Ce face `require 'parti/antet.php';`? Unde are loc lipirea, pe server sau în browser?
* De ce pagina stabilește `$titlu` și `$pagina` **înainte** de `require`?
* Ce întoarce funcția `pret(null)`? Dar `pret(12)`?
* Ce diferență este între `require` și `include`?
* Câte fișiere modificați acum ca să adăugați o pagină nouă în meniu?

**Pasul următor:** [Provocări opționale](Lab8-Provocari)

**Laboratorul următor:** [Laborator 9: Pregătire](Lab9.0-Pregatire)
