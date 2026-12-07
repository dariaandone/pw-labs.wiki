# 3. Panoul din baza de date

**Obiectiv:** mutați panoul de administrare de pe fișierul CSV pe tabelul `rezervari`, lăsând MySQL să aleagă, să ordoneze și să numere rândurile.

## 1. Ce făcea panoul până acum

Deschideți `admin/rezervari.php`. Programul din [Lab 10.1](Lab10.1-Panoul-de-administrare):

1. citea **tot** fișierul, linie cu linie, cu `fgetcsv`;
2. păstra, într-o buclă, rezervările din ziua aleasă;
3. aduna persoanele, în altă buclă;
4. afișa coloanele după poziție: `$r[5]` era numele.

În [Lab 12](Lab12.4-Totaluri) ați scris în SQL tot ce făceau pașii 1–3. Acum le mutați în pagină.

## 2. Panoul nou

Proprietarul vrea, deocamdată, toate rezervările de azi încolo, în ordinea în care vin clienții. Înlocuiți tot conținutul fișierului `admin/rezervari.php` cu:

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

// Lab 15: rezervarile de azi incolo, citite din baza de date
$rezervari = db()->query(
    'SELECT data, ora, persoane, zona, nume, telefon, mesaj
     FROM rezervari
     WHERE data >= CURDATE()
     ORDER BY data, ora'
)->fetchAll();

// Totalul il calculeaza tot MySQL
$total = db()->query(
    'SELECT COUNT(*) AS rezervari, SUM(persoane) AS persoane
     FROM rezervari
     WHERE data >= CURDATE()'
)->fetch();

$titlu = 'Rezervări | Boabe';
$pagina = '';
require '../parti/antet.php';
?>
    <main>
        <h1>Rezervări</h1>
        <p><a href="iesire.php">Ieșire din panou</a></p>

        <p><?= $total['rezervari'] ?> rezervări, <?= $total['persoane'] ?? 0 ?> persoane.</p>

        <table>
            <thead>
                <tr>
                    <th>Data</th>
                    <th>Ora</th>
                    <th>Pers.</th>
                    <th>Zona</th>
                    <th>Nume</th>
                    <th>Telefon</th>
                    <th>Mesaj</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($rezervari as $r): ?>
                <tr>
                    <td><?= e($r['data']) ?></td>
                    <td><?= e(substr($r['ora'], 0, 5)) ?></td>
                    <td><?= e($r['persoane']) ?></td>
                    <td><?= e($r['zona']) ?></td>
                    <td><?= e($r['nume']) ?></td>
                    <td><?= e($r['telefon']) ?></td>
                    <td><?= e($r['mesaj']) ?></td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>
    </main>

<?php require '../parti/subsol.php'; ?>
```

Autentificați-vă (`cafea-buna`) și deschideți panoul.

| Cod | Ce face |
| --- | ------- |
| `$r['nume']` | coloanele au nume, nu poziții. Ordinea din `SELECT` nu mai contează |
| `substr($r['ora'], 0, 5)` | `TIME` vine ca `18:30:00`. Primele 5 caractere: `18:30` |
| `$total['persoane'] ?? 0` | `SUM` dă `NULL` când nu există niciun rând ([Lab 12.4](Lab12.4-Totaluri)), adică `null` în PHP. `?? 0` afișează atunci 0 |

Filtrul pe zi a dispărut. Îl refaceți în [Lab 16.1](Lab16.1-SQL-injection), unde aflați de ce data aleasă de utilizator nu se lipește direct în comanda SQL.

## 3. Experiment: rezervarea cu `<script>`

Rezervarea cu scriptul din [Lab 10.1](Lab10.1-Panoul-de-administrare) e și în baza de date ([Lab 12.1](Lab12.1-Importul-rezervarilor)).

**Predicție:** apare în panou ca text sau rulează? Ce s-ar fi întâmplat fără `e()`?

<details>
<summary>Ce se întâmplă</summary>

Apare ca text, cu `<script>` cu tot. Fără `e()`, titlul paginii ar fi devenit din nou „Titlu modificat”: pentru browser, nu contează dacă HTML-ul a venit dintr-un fișier sau dintr-o bază de date.

Verificați: ștergeți `e(` și `)` din jurul lui `$r['nume']`, reîncărcați, apoi puneți-le la loc.

</details>

## 4. Unde se face munca

Comparați ce primea PHP înainte și ce primește acum, pentru același panou:

| Cu fișierul CSV | Cu MySQL |
| --------------- | -------- |
| toate rândurile din fișier, din toți anii | doar rândurile de azi încolo |
| programul PHP le alegea, le număra, le aduna | MySQL alege, ordonează și numără, cu indexul `idx_data` din [Lab 14.1](Lab14.1-Indexuri) |
| 300 000 de rânduri = `500`, memorie depășită | 300 000 de rânduri = câteva milisecunde |

Regula: cereți bazei de date **exact** rândurile și coloanele de care aveți nevoie. Nu aduceți tot în PHP ca să alegeți acolo.

> **Întrebare:** panoul tot citește fișierul `~/date/rezervari.csv`?

<details>
<summary>Răspuns</summary>

Nu. Dar formularul de rezervare, `rezerva.php`, încă scrie în fișier. O rezervare nouă făcută acum de un client nu apare în panou. Mutați și scrierea în baza de date în [Lab 16.4](Lab16.4-Rezervarile-in-baza-de-date).

</details>

## Checkpoint

* Ce pași din vechiul panou face acum MySQL?
* De ce `$r['nume']` e mai bun decât `$r[5]`?
* De ce scrieți `?? 0` după `$total['persoane']`?
* De ce trece numele din baza de date prin `e()`?
* De ce nu aduceți toate rezervările în PHP, ca să le alegeți acolo?

**Pasul următor:** [4. Erori și fișiere ascunse](Lab15.4-Erori-si-fisiere-ascunse)
