# 4. Rezervările în baza de date

**Obiectiv:** faceți formularul de rezervare să scrie în tabelul `rezervari`, în loc de fișierul CSV, cu o instrucțiune `INSERT` pregătită.

## 1. Ce rămâne și ce se schimbă

Vă amintiți schema din [Lab 10.4](Lab10.4-Limitele-fisierelor):

```text
rezerva.php     citire, validare, 422, redirect    rămân la fel
                fopen / fputcsv / fclose           →  o comandă SQL
```

Deschideți `rezerva.php`. Pașii 1–3 (citirea datelor, verificarea, erorile cu `422`) nu se schimbă deloc. Se schimbă doar pasul 4.

## 2. `INSERT` pregătit

Înlocuiți pasul 4, de la `// 4. Datele sunt bune...` până la `fclose($fisier);`, cu:

```php
// 4. Datele sunt bune: le salvăm în baza de date (Lab 16)
$cerere = db()->prepare(
    'INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon, email, ocazie, mesaj, newsletter)
     VALUES (:data, :ora, :persoane, :zona, :nume, :telefon, :email, :ocazie, :mesaj, :newsletter)'
);
$cerere->execute([
    'data'       => $data,
    'ora'        => $ora,
    'persoane'   => $persoane,
    'zona'       => $zona,
    'nume'       => $nume,
    'telefon'    => $telefon,
    'email'      => $email === '' ? null : $email,
    'ocazie'     => $ocazie === '' ? null : $ocazie,
    'mesaj'      => $mesaj === '' ? null : $mesaj,
    'newsletter' => $newsletter === 'da' ? 1 : 0,
]);
```

| Cod | Ce face |
| --- | ------- |
| un loc liber pentru fiecare valoare | **toate** valorile vin de la vizitator, deci toate trec prin `execute` |
| `$email === '' ? null : $email` | câmp gol în formular → `NULL` în tabel, ca la import, în [Lab 12.1](Lab12.1-Importul-rezervarilor) |
| `$newsletter === 'da' ? 1 : 0` | `da`/`nu` din pasul 1 devine `1`/`0` pentru coloana `BOOLEAN` |
| `id`, `creata_la` | lipsesc: le completează MySQL |

Restul fișierului rămâne: cookie-ul cu numele, apoi `header('Location: multumim.php')`, adică Post/Redirect/Get ([Lab 9.4](Lab9.4-Salvarea-rezervarilor)).

Faceți o rezervare pentru mâine, din formular. Deschideți panoul pe ziua de mâine: rezervarea e acolo.

## 3. Experiment: ghilimele în nume

Faceți o rezervare pe numele `Ana O'Neil`, cu mesajul `Masa "de la geam"`.

**Predicție:** ce s-ar fi întâmplat cu o comandă lipită, ca la [pagina 1](Lab16.1-SQL-injection)? Ce se întâmplă acum?

<details>
<summary>Ce se întâmplă</summary>

Rezervarea se salvează corect. În panou apare `Ana O'Neil`.

Cu o comandă lipită, `'` din nume ar fi închis textul: `VALUES (..., 'Ana O'Neil', ...)`, iar MySQL ar fi dat o eroare de sintaxă. Un client cu un nume irlandez nu și-ar fi putut face rezervarea. Instrucțiunile pregătite nu sunt doar o apărare: fără ele, orice apostrof ar strica aplicația.

</details>

## 4. Experiment: ora rezervării

În terminalul MySQL, uitați-vă la ultima rezervare:

```sql
SELECT creata_la, nume FROM rezervari ORDER BY id DESC LIMIT 1;
```

**Predicție:** ora din `creata_la` e ora de acum?

<details>
<summary>Ce se întâmplă</summary>

E cu 2 ore în urmă iarna, sau cu 3 ore vara. `creata_la` primește `CURRENT_TIMESTAMP`, calculat de MySQL în UTC ([Lab 11.1](Lab11.1-Serverul-MySQL)). În CSV, `rezerva.php` scria ora cu `date()`, din PHP, deci în ora României.

</details>

Faceți MySQL să folosească, pentru conexiunea site-ului, același fus orar ca PHP. În `parti/functii.php`, în funcția `db()`, imediat după blocul `try ... catch`:

```php
        // Lab 16: MySQL folosește același fus orar ca PHP: +02:00 iarna, +03:00 vara
        $pdo->exec("SET time_zone = '" . date('P') . "'");
```

`date('P')` dă diferența față de UTC a orei din PHP. `exec` trimite o comandă care nu întoarce rânduri. Comanda e lipită, dar valoarea vine din PHP, nu de la vizitator.

Faceți încă o rezervare și verificați `creata_la`. Acum și `CURDATE()` din panou schimbă ziua la miezul nopții românesc, nu la ora 2.

## 5. Fișierul CSV

`~/date/rezervari.csv` nu mai e folosit de nimeni: nici de panou, nici de formular. Constanta `FISIER_REZERVARI` din `parti/functii.php` și funcția `cauta()` pot fi șterse.

Comparați ce aveați la începutul Laboratorului 10 cu ce aveți acum:

| Cu fișierul CSV | Cu MySQL |
| --------------- | -------- |
| anularea unei rezervări rescria tot fișierul | `DELETE ... WHERE id = ...` |
| doi angajați deodată puteau pierde date | MySQL pune modificările în ordine ([Lab 14.2](Lab14.2-Doi-oameni-deodata)) |
| `persoane` putea conține orice text | `TINYINT UNSIGNED`, iar validarea din PHP rămâne |
| panoul citea tot fișierul | MySQL trimite doar ziua cerută, folosind indexul |

> [!IMPORTANT]
> În Tema 2 aveți același drum: formular → validare pe server → `INSERT` pregătit → redirecționare. Cerințele F4, F6, P1 și P2 se sprijină pe el.

## Checkpoint

* Ce s-a schimbat în `rezerva.php`? Ce a rămas la fel?
* De ce trec toate valorile prin `execute`?
* Cum ajunge un câmp gol din formular ca `NULL` în tabel?
* De ce ar fi stricat un apostrof o comandă lipită?
* De ce era `creata_la` cu 2 ore în urmă? Cum ați reparat?

**Pasul următor:** [Provocări opționale](Lab16-Provocari)

**Laboratorul următor:** [Laborator 17: Pregătire](Lab17.0-Pregatire)
