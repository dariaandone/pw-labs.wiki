# 2. Căutarea în meniu

**Obiectiv:** refaceți căutarea din meniu, de data aceasta în SQL, și adăugați filtrul pe categorie, cu o comandă care se construiește după ce a cerut vizitatorul.

## 1. Ce vrea pagina

```text
meniu.php                        toate produsele
meniu.php?q=cu                   produsele care conțin „cu” în nume
meniu.php?categorie=2            doar deserturile
meniu.php?q=cu&categorie=2       deserturile care conțin „cu”
```

Câte condiții are `WHERE` depinde de ce a completat vizitatorul. Comanda se construiește din bucăți, dar **valorile** pleacă tot separat, prin `execute`.

## 2. Interogarea

În `meniu.php`, înlocuiți blocul care începe cu `// Lab 15: meniul vine din baza de date`, până la `// Grupăm produsele...`, cu:

```php
// Lab 16: căutarea după nume și filtrul pe categorie, din adresă
$q = trim($_GET['q'] ?? '');
$categorieAleasa = $_GET['categorie'] ?? '';

// Condițiile și valorile lor se adaugă doar dacă vizitatorul a cerut ceva
$conditii = ['p.disponibil = TRUE'];
$valori = [];
if ($q !== '') {
    $conditii[] = 'p.nume LIKE :q';
    $valori['q'] = '%' . $q . '%';
}
if (ctype_digit($categorieAleasa)) {
    $conditii[] = 'p.categorie_id = :categorie';
    $valori['categorie'] = $categorieAleasa;
}

$cerere = db()->prepare(
    'SELECT p.id, p.nume, p.pret, p.pret_mare, c.nume AS categorie
     FROM produse p
     JOIN categorii c ON c.id = p.categorie_id
     WHERE ' . implode(' AND ', $conditii) . '
     ORDER BY c.id, p.nume'
);
$cerere->execute($valori);
$produse = $cerere->fetchAll();

// Toate categoriile, pentru lista din formular
$toateCategoriile = db()->query('SELECT id, nume FROM categorii ORDER BY id')->fetchAll();
```

| Cod | Ce face |
| --- | ------- |
| `$conditii[] = 'p.nume LIKE :q'` | adaugă o condiție la listă. În text intră doar locul liber `:q`, nu ce a scris vizitatorul |
| `$valori['q'] = '%' . $q . '%'` | valoarea pentru `:q`, cu `%` de o parte și de alta: „conține” ([Lab 12.2](Lab12.2-Filtrare)) |
| `ctype_digit($categorieAleasa)` | categoria e luată în seamă doar dacă e un număr. Altfel, filtrul e ignorat |
| `implode(' AND ', $conditii)` | lipește condițiile, cu `AND` între ele |
| `p.id` | e nou în `SELECT`. Îl folosiți în pagina 3 |

Pentru `?q=cu&categorie=2`, programul trimite:

```text
comanda:  ... WHERE p.disponibil = TRUE AND p.nume LIKE :q AND p.categorie_id = :categorie ...
valorile: q = '%cu%', categorie = '2'
```

> **Întrebare:** comanda e construită din bucăți de text lipite. De ce nu e la fel de periculoasă ca la [pagina 1](Lab16.1-SQL-injection)?

<details>
<summary>Răspuns</summary>

Pentru că bucățile lipite sunt scrise **de voi**, în cod: `'p.nume LIKE :q'`. Nimic din ce a trimis vizitatorul nu ajunge în textul comenzii. Valorile lui merg doar în `$valori`, apoi prin `execute`.

</details>

## 3. Formularul

Sub `<h1>Meniu</h1>`:

```php
        <form action="meniu.php" method="get" role="search">
            <p>
                <label for="q">Caută în meniu</label>
                <input type="search" id="q" name="q" value="<?= e($q) ?>">
            </p>
            <p>
                <label for="categorie">Categoria</label>
                <select id="categorie" name="categorie">
                    <option value="">Toate</option>
<?php foreach ($toateCategoriile as $c): ?>
                    <option value="<?= $c['id'] ?>"<?= (string) $c['id'] === $categorieAleasa ? ' selected' : '' ?>><?= e($c['nume']) ?></option>
<?php endforeach; ?>
                </select>
            </p>
            <button type="submit">Caută</button>
        </form>

<?php if (count($produse) === 0): ?>
        <p>Niciun produs nu se potrivește. <a href="meniu.php">Tot meniul</a></p>
<?php endif; ?>
```

Lista de categorii vine din baza de date: o categorie nouă apare singură în formular.

`selected` păstrează categoria aleasă după trimitere. `$c['id']` vine din MySQL ca număr, iar `$categorieAleasa` vine din adresă ca text. `(string)` transformă numărul în text, ca `===` să le poată compara.

## 4. Încercați

| Căutare | Ce trebuie să apară |
| ------- | ------------------- |
| `latte` | Latte |
| `cu` | patru produse: cheesecake, brioșă, tartă, limonadă |
| `cu` + Deserturi | trei produse |
| `brioșa`, `brioșă` sau `BRIOSA` | Brioșă cu afine |
| `pizza` | „Niciun produs nu se potrivește.” |

Uitați-vă la adresă după fiecare căutare: e un link pe care îl puteți trimite cuiva. De aceea filtrele se fac cu GET ([Lab 7.3](Lab7.3-GET-si-POST)).

`BRIOSA` găsește „Brioșă” pentru că MySQL compară textul fără să țină cont de majuscule și diacritice ([Lab 12.2](Lab12.2-Filtrare)). Funcția `cauta()` din [Lab 9.1](Lab9.1-Datele-formularului) nu mai e folosită. O puteți șterge din `parti/functii.php`.

## 5. Experiment: valori neașteptate

Încercați în bara de adrese:

```text
meniu.php?categorie=2 OR 1=1
meniu.php?q=%
```

**Predicție:** ce afișează fiecare?

<details>
<summary>Ce se întâmplă</summary>

1. Tot meniul. `2 OR 1=1` nu trece de `ctype_digit`, deci filtrul pe categorie e ignorat. Chiar dacă ar fi trecut, ar fi fost trimis ca valoare, nu ca cod.
2. Tot meniul. `%` nu e un atac: în `LIKE`, `%` înseamnă „orice”, iar vizitatorul a căutat „orice”. Nu iese nimic din ce nu ar fi văzut oricum.

</details>

> [!IMPORTANT]
> Tema 2, cerința F2: căutare după un câmp text și filtrare după categorie, cu GET, cu parametrii vizibili în adresă. Codul de mai sus e exact modelul de care aveți nevoie.

## Checkpoint

* Cum construiți un `WHERE` cu un număr variabil de condiții?
* De ce lipirea condițiilor cu `implode` nu deschide un SQL injection?
* De ce `%` se pune în valoare și nu în comandă?
* La ce folosește `(string)` în comparația pentru `selected`?
* De ce se fac căutarea și filtrele cu GET?

**Pasul următor:** [3. Pagina unui produs](Lab16.3-Pagina-unui-produs)
