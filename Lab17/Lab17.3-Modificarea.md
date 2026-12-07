# 3. Modificarea

**Obiectiv:** faceți pagina de modificare a unui produs, care pornește de la formularul completat cu datele din baza de date și folosește aceeași validare ca adăugarea.

## 1. Ce e diferit față de adăugare

| | Adăugare | Modificare |
| - | -------- | ---------- |
| adresa | `produs-nou.php` | `produs-modifica.php?id=3` |
| formularul la GET | gol | completat cu datele produsului |
| la POST fără erori | `INSERT` | `UPDATE ... WHERE id = :id` |
| validarea, formularul | `verificaProdus()`, `formular-produs.php` | **aceleași** |

## 2. Pagina `admin/produs-modifica.php`

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

$categorii = db()->query('SELECT id, nume FROM categorii ORDER BY id')->fetchAll(PDO::FETCH_KEY_PAIR);

// Ce produs modificam: id-ul vine din adresa, produs-modifica.php?id=3
$id = $_GET['id'] ?? '';
$produs = false;
if (ctype_digit($id)) {
    $cerere = db()->prepare(
        'SELECT nume, descriere, pret, pret_mare, categorie_id, disponibil FROM produse WHERE id = :id'
    );
    $cerere->execute(['id' => $id]);
    $produs = $cerere->fetch();
}
if ($produs === false) {
    http_response_code(404);
    exit('Produsul nu există.');
}

$erori = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    [$produs, $erori] = verificaProdus($_POST, $categorii);

    if (count($erori) === 0) {
        $cerere = db()->prepare(
            'UPDATE produse
             SET nume = :nume, descriere = :descriere, pret = :pret, pret_mare = :pret_mare,
                 categorie_id = :categorie_id, disponibil = :disponibil
             WHERE id = :id'
        );
        $cerere->execute([
            'nume'         => $produs['nume'],
            'descriere'    => $produs['descriere'] === '' ? null : $produs['descriere'],
            'pret'         => $produs['pret'],
            'pret_mare'    => $produs['pret_mare'] === '' ? null : $produs['pret_mare'],
            'categorie_id' => $produs['categorie_id'],
            'disponibil'   => $produs['disponibil'],
            'id'           => $id,
        ]);

        seteazaMesaj('Produsul „' . $produs['nume'] . '” a fost modificat.');
        header('Location: produse.php');
        exit;
    }
    http_response_code(422);
}

$titlu = 'Modifică produsul | Boabe';
$pagina = '';
$textButon = 'Salvează modificările';
require '../parti/antet.php';
?>
    <main>
        <h1>Modifică produsul</h1>
<?php require '../parti/meniu-admin.php'; ?>
<?php require '../parti/formular-produs.php'; ?>
    </main>

<?php require '../parti/subsol.php'; ?>
```

Partea de sus e cea din [Lab 16.3](Lab16.3-Pagina-unui-produs): `id` din adresă, `ctype_digit`, `SELECT` pregătit, `404` dacă produsul nu există. Restul e `produs-nou.php`, cu `UPDATE` în loc de `INSERT`.

`$produs` vine întâi din baza de date. La POST, e înlocuit cu ce a trimis angajatul, ca după o eroare formularul să arate ce a scris el, nu ce era în tabel.

`descriere` poate fi `NULL` în baza de date, iar `e(null)` afișează textul gol. Formularul merge și pentru produsele fără descriere.

> [!WARNING]
> `WHERE id = :id` e cel mai important rând din pagină. Fără el, `UPDATE` ar schimba **toate** produsele în același produs ([Lab 13.1](Lab13.1-Modificare-si-stergere)).

## 3. Încercați

1. Din lista de produse, **Modifică** la Latte: formularul vine completat, cu categoria Cafea aleasă și bifa pusă.
2. Schimbați prețul în `13,50` și salvați: lista arată `13,50 lei` și mesajul verde.
3. Debifați **Disponibil acum** la Flat white și salvați. Deschideți meniul site-ului: Flat white a dispărut. În panou, apare cu `nu`.
4. `produs-modifica.php?id=999`: `404`.

## 4. Experiment: modificarea altui produs

Deschideți pagina de modificare pentru Latte. În DevTools → **Elements**, găsiți `<form method="post">`. Formularul se trimite la adresa paginii, iar adresa conține `id`-ul.

**Întrebare:** un angajat schimbă `?id=3` în bara de adrese, în `?id=1`. Ce poate face? E o problemă?

<details>
<summary>Răspuns</summary>

Poate modifica Espressoul. Dar putea oricum: are acces la panou și la toate produsele. Nu e o problemă, pentru că orice angajat autentificat are voie să modifice orice produs.

Ar fi o problemă într-o aplicație unde fiecare utilizator are datele lui, de exemplu un magazin, unde fiecare client își modifică **doar** adresa lui. Acolo, `UPDATE` ar avea nevoie de o condiție în plus: `WHERE id = :id AND client_id = :clientul_autentificat`. Cine verifică doar că utilizatorul e autentificat, nu și **al cui** e rândul, lasă pe oricine să modifice datele altora schimbând un număr din adresă.

</details>

## Checkpoint

* Ce are în comun pagina de modificare cu cea de adăugare? Ce e diferit?
* De unde vin valorile din formular la GET? Dar după un POST cu erori?
* Ce s-ar întâmpla fără `WHERE id = :id`?
* Cum faceți ca un produs să dispară din meniu fără să-l ștergeți?
* Când ar fi o problemă că `id`-ul se poate schimba în adresă?

**Pasul următor:** [4. Ștergerea](Lab17.4-Stergerea)
