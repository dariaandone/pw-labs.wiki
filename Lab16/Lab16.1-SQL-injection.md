# 1. SQL injection

**Obiectiv:** refaceți filtrul pe zi din panou, vedeți cum o valoare din adresă poate schimba comanda SQL și reparați cu instrucțiuni pregătite.

## 1. Filtrul, varianta rapidă

În Laboratorul 15, panoul afișa toate rezervările viitoare. Proprietarul vrea înapoi filtrul pe zi, din [Lab 10.1](Lab10.1-Panoul-de-administrare). Ideea cea mai la îndemână: puneți ziua din adresă direct în comandă.

În `admin/rezervari.php`, înlocuiți tot ce e între `require '../parti/doar-admin.php';` și `$titlu = ...` cu:

```php
// Lab 16: ziua aleasă în filtru; fără filtru, ziua de azi
$zi = $_GET['zi'] ?? date('Y-m-d');

// VARIANTA GREȘITĂ: valoarea din adresă e lipită în textul comenzii
$rezervari = db()->query(
    "SELECT data, ora, persoane, zona, nume, telefon, mesaj
     FROM rezervari
     WHERE data = '$zi'
     ORDER BY ora"
)->fetchAll();

$totalPersoane = 0;
foreach ($rezervari as $r) {
    $totalPersoane += $r['persoane'];
}
```

Comanda e între ghilimele **duble**, ca PHP să pună valoarea lui `$zi` în locul numelui ([Lab 8.2](Lab8.2-Primele-instructiuni)). Totalul se calculează acum în PHP, din rândurile primite: sunt doar cele ale unei zile.

În HTML, sub `<p><a href="iesire.php">...`, puneți la loc formularul și înlocuiți paragraful cu totalul:

```php
        <form action="rezervari.php" method="get">
            <p>
                <label for="zi">Ziua</label>
                <input type="date" id="zi" name="zi" value="<?= e($zi) ?>">
            </p>
            <button type="submit">Arată</button>
        </form>

        <p><?= count($rezervari) ?> rezervări, <?= $totalPersoane ?> persoane.</p>
```

Alegeți ziua de mâine și apăsați **Arată**. Merge: în adresă apare `?zi=...`, iar în tabel, rezervările acelei zile.

## 2. Experiment: o „zi” ciudată

Câmpul `type="date"` nu vă lasă să scrieți decât o dată. Dar adresa o puteți scrie cum vreți ([Lab 9.3](Lab9.3-Validare-pe-server)). Scrieți în bara de adrese:

```text
http://IP:PORT_SITE/admin/rezervari.php?zi=2000-01-01' OR '1'='1
```

**Predicție:** pe 1 ianuarie 2000 nu există nicio rezervare. Ce afișează panoul?

<details>
<summary>Ce se întâmplă</summary>

**Toate** rezervările, din toate zilele: 48. Uitați-vă la comanda care a ajuns la MySQL, după ce PHP a pus valoarea în locul lui `$zi`:

```sql
SELECT ... FROM rezervari WHERE data = '2000-01-01' OR '1'='1' ORDER BY ora
```

Ghilimeaua din valoare a închis textul început de program. Ce a urmat după ea, ` OR '1'='1`, a devenit **parte din comandă**. `'1'='1'` e mereu adevărat, deci fiecare rând respectă condiția.

Atacul se numește **SQL injection**: vizitatorul nu trimite o valoare, ci o bucată de cod SQL.

</details>

## 3. Experiment: mai departe

Dacă vizitatorul poate scrie o parte din comandă, poate scrie și altă comandă. Încercați, pe rând:

```text
?zi=2000-01-01' UNION SELECT NULL, NULL, 0, NULL, CONCAT(USER(), ' / ', VERSION()), NULL, NULL -- x
```

```text
?zi=2000-01-01'; UPDATE produse SET nume = 'Spart' WHERE id = 1; -- x
```

`-- ` (cu spațiu după) începe un comentariu SQL, care „șterge” restul rândului scris de program. `x` e acolo doar ca browserul să nu elimine spațiul de la sfârșitul adresei.

<details>
<summary>Ce se întâmplă</summary>

1. În coloana **Nume** apare `boabe_app@localhost / 8.0.46-...`. `UNION` lipește la rezultat rândurile altui `SELECT`, cu același număr de coloane. Atacatorul poate citi orice tabel la care are acces utilizatorul aplicației.
2. Panoul pare gol. Deschideți meniul: **Espresso se numește acum „Spart”**. Atacatorul a trimis o a doua comandă, după `;`, iar MySQL a rulat-o. Putea la fel de bine să fie `DELETE FROM rezervari`.

Puneți numele la loc, în terminalul MySQL:

```sql
UPDATE produse SET nume = 'Espresso' WHERE id = 1;
```

Încercați și `... UNION SELECT NULL, NULL, 0, NULL, user, NULL, NULL FROM mysql.user -- x`: primiți `500`, iar în jurnal, `SELECT command denied`. Utilizatorul `boabe_app` nu are acces la `mysql.user` ([Lab 14.3](Lab14.3-Utilizatorul-aplicatiei)). Drepturile minime au limitat paguba, dar nu au oprit atacul.

</details>

## 4. Instrucțiuni pregătite

Problema: comanda și valoarea sunt lipite în același text, iar MySQL nu mai știe unde se termină una și unde începe cealaltă. Soluția e să le trimiteți **separat**.

Înlocuiți interogarea:

```php
// Lab 16: instrucțiune pregătită. Valoarea pleacă separat de textul comenzii.
$cerere = db()->prepare(
    'SELECT data, ora, persoane, zona, nume, telefon, mesaj
     FROM rezervari
     WHERE data = :zi
     ORDER BY ora'
);
$cerere->execute(['zi' => $zi]);
$rezervari = $cerere->fetchAll();
```

| Cod | Ce face |
| --- | ------- |
| `prepare('... WHERE data = :zi ...')` | pregătește comanda, cu un **loc liber** numit `:zi`. Comanda e între ghilimele simple: nicio variabilă nu intră în text |
| `execute(['zi' => $zi])` | trimite valoarea pentru locul liber |
| `$cerere->fetchAll()` | rândurile rezultatului, ca înainte |

Orice ar conține `$zi`, ghilimele, `OR`, `;`, `--`, pentru MySQL e **o singură valoare**, comparată cu `data`. Nu poate deveni niciodată cod.

Repetați atacurile de la pașii 2 și 3.

<details>
<summary>Ce se întâmplă</summary>

`0 rezervări`. MySQL a căutat rezervările din ziua cu numele `2000-01-01' OR '1'='1`. Nu există o astfel de zi. Iar Espresso rămâne Espresso.

</details>

## 5. Experiment: o valoare care nu e dată

Încercați `?zi=abc`.

<details>
<summary>Ce se întâmplă</summary>

`500`. În jurnal: `Incorrect DATE value: 'abc'`. Atacul nu mai merge, dar pagina se strică la orice valoare care nu arată ca o dată.

</details>

Instrucțiunile pregătite opresc atacul. Validarea din [Lab 9.3](Lab9.3-Validare-pe-server) rămâne necesară, ca programul să primească doar valori care au sens. Înlocuiți linia cu `$zi = ...`:

```php
// Lab 16: ziua aleasă în filtru; fără filtru sau cu o valoare greșită, ziua de azi
$zi = $_GET['zi'] ?? '';
if (!preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/', $zi)) {
    $zi = date('Y-m-d');
}
```

## 6. Regula

> Nicio valoare primită de la vizitator nu se lipește în textul unei comenzi SQL. Se trimite **mereu** prin `prepare` și `execute`.

„Primită de la vizitator” înseamnă `$_GET`, `$_POST`, `$_COOKIE`, dar și orice valoare scrisă cândva de un vizitator și citită apoi din baza de date. Comenzile fără nicio valoare din afară, ca meniul din [Lab 15.2](Lab15.2-Meniul-din-baza-de-date), pot rămâne cu `query`.

> [!IMPORTANT]
> Tema 2, cerința P2: toate interogările cu valori primite folosesc instrucțiuni pregătite. În raport puneți una dintre ele, ca text.

## Checkpoint

* De ce a afișat `' OR '1'='1` toate rezervările?
* Ce poate face un atacator cu SQL injection, pe lângă citirea datelor?
* Ce face `prepare` cu `:zi`? Ce face `execute`?
* De ce validarea datei rămâne necesară și după `prepare`?
* Când puteți folosi `query` fără `prepare`?

**Pasul următor:** [2. Căutarea în meniu](Lab16.2-Cautarea-in-meniu)
