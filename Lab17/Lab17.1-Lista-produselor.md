# 1. Lista produselor

**Obiectiv:** faceți pagina din panou cu toate produsele, punctul de pornire pentru adăugare, modificare și ștergere, și un meniu comun pentru paginile de administrare.

## 1. Planul

Patru pagini noi, toate în `admin/`, toate protejate cu `doar-admin.php`:

| Pagina | Ce face | Metoda |
| ------ | ------- | ------ |
| `produse.php` | lista tuturor produselor | GET |
| `produs-nou.php` | formularul gol; la trimitere, `INSERT` | GET, apoi POST |
| `produs-modifica.php?id=3` | formularul completat; la trimitere, `UPDATE` | GET, apoi POST |
| `produs-sterge.php` | `DELETE`, apoi înapoi la listă | doar POST |

Acesta e tiparul de bază al oricărei aplicații cu date: **listă, adăugare, modificare, ștergere**. Îl veți face întocmai în Tema 2, pentru tabelul vostru.

## 2. Meniul panoului

Panoul va avea mai multe pagini. Legăturile dintre ele le scrieți o singură dată, ca antetul site-ului ([Lab 8.4](Lab8.4-Include-si-functii)). Creați `parti/meniu-admin.php`:

```php
        <p class="meniu-admin">
            <a href="rezervari.php">Rezervări</a> ·
            <a href="produse.php">Produse</a> ·
            <a href="iesire.php">Ieșire din panou</a>
        </p>
```

În `admin/rezervari.php`, înlocuiți rândul cu linkul de ieșire, `<p><a href="iesire.php">Ieșire din panou</a></p>`, cu:

```php
<?php require '../parti/meniu-admin.php'; ?>
```

## 3. Mesajele de după redirecționare

După o adăugare, programul trimite browserul înapoi la listă, cu Post/Redirect/Get ([Lab 9.4](Lab9.4-Salvarea-rezervarilor)). Lista trebuie să afișeze „Produsul a fost adăugat.”, dar e o cerere nouă, care nu știe nimic despre cea de dinainte.

Mesajul trece de la o cerere la alta prin sesiune ([Lab 10.3](Lab10.3-Sesiuni-si-autentificare)). Adăugați în `parti/functii.php`:

```php
// Lab 17: un mesaj afișat o singură dată, pe pagina la care ajungeți după o redirecționare
function seteazaMesaj($text)
{
    $_SESSION['mesaj'] = $text;
}

function preiaMesaj()
{
    $text = $_SESSION['mesaj'] ?? '';
    unset($_SESSION['mesaj']);
    return $text;
}
```

`preiaMesaj()` întoarce mesajul și îl șterge din sesiune: la următoarea reîncărcare, nu mai apare.

## 4. Pagina `admin/produse.php`

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

// Lab 17: toate produsele, și cele indisponibile, și cele fără categorie
$produse = db()->query(
    'SELECT p.id, p.nume, p.pret, p.pret_mare, p.disponibil, c.nume AS categorie
     FROM produse p
     LEFT JOIN categorii c ON c.id = p.categorie_id
     ORDER BY c.id, p.nume'
)->fetchAll();

$mesaj = preiaMesaj();

$titlu = 'Produse | Boabe';
$pagina = '';
require '../parti/antet.php';
?>
    <main>
        <h1>Produse</h1>
<?php require '../parti/meniu-admin.php'; ?>

<?php if ($mesaj !== ''): ?>
        <p class="succes"><?= e($mesaj) ?></p>
<?php endif; ?>

        <p><a href="produs-nou.php">Adaugă un produs</a></p>

        <table>
            <thead>
                <tr>
                    <th>Produs</th>
                    <th>Categoria</th>
                    <th>Preț</th>
                    <th>Mare</th>
                    <th>Disponibil</th>
                    <th>Acțiuni</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($produse as $p): ?>
                <tr>
                    <td><?= e($p['nume']) ?></td>
                    <td><?= e($p['categorie'] ?? '-') ?></td>
                    <td><?= pret($p['pret']) ?></td>
                    <td><?= pret($p['pret_mare']) ?></td>
                    <td><?= $p['disponibil'] ? 'da' : 'nu' ?></td>
                    <td>
                        <a href="produs-modifica.php?id=<?= $p['id'] ?>">Modifică</a>
                        <form action="produs-sterge.php" method="post" class="sterge">
                            <input type="hidden" name="id" value="<?= $p['id'] ?>">
                            <button type="submit">Șterge</button>
                        </form>
                    </td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>
    </main>

<?php require '../parti/subsol.php'; ?>
```

| Cod | De ce |
| --- | ----- |
| `LEFT JOIN` | în panou trebuie să apară **toate** produsele, și unul fără categorie ([Lab 13.3](Lab13.3-JOIN)). Pe site, meniul folosește `JOIN` și `disponibil = TRUE` |
| `$p['categorie'] ?? '-'` | pentru un produs fără categorie, `LEFT JOIN` dă `NULL` |
| **Modifică**, un link | deschide o pagină: e o cerere GET, ca orice link |
| **Șterge**, un formular POST | schimbă date. Despre de ce nu e un link, în pagina 4 |
| `type="hidden"` | un câmp care nu se vede, dar pleacă odată cu formularul: `id`-ul produsului de șters |

Adăugați în `css/stil.css`:

```css
/* Lab 17: panoul de administrare */
.meniu-admin {
    margin-bottom: 1.5rem;
}

.succes {
    padding: 0.75rem 1rem;
    border-left: 4px solid #2e7d32;
    background-color: #e8f5e9;
}

.eroare-camp {
    display: block;
    margin-top: 0.25rem;
    color: #b00020;
    font-size: 0.9rem;
}

form.sterge {
    display: inline;
}
```

`.eroare-camp` o folosiți în pagina 2. `display: inline` pune butonul **Șterge** pe același rând cu **Modifică**: un formular e, implicit, un bloc pe un rând separat.

Deschideți `http://IP:PORT_SITE/admin/produse.php`. Butoanele nu fac încă nimic: paginile lor nu există.

> **Întrebare:** de ce nu puneți `<?= e($p['id']) ?>` în link, ca la nume?

<details>
<summary>Răspuns</summary>

`id`-ul vine din coloana `INT AUTO_INCREMENT`: e mereu un număr, scris de MySQL, nu de un vizitator. Un număr nu poate conține `<` sau `"`. `e()` nu ar strica nimic, dar nici nu ar ajuta.

</details>

## Checkpoint

* Care sunt cele patru operații de bază pe date? Ce pagină face fiecare?
* Cum ajunge un mesaj de la o cerere POST la pagina de după redirecționare?
* De ce folosește lista din panou `LEFT JOIN`, iar meniul site-ului `JOIN`?
* La ce folosește un câmp `type="hidden"`?

**Pasul următor:** [2. Adăugarea](Lab17.2-Adaugarea)
