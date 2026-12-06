# Laborator 17: Provocări opționale

## 1. Pagina categoriilor

Adăugați în panou pagina `admin/categorii.php`: lista categoriilor, cu numărul de produse al fiecăreia, și un formular cu un singur câmp, pentru o categorie nouă. Puneți-o în `parti/meniu-admin.php`.

**Întrebare:** ce se întâmplă dacă adăugați o categorie care există deja, de exemplu `cafea`?

<details>
<summary>Indiciu</summary>

Interogarea pentru listă e cea din [Lab 13.3](Lab13.3-JOIN), cu `LEFT JOIN` și `COUNT(p.id)`. Pentru o categorie care există deja, `INSERT` dă eroarea `1062` ([Lab 13.2](Lab13.2-Categorii-si-cheia-straina)). Verificați întâi cu un `SELECT` sau prindeți eroarea cu `try`/`catch`.

</details>

## 2. Ștergerea unei categorii

Pe aceeași pagină, adăugați butonul **Șterge** pentru fiecare categorie. O categorie cu produse nu se poate șterge (`RESTRICT`). Angajatul trebuie să vadă un mesaj clar, nu `500`.

<details>
<summary>Soluție</summary>

`admin/categorie-sterge.php`:

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && ctype_digit($_POST['id'] ?? '')) {
    try {
        $cerere = db()->prepare('DELETE FROM categorii WHERE id = :id');
        $cerere->execute(['id' => $_POST['id']]);
        seteazaMesaj('Categoria a fost ștearsă.');
    } catch (PDOException $eroare) {
        if ($eroare->errorInfo[1] === 1451) {
            seteazaMesaj('Categoria mai are produse. Mutați-le sau ștergeți-le întâi.');
        } else {
            throw $eroare;
        }
    }
}

header('Location: categorii.php');
exit;
```

`$eroare->errorInfo[1]` e numărul erorii MySQL, cel din terminal. `throw $eroare` lasă să treacă mai departe orice altă eroare: nu ascundeți erori pe care nu le înțelegeți.

**Întrebare:** de ce `seteazaMesaj` merge aici, deși sesiunea nu e pornită în pagină? (Uitați-vă în `doar-admin.php`.)

</details>

## 3. Când a fost modificat ultima dată?

Proprietarul vrea să vadă, în lista de produse, când a fost modificat fiecare produs ultima dată.

<details>
<summary>Indiciu</summary>

MySQL poate completa singur o coloană la fiecare `UPDATE`:

```sql
ALTER TABLE produse ADD modificat_la DATETIME NOT NULL
    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;
```

Comanda o rulați cu `sudo mysql cafenea`: `boabe_app` nu are dreptul `ALTER`.

</details>

<details>
<summary>Soluție</summary>

Adăugați `p.modificat_la` în `SELECT`-ul din `admin/produse.php` și o coloană în tabel:

```php
                    <td><?= e(date('d.m.Y H:i', strtotime($p['modificat_la']))) ?></td>
```

`strtotime` transformă textul `2026-12-07 14:05:00` în număr de secunde, iar `date` îl scrie în formatul românesc. Codul PHP de modificare nu se schimbă: MySQL actualizează coloana singur.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 18: Pregătire](Lab18.0-Pregatire)
