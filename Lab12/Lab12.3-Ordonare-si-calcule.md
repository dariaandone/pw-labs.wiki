# 3. Ordonare și calcule

**Obiectiv:** puneți rezultatele în ordinea dorită, păstrați doar primele rânduri și calculați valori noi direct în interogare.

## 1. Ordinea rândurilor

Rezervările de mâine, de data trecută, au venit în ordinea orei. Încercați:

```sql
SELECT nume, ora FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY
ORDER BY nume;
```

`ORDER BY` stabilește ordinea: aici, alfabetic după nume.

> **Întrebare:** fără `ORDER BY`, ce ordine au rândurile?

<details>
<summary>Răspuns</summary>

Nicio ordine garantată. De obicei vin în ordinea în care au fost adăugate, dar serverul le poate da și altfel, de exemplu după un index (Laboratorul 14). Când ordinea contează, și pe o pagină web contează mereu, scrieți `ORDER BY`.

</details>

| Cod | Ordinea |
| --- | ------- |
| `ORDER BY ora` | crescător: de dimineața spre seară |
| `ORDER BY ora DESC` | descrescător (*descending*) |
| `ORDER BY data, ora` | întâi după dată; la aceeași dată, după oră |
| `ORDER BY data DESC, ora` | zilele de la ultima spre prima; în aceeași zi, orele crescător |

Provocarea 1 din [Lab 10](Lab10-Provocari) cerea o funcție `usort` scrisă de mână. Aici e un singur rând.

## 2. Primele rânduri

Următoarele 5 rezervări, de acum încolo:

```sql
SELECT data, ora, nume FROM rezervari
WHERE data >= CURDATE()
ORDER BY data, ora
LIMIT 5;
```

`LIMIT 5` păstrează primele 5 rânduri, **după** ordonare.

Exercițiu: cele 3 rezervări cu cele mai multe persoane.

<details>
<summary>Soluție</summary>

```sql
SELECT nume, data, persoane FROM rezervari
ORDER BY persoane DESC
LIMIT 3;
```

Mai multe rezervări au 8 persoane. Care dintre ele intră în primele 3 nu e sigur, pentru că nu ați spus cum să fie ordonate rezervările cu același număr de persoane. Adăugați `, data` după `persoane DESC` ca să fie sigur.

</details>

> [!TIP]
> `LIMIT 20 OFFSET 40` sare peste primele 40 de rânduri și le afișează pe următoarele 20. Așa se face împărțirea pe pagini: „pagina 3 din rezultate”.

## 3. Calcule

În `SELECT` puteți pune nu doar coloane, ci și calcule cu ele:

```sql
SELECT nume, pret, pret * 1.1 AS pret_nou FROM produse;
```

```text
+----------------------+-------+----------+
| nume                 | pret  | pret_nou |
+----------------------+-------+----------+
| Espresso             |  9.00 |    9.900 |
| Cappuccino           | 12.00 |   13.200 |
...
```

`AS pret_nou` dă un nume coloanei calculate. Fără el, coloana s-ar numi `pret * 1.1`.

**Nimic nu se schimbă în tabel.** `SELECT` doar citește. Prețurile se schimbă cu altă comandă, în [Lab 13.1](Lab13.1-Modificare-si-stergere).

Câteva funcții utile:

| Funcție | Exemplu | Rezultat |
| ------- | ------- | -------- |
| `ROUND(x)` | `ROUND(9.9)` | `10` |
| `ROUND(x, 1)` | `ROUND(13.25, 1)` | `13.3` |
| `CONCAT(a, b, ...)` | `CONCAT(nume, ' - ', pret, ' lei')` | `Espresso - 9.00 lei` |
| `UPPER(text)` | `UPPER('latte')` | `LATTE` |
| `CHAR_LENGTH(text)` | `CHAR_LENGTH('Brioșă')` | `6` |

Exercițiu: lista prețurilor scumpite cu 10% și rotunjite la leu, de la cel mai scump produs la cel mai ieftin.

<details>
<summary>Soluție</summary>

```sql
SELECT nume, ROUND(pret * 1.1) AS pret_nou
FROM produse
ORDER BY pret_nou DESC;
```

În `ORDER BY` puteți folosi numele dat cu `AS`.

</details>

## 4. Experiment: calcule cu `NULL`

Cu cât e mai scumpă porția mare decât cea mică?

```sql
SELECT nume, pret, pret_mare, pret_mare - pret AS diferenta FROM produse;
```

**Predicție:** ce apare la Flat white, care nu are porție mare?

<details>
<summary>Ce se întâmplă</summary>

```text
| Espresso   |  9.00 | 12.00 | 3.00 |
| Flat white | 14.00 |  NULL | NULL |
```

Orice calcul cu `NULL` dă `NULL`: cât face „necunoscut minus 14”? Tot necunoscut. Nu dă eroare și nu dă 0.

</details>

## 5. Datele, în românește

Datele vin din baza de date în formatul `2026-12-07`, bun pentru calcule, nu și pentru citit. MySQL le poate scrie altfel:

```sql
SET lc_time_names = 'ro_RO';

SELECT DATE_FORMAT(data, '%W, %e %M') AS ziua,
       TIME_FORMAT(ora, '%H:%i') AS ora,
       nume
FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY
ORDER BY ora;
```

```text
+-------------------+-------+-----------------+
| ziua              | ora   | nume            |
+-------------------+-------+-----------------+
| Luni, 7 Decembrie | 09:00 | Ana Popescu     |
| Luni, 7 Decembrie | 12:30 | Mihai Ionescu   |
...
```

| Cod | Ce afișează |
| --- | ----------- |
| `SET lc_time_names = 'ro_RO'` | numele zilelor și lunilor în română, până ieșiți din `mysql` |
| `%W` | numele zilei: Luni |
| `%e` | ziua din lună, fără zero în față: 7 |
| `%M` | numele lunii: Decembrie |
| `%H:%i` | ora și minutul: 09:00 |

> [!NOTE]
> Pe un site, de obicei, datele se formatează în PHP, nu în SQL: baza de date trimite `2026-12-07`, iar pagina decide cum o arată. Așa, aceeași interogare servește și pagina în română, și pe cea în engleză.

## Checkpoint

* În ce ordine vin rândurile fără `ORDER BY`?
* Ce face `ORDER BY data DESC, ora`?
* De ce `LIMIT` se pune după `ORDER BY`?
* `SELECT pret * 1.1 FROM produse` schimbă prețurile din tabel?
* Ce rezultat are un calcul cu `NULL`?

**Pasul următor:** [4. Totaluri](Lab12.4-Totaluri)
