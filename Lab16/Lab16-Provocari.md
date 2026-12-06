# Laborator 16: Provocări opționale

## 1. Căutarea și în descriere

Căutarea din meniu caută doar în nume. Faceți-o să caute și în descriere: `spumă` trebuie să găsească Cappuccino.

<details>
<summary>Indiciu</summary>

Condiția devine `(p.nume LIKE ... OR p.descriere LIKE ...)`. Parantezele sunt obligatorii, din cauza celorlalte condiții legate cu `AND` ([Lab 12.2](Lab12.2-Filtrare)). Folosiți două locuri libere cu nume diferite, `:q1` și `:q2`, cu aceeași valoare.

</details>

<details>
<summary>Soluție</summary>

```php
if ($q !== '') {
    $conditii[] = '(p.nume LIKE :q1 OR p.descriere LIKE :q2)';
    $valori['q1'] = '%' . $q . '%';
    $valori['q2'] = '%' . $q . '%';
}
```

Pentru produsele fără descriere, `p.descriere LIKE ...` dă `NULL`, deci contează doar condiția pe nume.

</details>

## 2. Căutarea unui `%`

Adăugați un produs numit `Ciocolată 70%`. Căutați apoi `70%`, apoi doar `%`.

**Întrebare:** de ce găsește `%` toate produsele? Cum faceți să găsească doar produsele care conțin semnul `%`?

<details>
<summary>Soluție</summary>

În `LIKE`, `%` și `_` sunt caractere speciale. Ca să le căutați ca atare, le puneți în față `\`:

```php
$cautat = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $q);
$valori['q'] = '%' . $cautat . '%';
```

Nu e o problemă de securitate (vizitatorul vede oricum tot meniul), ci de corectitudine: căutarea trebuie să găsească ce a scris vizitatorul.

</details>

## 3. Anularea unei rezervări

În panou, adăugați pe fiecare rând un buton **Anulează**. Butonul trimite, cu POST, `id`-ul rezervării la `admin/anuleaza.php`, care o șterge și se întoarce la panou, pe aceeași zi.

Provocarea 3 din [Lab 10](Lab10-Provocari) cerea același lucru, cu fișierul CSV. Comparați.

<details>
<summary>Soluție</summary>

În `admin/rezervari.php`, adăugați `id` în `SELECT` și o coloană în tabel:

```php
                    <td>
                        <form action="anuleaza.php" method="post">
                            <input type="hidden" name="id" value="<?= $r['id'] ?>">
                            <input type="hidden" name="zi" value="<?= e($zi) ?>">
                            <button type="submit">Anulează</button>
                        </form>
                    </td>
```

`admin/anuleaza.php`:

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

$id = $_POST['id'] ?? '';
$zi = $_POST['zi'] ?? '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && ctype_digit($id)) {
    $cerere = db()->prepare('DELETE FROM rezervari WHERE id = :id');
    $cerere->execute(['id' => $id]);
}

header('Location: rezervari.php?zi=' . urlencode($zi));
exit;
```

`urlencode` codifică valoarea pentru adresă, ca în [Lab 7.1](Lab7.1-Elementele-formularului).

Cu fișierul: citește tot, scrie tot, pierde ce s-a adăugat între timp, poziția rândului se poate schimba. Cu MySQL: o comandă, după un `id` care nu se schimbă niciodată.

În Laboratorul 17 faceți la fel pentru produse, cu adăugare și modificare.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 17: Pregătire](Lab17.0-Pregatire)
