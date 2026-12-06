# 2. Adăugarea

**Obiectiv:** faceți formularul de adăugare a unui produs, cu validare pe server, erori afișate lângă fiecare câmp și valorile păstrate după o greșeală.

## 1. Validarea, o singură dată

Același formular îl veți folosi și la modificare, în pagina 3. Și validarea e aceeași. O scrieți o singură dată, ca funcție, în `parti/functii.php`:

```php
// Lab 17: verifică datele unui produs trimise din formular.
// Întoarce valorile curățate și erorile, câte una pentru fiecare câmp greșit.
function verificaProdus($date, $categorii)
{
    $produs = [
        'nume'         => trim($date['nume'] ?? ''),
        'descriere'    => trim($date['descriere'] ?? ''),
        'pret'         => str_replace(',', '.', trim($date['pret'] ?? '')),
        'pret_mare'    => str_replace(',', '.', trim($date['pret_mare'] ?? '')),
        'categorie_id' => $date['categorie_id'] ?? '',
        'disponibil'   => isset($date['disponibil']) ? 1 : 0,
    ];

    $erori = [];
    if ($produs['nume'] === '' || mb_strlen($produs['nume']) > 100) {
        $erori['nume'] = 'Scrieți numele (cel mult 100 de caractere).';
    }
    if (mb_strlen($produs['descriere']) > 500) {
        $erori['descriere'] = 'Descrierea poate avea cel mult 500 de caractere.';
    }
    if (!preg_match('/^[0-9]{1,4}(\.[0-9]{1,2})?$/', $produs['pret']) || $produs['pret'] <= 0) {
        $erori['pret'] = 'Scrieți un preț mai mare decât 0, de exemplu 12 sau 12,50.';
    }
    if ($produs['pret_mare'] !== '' && !preg_match('/^[0-9]{1,4}(\.[0-9]{1,2})?$/', $produs['pret_mare'])) {
        $erori['pret_mare'] = 'Prețul porției mari trebuie să fie un număr, de exemplu 15 sau 15,50. Lăsați gol dacă nu există.';
    }
    if (!array_key_exists($produs['categorie_id'], $categorii)) {
        $erori['categorie_id'] = 'Alegeți o categorie din listă.';
    }

    return [$produs, $erori];
}
```

| Cod | Ce face |
| --- | ------- |
| `str_replace(',', '.', ...)` | angajatul scrie `12,50`, ca în română. MySQL vrea `12.50` |
| `'/^[0-9]{1,4}(\.[0-9]{1,2})?$/'` | 1–4 cifre, apoi, opțional, punct și 1–2 cifre. Exact ce încape în `DECIMAL(6,2)` ([Lab 11.2](Lab11.2-Primul-tabel)) |
| `$erori['pret'] = ...` | erorile au ca cheie **numele câmpului**. Așa știți unde să afișați fiecare eroare |
| `array_key_exists(...)` | categoria trimisă trebuie să fie una dintre cele din baza de date |
| `return [$produs, $erori]` | o funcție întoarce o singură valoare. Un tablou cu două elemente e o cale de a întoarce două |

Validarea din [Lab 9.3](Lab9.3-Validare-pe-server) afișa toate erorile într-o listă, deasupra. Aici, fiecare eroare stă lângă câmpul ei: angajatul vede imediat ce are de corectat.

## 2. Formularul, o singură dată

Creați `parti/formular-produs.php`:

```php
<?php
// Lab 17: formularul unui produs, folosit la adăugare și la modificare.
// Pagina care îl include stabilește $produs, $erori, $categorii și $textButon.
?>
<?php if (count($erori) > 0): ?>
        <p class="erori">Produsul nu a fost salvat. Corectați câmpurile marcate.</p>
<?php endif; ?>

        <form method="post">
            <p>
                <label for="nume">Nume</label>
                <input type="text" id="nume" name="nume" required maxlength="100"
                       value="<?= e($produs['nume']) ?>">
<?php if (isset($erori['nume'])): ?>
                <span class="eroare-camp"><?= e($erori['nume']) ?></span>
<?php endif; ?>
            </p>
            <p>
                <label for="descriere">Descriere</label>
                <textarea id="descriere" name="descriere" rows="3" maxlength="500"><?= e($produs['descriere']) ?></textarea>
<?php if (isset($erori['descriere'])): ?>
                <span class="eroare-camp"><?= e($erori['descriere']) ?></span>
<?php endif; ?>
            </p>
            <p>
                <label for="pret">Preț (lei)</label>
                <input type="text" id="pret" name="pret" required inputmode="decimal"
                       value="<?= e($produs['pret']) ?>">
<?php if (isset($erori['pret'])): ?>
                <span class="eroare-camp"><?= e($erori['pret']) ?></span>
<?php endif; ?>
            </p>
            <p>
                <label for="pret_mare">Preț porție mare (lei, opțional)</label>
                <input type="text" id="pret_mare" name="pret_mare" inputmode="decimal"
                       value="<?= e($produs['pret_mare']) ?>">
<?php if (isset($erori['pret_mare'])): ?>
                <span class="eroare-camp"><?= e($erori['pret_mare']) ?></span>
<?php endif; ?>
            </p>
            <p>
                <label for="categorie_id">Categoria</label>
                <select id="categorie_id" name="categorie_id" required>
                    <option value="">Alegeți</option>
<?php foreach ($categorii as $id => $numeCategorie): ?>
                    <option value="<?= $id ?>"<?= (string) $id === (string) $produs['categorie_id'] ? ' selected' : '' ?>><?= e($numeCategorie) ?></option>
<?php endforeach; ?>
                </select>
<?php if (isset($erori['categorie_id'])): ?>
                <span class="eroare-camp"><?= e($erori['categorie_id']) ?></span>
<?php endif; ?>
            </p>
            <p>
                <label><input type="checkbox" name="disponibil" value="1"<?= $produs['disponibil'] ? ' checked' : '' ?>> Disponibil acum</label>
            </p>
            <button type="submit"><?= e($textButon) ?></button>
            <a href="produse.php">Renunță</a>
        </form>
```

| Cod | De ce |
| --- | ----- |
| `<form method="post">` fără `action` | formularul se trimite la **aceeași** adresă de la care a fost deschis. Așa merge și pentru `produs-nou.php`, și pentru `produs-modifica.php?id=3` |
| `value="<?= e($produs['nume']) ?>"` | după o eroare, angajatul își regăsește ce a scris, nu un formular gol |
| `textarea` | valoarea stă între etichete, nu în `value` |
| `selected`, `checked` | păstrează și alegerea din listă și bifa |
| `inputmode="decimal"` | pe telefon, apare tastatura cu cifre |

## 3. Pagina `admin/produs-nou.php`

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

// Categoriile, ca listă id => nume: [1 => 'Cafea', 2 => 'Deserturi', ...]
$categorii = db()->query('SELECT id, nume FROM categorii ORDER BY id')->fetchAll(PDO::FETCH_KEY_PAIR);

// Formularul gol, la prima deschidere
$produs = ['nume' => '', 'descriere' => '', 'pret' => '', 'pret_mare' => '', 'categorie_id' => '', 'disponibil' => 1];
$erori = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    [$produs, $erori] = verificaProdus($_POST, $categorii);

    if (count($erori) === 0) {
        $cerere = db()->prepare(
            'INSERT INTO produse (nume, descriere, pret, pret_mare, categorie_id, disponibil)
             VALUES (:nume, :descriere, :pret, :pret_mare, :categorie_id, :disponibil)'
        );
        $cerere->execute([
            'nume'         => $produs['nume'],
            'descriere'    => $produs['descriere'] === '' ? null : $produs['descriere'],
            'pret'         => $produs['pret'],
            'pret_mare'    => $produs['pret_mare'] === '' ? null : $produs['pret_mare'],
            'categorie_id' => $produs['categorie_id'],
            'disponibil'   => $produs['disponibil'],
        ]);

        seteazaMesaj('Produsul „' . $produs['nume'] . '” a fost adăugat.');
        header('Location: produse.php');
        exit;
    }
    http_response_code(422);
}

$titlu = 'Produs nou | Boabe';
$pagina = '';
$textButon = 'Adaugă produsul';
require '../parti/antet.php';
?>
    <main>
        <h1>Produs nou</h1>
<?php require '../parti/meniu-admin.php'; ?>
<?php require '../parti/formular-produs.php'; ?>
    </main>

<?php require '../parti/subsol.php'; ?>
```

| Cod | Ce face |
| --- | ------- |
| `fetchAll(PDO::FETCH_KEY_PAIR)` | pentru un `SELECT` cu două coloane: prima devine cheie, a doua valoare. `[1 => 'Cafea', ...]` |
| `[$produs, $erori] = verificaProdus(...)` | desface tabloul întors de funcție în două variabile |
| GET | formularul gol |
| POST cu erori | `422` și formularul, cu valorile și erorile ([Lab 9.3](Lab9.3-Validare-pe-server)) |
| POST fără erori | `INSERT`, mesajul în sesiune, redirecționare la listă |

Pagina are același drum ca `rezerva.php` din [Lab 16.4](Lab16.4-Rezervarile-in-baza-de-date): citire, validare, `INSERT` pregătit, redirecționare.

## 4. Încercați

1. Adăugați o **Ciocolată caldă**, 14 lei, mare 17,50, în categoria Cafea. Lista o arată, cu mesajul verde. Reîncărcați lista: mesajul dispare.
2. Deschideți meniul site-ului: produsul nou e acolo.
3. Încercați un produs fără nume și cu prețul `abc`. În DevTools, ștergeți întâi `required` din câmpuri, ca browserul să vă lase să trimiteți. Fiecare eroare apare sub câmpul ei, iar ce ați scris rămâne în formular.

## 5. Experiment: ghilimele în nume

Adăugați un produs cu numele `Cafea "specială"`, dar cu prețul greșit, ca să rămână formularul pe ecran după trimitere.

**Predicție:** ce s-ar fi văzut în câmpul **Nume**, fără `e()` în `value`?

<details>
<summary>Ce se întâmplă</summary>

Cu `e()`, numele apare întreg. Ștergeți `e(` și `)` din `value` și încercați din nou: câmpul arată doar `Cafea `. Ghilimeaua din nume a închis atributul `value="..."` mai devreme ([Lab 9.2](Lab9.2-XSS)). Un text pregătit cu grijă, de exemplu `" autofocus onfocus="...`, ar fi adăugat atribute noi, cu cod JavaScript.

Puneți `e()` la loc. Valorile din `value` trec prin `e()` exact ca textul din pagină.

</details>

> [!IMPORTANT]
> Tema 2: P1 cere validare pe server cu mesaje care spun ce e greșit, P3 cere `htmlspecialchars` și în `value`, iar F4 cere adăugarea prin formular trimis cu POST. Captura pentru P1 se face exact ca la pasul 4.3.

## Checkpoint

* De ce validarea și formularul sunt în fișiere separate, în `parti/`?
* De ce cheile erorilor sunt numele câmpurilor?
* Ce face `FETCH_KEY_PAIR`?
* Ce se întâmplă, pe rând, la GET, la POST cu erori și la POST fără erori?
* De ce trece și `value` prin `e()`?

**Pasul următor:** [3. Modificarea](Lab17.3-Modificarea)
