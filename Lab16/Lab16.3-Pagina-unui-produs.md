# 3. Pagina unui produs

**Obiectiv:** faceți o pagină de detalii pentru fiecare produs, aleasă după `id`-ul din adresă, care răspunde corect și atunci când produsul nu există.

## 1. O coloană nouă

Pe pagina unui produs vreți și o descriere. Tabelul nu are încă o astfel de coloană. Utilizatorul `boabe_app` nu are voie să schimbe structura tabelelor ([Lab 14.3](Lab14.3-Utilizatorul-aplicatiei)), deci o adăugați voi, ca administrator, în terminalul MySQL:

```sql
ALTER TABLE produse ADD descriere VARCHAR(500) NULL AFTER nume;

UPDATE produse SET descriere = 'Un shot dublu din cafeaua prăjită marțea, cu cremă groasă.' WHERE id = 1;
UPDATE produse SET descriere = 'Espresso, lapte spumat și puțină spumă deasupra.' WHERE id = 2;
UPDATE produse SET descriere = 'Cheesecake copt, cu vișine din grădina bunicii Ioanei.' WHERE id = 5;
UPDATE produse SET descriere = 'Lămâie, mentă proaspătă și apă minerală. Doar vara.' WHERE id = 8;
```

`AFTER nume` pune coloana imediat după `nume`, în loc de sfârșitul tabelului. Celelalte produse rămân cu descrierea `NULL`.

## 2. Pagina

Creați `produs.php`:

```php
<?php
require 'parti/functii.php';

// Lab 16: un singur produs, după id-ul din adresă: produs.php?id=3
$id = $_GET['id'] ?? '';

$produs = false;
if (ctype_digit($id)) {
    $cerere = db()->prepare(
        'SELECT p.nume, p.descriere, p.pret, p.pret_mare, p.disponibil, c.nume AS categorie
         FROM produse p
         JOIN categorii c ON c.id = p.categorie_id
         WHERE p.id = :id'
    );
    $cerere->execute(['id' => $id]);
    $produs = $cerere->fetch();
}

// Niciun produs cu acest id: pagina nu există
if ($produs === false) {
    http_response_code(404);
    $titlu = 'Produs inexistent | Boabe';
    $pagina = '';
    require 'parti/antet.php';
    ?>
    <main>
        <h1>Produsul nu există</h1>
        <p><a href="meniu.php">Înapoi la meniu</a></p>
    </main>
    <?php
    require 'parti/subsol.php';
    exit;
}

$titlu = $produs['nume'] . ' | Boabe';
$pagina = 'meniu.php';
require 'parti/antet.php';
?>
    <main>
        <p><a href="meniu.php">Meniu</a> / <?= e($produs['categorie']) ?></p>
        <h1><?= e($produs['nume']) ?></h1>

<?php if ($produs['descriere'] !== null): ?>
        <p><?= e($produs['descriere']) ?></p>
<?php endif; ?>

        <dl>
            <dt>Preț</dt>
            <dd><?= pret($produs['pret']) ?></dd>
<?php if ($produs['pret_mare'] !== null): ?>
            <dt>Porția mare</dt>
            <dd><?= pret($produs['pret_mare']) ?></dd>
<?php endif; ?>
        </dl>

<?php if (!$produs['disponibil']): ?>
        <p class="stare inchis">Momentan nu este disponibil.</p>
<?php endif; ?>
    </main>

<?php require 'parti/subsol.php'; ?>
```

| Cod | Ce face |
| --- | ------- |
| `ctype_digit($id)` | un `id` e un număr. Orice altceva nu ajunge nici măcar la baza de date |
| `$cerere->fetch()` | primul rând al rezultatului sau `false`, dacă nu există niciun rând |
| `http_response_code(404)` | produsul nu există, deci nici pagina lui. Același cod ca pentru un fișier lipsă ([Lab 1.4](Lab1.4-Cerere-si-raspuns)) |
| `$pagina = 'meniu.php'` | în meniul de navigare, „Meniu” rămâne evidențiat și pe pagina unui produs |
| `<dl>`, `<dt>`, `<dd>` | o listă de perechi „termen - descriere”: Preț - 10 lei |

Pagina arată și produsele indisponibile, cu un mesaj. Cine are un link vechi spre brioșă află că nu e disponibilă azi, în loc de „Produsul nu există”.

## 3. Linkurile din meniu

În `meniu.php`, numele produsului devine link:

```php
                    <td><a href="produs.php?id=<?= $produs['id'] ?>"><?= e($produs['nume']) ?></a></td>
```

`$produs['id']` vine din baza de date și e un număr, deci nu are nevoie de `e()`.

Dați clic pe Espresso, apoi pe Latte, care nu are descriere.

## 4. Experiment: adrese greșite

Încercați:

```text
produs.php?id=999
produs.php?id=abc
produs.php?id=1 OR 1=1
produs.php
```

**Predicție:** ce cod primește fiecare?

<details>
<summary>Ce se întâmplă</summary>

`404` la toate. Verificați cu `curl -I "localhost/produs.php?id=999"`.

* `999` e un număr, deci ajunge la baza de date, dar `fetch()` dă `false`;
* `abc`, `1 OR 1=1` și adresa fără `id` nu trec de `ctype_digit`.

Un `200` cu o pagină goală sau cu erori ar fi fost mai rău: motoarele de căutare ar fi păstrat-o ca pagină adevărată, iar vizitatorul nu ar fi aflat ce s-a întâmplat.

</details>

## 5. Experiment: titlul paginii

Titlul din bara browserului e acum numele produsului. Din Laboratorul 17, numele îl vor putea scrie angajații. Uitați-vă în `parti/antet.php`:

```php
    <title><?= $titlu ?></title>
```

**Întrebare:** ce se întâmplă dacă un produs se numește `</title><script>alert(1)</script>`?

<details>
<summary>Răspuns</summary>

Scriptul ar rula pe pagina acelui produs: e XSS ([Lab 9.2](Lab9.2-XSS)). Titlul vine acum din baza de date, deci trebuie tratat ca orice valoare din afară. Reparați în `parti/antet.php`:

```php
    <title><?= e($titlu) ?></title>
```

Când o valoare începe să vină din altă parte decât codul vostru, verificați **toate** locurile unde e afișată.

</details>

> [!IMPORTANT]
> Tema 2, cerința F3: o pagină de detalii pentru fiecare înregistrare. Pagina de mai sus e modelul: `id` din adresă, `ctype_digit`, instrucțiune pregătită, `404` dacă nu există.

## Checkpoint

* De ce a trebuit să adăugați coloana `descriere` cu `sudo mysql` și nu din site?
* Ce întoarce `fetch()` când nu există niciun rând?
* De ce pagina unui produs inexistent răspunde cu `404`, nu cu `200`?
* De ce `$produs['id']` nu trece prin `e()`, dar numele da?
* De ce a trebuit protejat și titlul paginii?

**Pasul următor:** [4. Rezervările în baza de date](Lab16.4-Rezervarile-in-baza-de-date)
