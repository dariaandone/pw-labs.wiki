# 1. Datele formularului

**Obiectiv:** citiți în PHP datele trimise prin GET și prin POST și faceți căutarea din meniu să funcționeze.

## 1. Căutarea în meniu

În [Laboratorul 7](Lab7-Provocari) ați scris un formular de căutare care nu filtra nimic: un server static nu putea face asta. Acum puteți.

În `meniu.php`, sub `<h1>Meniu</h1>`, adăugați formularul:

```html
        <form action="meniu.php" method="get" role="search">
            <p>
                <label for="q">Caută în meniu</label>
                <input type="search" id="q" name="q">
            </p>
            <button type="submit">Caută</button>
        </form>
```

Căutați `latte`. Adresa devine `meniu.php?q=latte`. Până acum, nimeni nu citea ce e după `?`.

## 2. `$_GET`

PHP pune singur datele din adresă într-un tablou asociativ numit **`$_GET`**: cheia e `name`-ul câmpului, valoarea e ce a scris vizitatorul. Ca să-l vedeți, adăugați temporar, chiar sub `<h1>Meniu</h1>`:

```php
<pre><?php print_r($_GET); ?></pre>
```

Încercați aceste adrese:

* `meniu.php?q=latte`
* `meniu.php?q=latte&marime=mare`
* `meniu.php`

**Predicție:** ce conține `$_GET` în fiecare caz?

<details>
<summary>Ce se întâmplă</summary>

```text
Array ( [q] => latte )
Array ( [q] => latte [marime] => mare )
Array ( )
```

`$_GET` conține **orice** apare în adresă, chiar și chei pe care formularul nu le are, ca `marime`. Oricine poate scrie orice în bara de adrese.

</details>

Ștergeți linia cu `print_r`.

## 3. Valoarea căutată

În blocul PHP de la începutul lui `meniu.php`, după tablouri, adăugați:

```php
$q = $_GET['q'];
```

Iar sub formular:

```php
<?php if ($q !== ''): ?>
        <p>Rezultate pentru: <strong><?= $q ?></strong>. <a href="meniu.php">Tot meniul</a></p>
<?php endif; ?>
```

Căutați `latte`, apoi deschideți `meniu.php` simplu, fără `?q=...`.

**Predicție:** ce apare în jurnalul de erori la a doua adresă?

<details>
<summary>Ce se întâmplă</summary>

```text
PHP Warning:  Undefined array key "q" in /home/student/site/meniu.php
```

Fără `?q=...`, cheia `q` nu există în `$_GET`. Pagina merge, dar jurnalul se umple de avertismente.

</details>

Corectați linia:

```php
$q = trim($_GET['q'] ?? '');
```

| Cod | Ce face |
| --- | ------- |
| `$_GET['q'] ?? ''` | dacă există `$_GET['q']`, o folosește; altfel, folosește `''` (text gol) |
| `trim(...)` | șterge spațiile de la început și de la sfârșit: `'  latte '` devine `'latte'` |

## 4. Filtrarea

Adăugați în `parti/functii.php` o funcție care păstrează doar produsele al căror nume conține textul căutat:

```php
// Lab 9: produsele al caror nume contine textul cautat
function cauta($produse, $text)
{
    $gasite = [];
    foreach ($produse as $produs) {
        if (mb_stripos($produs['nume'], $text)) {
            $gasite[] = $produs;
        }
    }
    return $gasite;
}
```

`mb_stripos($unde, $ce)` caută textul `$ce` în `$unde`, fără să țină cont de litere mari și mici, și întoarce **poziția** la care l-a găsit sau `false` dacă nu l-a găsit. `mb_` vine de la *multibyte*: funcția știe că `ș` sau `ă` sunt câte o literă, deși ocupă doi octeți (vă amintiți `DeschisÄƒ` din [Laboratorul 4](Lab4.1-Anatomia-paginii)?).

În `meniu.php`, după `$q = ...`:

```php
if ($q !== '') {
    $cafea = cauta($cafea, $q);
    $deserturi = cauta($deserturi, $q);
}
```

Căutați pe rând: `VIȘINE`, `pres`, `esp`, `latte`.

**Predicție:** care dintre ele găsesc produsul așteptat?

<details>
<summary>Ce se întâmplă</summary>

`VIȘINE` găsește cheesecake-ul, iar `pres` găsește Espresso. Dar `esp` nu găsește Espresso, iar `latte`... nu găsește Latte!

(Cu `stripos`, varianta fără `mb_`, nici `VIȘINE` n-ar fi găsit nimic: `stripos` nu știe că `Ș` mare și `ș` mic sunt aceeași literă.)

`mb_stripos('Latte', 'latte')` întoarce `0`: textul a fost găsit la **poziția 0**, chiar la început. Iar `if (0)` e tratat ca fals, la fel ca `if (false)`. Orice nume care **începe** cu textul căutat dispare.

</details>

Corectați condiția:

```php
        if (mb_stripos($produs['nume'], $text) !== false) {
```

`!==` înseamnă „nu e **identic** cu”: `0 !== false` e adevărat, pentru că `0` e un număr, iar `false` nu. E aceeași diferență ca între `==` și `===` din [Lab 8.3](Lab8.3-Tablouri-si-bucle).

| Expresie | Rezultat |
| -------- | -------- |
| `0 == false` | `true`: valorile sunt „echivalente” |
| `0 === false` | `false`: tipuri diferite, număr și boolean |
| `0 !== false` | `true` |

## 5. `$_POST`

Datele trimise cu POST ajung în **`$_POST`**, un tablou de aceeași formă.

În `rezervare.php`, formularul trimite acum la un program nou:

```html
<form action="rezerva.php" method="post">
```

Creați `rezerva.php`, deocamdată doar ca să vedeți ce primește:

```php
<?php
echo '<pre>';
print_r($_POST);
echo '</pre>';
```

Completați formularul și trimiteți, o dată **fără** căsuța newsletter-ului bifată și o dată **cu** ea.

**Predicție:** ce chei are `$_POST` în fiecare caz?

<details>
<summary>Ce se întâmplă</summary>

Toate câmpurile cu `name`: `nume`, `telefon`, `email`, `data`, `ora`, `persoane`, `zona`, `ocazie`, `mesaj`. Cheia `newsletter` apare **doar** când căsuța e bifată, cum ați văzut în [Lab 7.1](Lab7.1-Elementele-formularului). Pentru ea, întrebarea e „există cheia?”: `isset($_POST['newsletter'])`.

</details>

Trimiteți și din terminal:

```bash
curl -d "nume=Ana&persoane=500&culoare=verde" localhost/rezerva.php
```

`$_POST` conține exact ce a trimis `curl`: un câmp în plus, câmpuri lipsă, 500 de persoane. PHP nu știe cum arată formularul vostru.

## 6. Verificarea metodei

Deschideți `http://IP:PORT_SITE/rezerva.php` direct, din bara de adrese. Ce metodă folosește browserul? Ce conține `$_POST`?

Metoda cererii e în `$_SERVER['REQUEST_METHOD']`. Puneți la începutul lui `rezerva.php`, imediat după `<?php`:

```php
require 'parti/functii.php';

// Aici se ajunge doar prin trimiterea formularului
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: rezervare.php');
    exit;
}
```

`header('Location: ...')` cere browserului să meargă la altă adresă (un răspuns `302`). `exit` oprește programul imediat. Încercați din nou adresa direct: ajungeți la formular.

```bash
curl -i localhost/rezerva.php
```

Căutați în răspuns codul `302` și antetul `Location`.

## Checkpoint

* Ce conține `$_GET`? Dar `$_POST`? Cine decide ce chei au?
* Ce face `$_GET['q'] ?? ''`? De ce e nevoie de el?
* De ce `mb_stripos(...)` trebuie comparat cu `!== false`, nu folosit direct în `if`?
* Cum aflați dacă o căsuță a fost bifată?
* Ce face `header('Location: ...')`? De ce urmează `exit`?

**Pasul următor:** [2. Afișarea sigură a datelor (XSS)](Lab9.2-XSS)
