# 4. Disponibilitatea din panou

**Obiectiv:** în lista de produse din panou, puneți o casetă care marchează un produs disponibil sau indisponibil dintr-un clic, trimițând datele la server cu `fetch` și POST, fără reîncărcarea paginii.

## 1. Ideea

Dimineața, Ioana marchează ce s-a terminat: brioșele, limonada. Acum, fiecare produs înseamnă **Modifică**, debifează, **Salvează**, înapoi la listă. Mai simplu: o casetă în coloana **Disponibil**, care salvează singură.

```text
browser                                     server
clic pe casetă ──POST {"id":6,"disponibil":false}──▶ admin/disponibil.php
                                                    verifică sesiunea, datele
                                                    UPDATE produse ...
caseta rămâne ◀────────{"id":6,"disponibil":false}── răspunde cu starea din baza de date
```

## 2. API-ul din panou

Creați `admin/disponibil.php`:

```php
<?php
// Lab 22: schimbă disponibilitatea unui produs. Primește și trimite JSON.
// Cerere: POST {"id": 3, "disponibil": false}
require '../parti/functii.php';
pornesteSesiunea();

header('Content-Type: application/json; charset=utf-8');

// Fără autentificare: 401 și un răspuns JSON, nu o redirecționare spre login.php
if (empty($_SESSION['utilizator_id'])) {
    http_response_code(401);
    echo json_encode(['eroare' => 'Nu sunteți autentificat.'], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['eroare' => 'Folosiți POST.'], JSON_UNESCAPED_UNICODE);
    exit;
}

// Corpul cererii e un text JSON, nu un formular: $_POST e gol
$date = json_decode(file_get_contents('php://input'), true);
$id = $date['id'] ?? null;
$disponibil = $date['disponibil'] ?? null;

if (!is_int($id) || !is_bool($disponibil)) {
    http_response_code(422);
    echo json_encode(['eroare' => 'Date greșite.'], JSON_UNESCAPED_UNICODE);
    exit;
}

$cerere = db()->prepare('UPDATE produse SET disponibil = :disponibil WHERE id = :id');
$cerere->execute(['disponibil' => $disponibil ? 1 : 0, 'id' => $id]);

// rowCount() e 0 și dacă valoarea era deja aceeași, deci verificăm că produsul există
$verificare = db()->prepare('SELECT disponibil FROM produse WHERE id = :id');
$verificare->execute(['id' => $id]);
$produs = $verificare->fetch();

if ($produs === false) {
    http_response_code(404);
    echo json_encode(['eroare' => 'Produsul nu există.'], JSON_UNESCAPED_UNICODE);
    exit;
}

echo json_encode(['id' => $id, 'disponibil' => (bool) $produs['disponibil']]);
```

| Cod | Ce face |
| --- | ------- |
| paza, fără `doar-admin.php` | aceeași verificare, dar cu `401` și JSON. Despre de ce, la pasul 5 |
| `file_get_contents('php://input')` | corpul cererii, ca text. Un formular ajunge în `$_POST`, un JSON nu |
| `json_decode(..., true)` | JSON → tablou PHP. Invers decât `json_encode` |
| `is_int`, `is_bool` | JSON păstrează tipurile: `6` e număr, `false` e boolean. Orice altceva e refuzat |
| `UPDATE` pregătit | ca oricare altul ([Lab 16.1](Lab16.1-SQL-injection)) |
| răspunsul | starea **din baza de date**, după modificare. Browserul afișează ce e cu adevărat salvat |

Încercați fără autentificare:

```bash
curl -i -X POST -H "Content-Type: application/json" -d '{"id":1,"disponibil":false}' localhost/admin/disponibil.php
```

```text
HTTP/1.1 401 Unauthorized
...
{"eroare":"Nu sunteți autentificat."}
```

## 3. Caseta

În `admin/produse.php`, celula **Disponibil** primește datele de care are nevoie JavaScript-ul:

```php
                    <td class="disponibil" data-id="<?= $p['id'] ?>" data-nume="<?= e($p['nume']) ?>" data-disponibil="<?= $p['disponibil'] ?>"><?= $p['disponibil'] ? 'da' : 'nu' ?></td>
```

Fără JavaScript, celula arată ca înainte: `da` sau `nu`.

În `site.js`:

```js
// Lab 22: disponibilitatea unui produs, schimbată din panou fără reîncărcare
document.querySelectorAll('td.disponibil').forEach(function (celula) {
    const caseta = document.createElement('input');
    caseta.type = 'checkbox';
    caseta.checked = celula.dataset.disponibil === '1';
    caseta.setAttribute('aria-label', 'Disponibil: ' + celula.dataset.nume);
    celula.replaceChildren(caseta);

    caseta.addEventListener('change', async function () {
        caseta.disabled = true;
        try {
            const raspuns = await fetch('disponibil.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id: Number(celula.dataset.id), disponibil: caseta.checked }),
            });
            const date = await raspuns.json();
            if (!raspuns.ok) {
                throw new Error(date.eroare);
            }
            caseta.checked = date.disponibil;
        } catch (eroare) {
            // Modificarea nu a ajuns în baza de date: caseta revine cum era
            caseta.checked = !caseta.checked;
            alertaPanou('Nu s-a putut salva: ' + eroare.message);
        } finally {
            caseta.disabled = false;
        }
    });
});

// Lab 22: un mesaj de eroare în panou, deasupra tabelului
function alertaPanou(text) {
    let mesaj = document.querySelector('#mesaj-panou');
    if (!mesaj) {
        mesaj = document.createElement('p');
        mesaj.id = 'mesaj-panou';
        mesaj.className = 'erori';
        mesaj.setAttribute('role', 'alert');
        document.querySelector('main table').before(mesaj);
    }
    mesaj.textContent = text;
}
```

| Cod | Ce face |
| --- | ------- |
| `replaceChildren(caseta)` | `da`/`nu` din celulă e înlocuit cu caseta |
| `aria-label` | caseta nu are etichetă vizibilă. Cititoarea de ecran spune „Disponibil: Latte” |
| `fetch(adresa, { ... })` | al doilea argument schimbă cererea: metoda, antetele, corpul |
| `JSON.stringify(...)` | obiect → text JSON, ca `json_encode` |
| `caseta.disabled = true` | cât așteaptă, caseta nu poate fi apăsată din nou |
| `throw new Error(date.eroare)` | mesajul vine de la server, în JSON |
| `caseta.checked = !caseta.checked` în `catch` | browserul a bifat-o deja la clic. Dacă salvarea nu a mers, o puneți la loc, ca pagina să nu mintă |
| `finally` | rulează la final, în orice caz, cu sau fără eroare |
| `before(mesaj)` | pune mesajul înaintea tabelului |

Debifați Latte în panou și deschideți meniul în altă filă: Latte a dispărut. Bifați-o la loc.

În **Network**: cererea `POST disponibil.php`, cu **Payload** `{"id":3,"disponibil":false}` și **Response** `{"id":3,"disponibil":false}`.

## 4. Experiment: sesiunea expirată

Deschideți panoul cu lista de produse. În altă filă, apăsați **Ieșire din panou**. Reveniți în prima filă, fără să o reîncărcați, și apăsați o casetă.

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

Caseta revine cum era, iar deasupra tabelului apare: „Nu s-a putut salva: Nu sunteți autentificat.” Serverul a refuzat cu `401`, iar pagina spune adevărul.

</details>

## 5. Experiment: de ce nu `doar-admin.php`?

În `disponibil.php`, înlocuiți blocul cu `401` cu `require '../parti/doar-admin.php';`. Repetați experimentul de la pasul 4.

<details>
<summary>Ce se întâmplă</summary>

Mesajul devine: „Nu s-a putut salva: Unexpected token '<', "<!DOCTYPE "... is not valid JSON”.

`doar-admin.php` răspunde cu `302` și `Location: login.php`. `fetch` urmează redirecționarea singur, ca browserul, și primește **pagina de autentificare**: HTML, cu `200`. Codul încearcă s-o citească drept JSON și eșuează. Pentru un om, o redirecționare spre login are sens. Pentru un program care așteaptă date, are sens `401`, cu un JSON care spune ce s-a întâmplat.

Puneți blocul cu `401` la loc.

</details>

> [!NOTE]
> Paza e la fel de importantă ca la formulare: `fetch` nu e o ușă din spate. Oricine poate trimite aceeași cerere cu `curl`. Verificați pe server sesiunea, metoda, datele. Exact ca la orice pagină din panou ([Lab 18.3](Lab18.3-Paza-panoului)).

## Checkpoint

* Cum trimite `fetch` o cerere POST cu JSON?
* Unde găsește PHP corpul unei cereri JSON? De ce nu în `$_POST`?
* De ce răspunde serverul cu starea din baza de date, nu doar cu „ok”?
* De ce revine caseta la starea anterioară când salvarea eșuează?
* De ce răspunde un API cu `401`, nu cu o redirecționare spre login?

**Pasul următor:** [Provocări opționale](Lab22-Provocari)
