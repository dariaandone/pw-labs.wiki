# 2. Meniul din baza de date

**Obiectiv:** construiți pagina de meniu din tabelele `produse` și `categorii`, astfel încât o modificare în baza de date să apară imediat pe site, fără să atingeți codul.

## 1. Interogarea

Meniul din `meniu.php` e încă scris de mână, în tablouri. Interogarea care îl înlocuiește o aveți din [Lab 13.3](Lab13.3-JOIN): produsele disponibile, cu numele categoriei.

Înlocuiți tot conținutul fișierului `meniu.php` cu:

```php
<?php
require 'parti/functii.php';

// Lab 15: meniul vine din baza de date
$produse = db()->query(
    'SELECT p.nume, p.pret, p.pret_mare, c.nume AS categorie
     FROM produse p
     JOIN categorii c ON c.id = p.categorie_id
     WHERE p.disponibil = TRUE
     ORDER BY c.id, p.nume'
)->fetchAll();

// Grupam produsele pe categorii: ['Cafea' => [...], 'Deserturi' => [...]]
$categorii = [];
foreach ($produse as $produs) {
    $categorii[$produs['categorie']][] = $produs;
}

$titlu = 'Meniu | Boabe';
$pagina = 'meniu.php';
require 'parti/antet.php';
?>
    <main>
        <h1>Meniu</h1>

<?php foreach ($categorii as $categorie => $produseDinCategorie): ?>
        <table>
            <caption><?= e($categorie) ?></caption>
            <thead>
                <tr>
                    <th>Produs</th>
                    <th>Preț</th>
                    <th>Mare</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($produseDinCategorie as $produs): ?>
                <tr>
                    <td><?= e($produs['nume']) ?></td>
                    <td><?= pret($produs['pret']) ?></td>
                    <td><?= pret($produs['pret_mare']) ?></td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>
<?php endforeach; ?>

        <p>Prețurile includ TVA.</p>
    </main>

<?php require 'parti/subsol.php'; ?>
```

Căutarea din meniu a dispărut deocamdată. O refaceți în [Lab 16.2](Lab16.2-Cautarea-in-meniu), direct în SQL.

| Cod | Ce face |
| --- | ------- |
| interogarea pe mai multe rânduri | textul dintre ghilimele simple poate continua pe mai multe rânduri. Se citește mai ușor |
| `ORDER BY c.id` | categoriile în ordinea în care au fost create: Cafea, Deserturi, Băuturi reci |
| `->fetchAll()` | ia **toate** rândurile, într-un tablou de tablouri |

## 2. Gruparea pe categorii

MySQL trimite o listă simplă de produse, fiecare cu categoria lui. Pagina vrea câte un tabel pentru fiecare categorie. Bucla `foreach` de sus le împarte:

```php
$categorii[$produs['categorie']][] = $produs;
```

Citiți de la dreapta la stânga: produsul se adaugă (`[] =`) în lista categoriei lui (`$categorii['Cafea']`). Dacă lista nu există încă, PHP o creează. La final:

```text
$categorii = [
    'Cafea'        => [Cappuccino, Espresso, Flat white, Latte],
    'Deserturi'    => [Cheesecake cu vișine, Tartă cu lămâie],
    'Băuturi reci' => [Apă plată, Limonadă cu mentă],
]
```

În HTML, două bucle una în alta: prima trece prin categorii și face câte un tabel, a doua trece prin produsele categoriei și face câte un rând. `$categorie => $produseDinCategorie` ia și cheia, și valoarea, ca în bucla meniului de navigare din `antet.php`.

Brioșa lipsește: ați marcat-o indisponibilă în [Lab 13.1](Lab13.1-Modificare-si-stergere).

> **Întrebare:** numele produselor le-ați scris voi, în baza de date. De ce trec totuși prin `e()`?

<details>
<summary>Răspuns</summary>

Pentru că din Laboratorul 17 le vor putea scrie și angajații, dintr-un formular. Orice text din baza de date se afișează cu `e()`, indiferent cine l-a scris ([Lab 10.1](Lab10.1-Panoul-de-administrare)).

</details>

## 3. Experiment: prețurile

Deschideți `http://IP:PORT_SITE/meniu.php`.

**Predicție:** cum arată prețurile?

<details>
<summary>Ce se întâmplă</summary>

`10.00 lei`, `12.00 lei`. Funcția `pret()` din [Lab 8.4](Lab8.4-Include-si-functii) lipea textul primit de cuvântul „lei”, iar acum primește textul `"10.00"` ([pagina 1](Lab15.1-Conexiunea-din-PHP)).

</details>

Reparați funcția `pret()` din `parti/functii.php`:

```php
// Pretul afisat: 12 -> "12 lei"; fara pret -> "-"
// Lab 15: din MySQL vine textul "12.00" -> "12 lei"; "12.50" -> "12,50 lei"
function pret($lei)
{
    if ($lei === null) {
        return '-';
    }
    $text = number_format($lei, 2, ',', '');
    return str_replace(',00', '', $text) . ' lei';
}
```

| Cod | Ce face |
| --- | ------- |
| `number_format($lei, 2, ',', '')` | scrie numărul cu 2 zecimale, cu virgulă, ca în română: `12,00` |
| `str_replace(',00', '', $text)` | dacă zecimalele sunt zero, le scoate: `12` |

`NULL` din baza de date ajunge în PHP tot ca `null`, deci porția mare lipsă apare în continuare ca `-`.

## 4. Experiment: schimbați meniul fără cod

În terminalul cu MySQL:

```sql
UPDATE produse SET pret = 12.50 WHERE nume = 'Cappuccino';
UPDATE produse SET disponibil = TRUE WHERE nume LIKE 'Brio%';
```

Reîncărcați meniul.

**Predicție:** ce se schimbă pe pagină?

<details>
<summary>Ce se întâmplă</summary>

Cappuccino costă `12,50 lei`, iar brioșa a reapărut în Deserturi. Nu ați modificat niciun fișier: pagina se construiește din baza de date la fiecare cerere.

Asta e diferența față de [Lab 8](Lab8.3-Tablouri-si-bucle), unde schimbarea unui preț însemna modificarea codului. Din Laboratorul 17, proprietarul o va face singur, dintr-un formular din panou.

</details>

Puneți prețul la loc: `UPDATE produse SET pret = 12 WHERE nume = 'Cappuccino';`. Brioșa poate rămâne disponibilă.

## Checkpoint

* Care e diferența dintre `fetch()` și `fetchAll()`?
* Ce face `$categorii[$produs['categorie']][] = $produs;`?
* De ce numele din baza de date trec prin `e()`?
* De ce afișa `pret()` „10.00 lei”? Cum ați reparat?
* Ce trebuie să faceți ca un produs să dispară din meniu, fără să-l ștergeți?

**Pasul următor:** [3. Panoul din baza de date](Lab15.3-Panoul-din-baza-de-date)
