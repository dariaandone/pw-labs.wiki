# 4. Totaluri

**Obiectiv:** numărați, adunați și faceți medii pe tot tabelul sau pe grupuri, ca să răspundeți la întrebările proprietarului.

## 1. Un singur rezultat pentru tot tabelul

```sql
SELECT COUNT(*), SUM(persoane), AVG(persoane), MIN(data), MAX(data)
FROM rezervari;
```

```text
+----------+---------------+---------------+------------+------------+
| COUNT(*) | SUM(persoane) | AVG(persoane) | MIN(data)  | MAX(data)  |
+----------+---------------+---------------+------------+------------+
|       49 |           168 |        3.4286 | 2026-11-30 | 2027-02-14 |
+----------+---------------+---------------+------------+------------+
```

| Funcție | Ce calculează |
| ------- | ------------- |
| `COUNT(*)` | câte rânduri |
| `SUM(coloana)` | suma |
| `AVG(coloana)` | media |
| `MIN(coloana)`, `MAX(coloana)` | cea mai mică și cea mai mare valoare. Merg și la date și la text |

Toate rezervările s-au „strâns” într-un singur rând de rezultat. De aceea se numesc **funcții de agregare**.

Cu `WHERE`, totalul se face doar pe rândurile păstrate. Exercițiul din [Lab 10.1](Lab10.1-Panoul-de-administrare), „câte rezervări și câte persoane mâine”, care cerea o buclă `foreach`:

```sql
SELECT COUNT(*) AS rezervari, SUM(persoane) AS persoane
FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY;
```

## 2. Experiment: ce numără `COUNT`?

```sql
SELECT COUNT(*), COUNT(email), COUNT(ocazie) FROM rezervari;
```

**Predicție:** cele trei numere sunt egale?

<details>
<summary>Ce se întâmplă</summary>

```text
+----------+--------------+---------------+
| COUNT(*) | COUNT(email) | COUNT(ocazie) |
+----------+--------------+---------------+
|       49 |           31 |            18 |
+----------+--------------+---------------+
```

`COUNT(*)` numără rândurile. `COUNT(email)` numără doar valorile care **nu** sunt `NULL`: 31 de rezervări au e-mail. La fel, `SUM` și `AVG` ignoră `NULL`-urile.

</details>

## 3. Totaluri pe grupuri

Proprietarul nu vrea un singur total, ci câte unul pentru fiecare zi:

```sql
SELECT data, COUNT(*) AS rezervari, SUM(persoane) AS persoane
FROM rezervari
WHERE data >= CURDATE()
GROUP BY data
ORDER BY data;
```

```text
+------------+-----------+----------+
| data       | rezervari | persoane |
+------------+-----------+----------+
| 2026-12-06 |         1 |        4 |
| 2026-12-07 |         5 |       15 |
| 2026-12-08 |         3 |        7 |
...
```

`GROUP BY data` împarte rândurile în grupuri, câte unul pentru fiecare dată, iar funcțiile de agregare se calculează **separat** în fiecare grup.

```text
rezervari                                GROUP BY data
2026-12-07  Ana Popescu      2 ─┐
2026-12-07  Mihai Ionescu    4  ├──▶   2026-12-07   5 rezervări   15 persoane
2026-12-07  ...                ─┘
2026-12-08  ...              ───▶   2026-12-08   3 rezervări    7 persoane
```

Exercițiu: câte rezervări și câte persoane are fiecare zonă, înăuntru și pe terasă?

<details>
<summary>Soluție</summary>

```sql
SELECT zona, COUNT(*) AS rezervari, SUM(persoane) AS persoane
FROM rezervari
GROUP BY zona;
```

</details>

## 4. Experiment: o coloană în plus

Vreți să vedeți și un nume, lângă fiecare zi:

```sql
SELECT data, nume, COUNT(*) FROM rezervari GROUP BY data;
```

**Predicție:** ce nume ar trebui să apară în dreptul unei zile cu 5 rezervări?

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1055 (42000): Expression #2 of SELECT list is not in GROUP BY clause and contains nonaggregated column 'cafenea.rezervari.nume' ...
```

Un grup are 5 nume, iar rezultatul are loc pentru unul singur. MySQL refuză să aleagă la întâmplare. Regula: într-o interogare cu `GROUP BY`, în `SELECT` stau doar coloanele după care grupați și funcțiile de agregare.

</details>

## 5. Filtru pe totaluri

Zilele aglomerate, cu mai mult de 12 persoane:

```sql
SELECT data, SUM(persoane) AS persoane
FROM rezervari
GROUP BY data
HAVING SUM(persoane) > 12
ORDER BY data;
```

> **Întrebare:** de ce `HAVING` și nu `WHERE`?

<details>
<summary>Răspuns</summary>

Pentru că se aplică în momente diferite:

1. `WHERE` alege **rândurile**, înainte de grupare. Atunci nu se știe încă suma unei zile.
2. `GROUP BY` face grupurile și calculează totalurile.
3. `HAVING` alege **grupurile**, după ce totalurile sunt gata.

`WHERE SUM(persoane) > 12` dă eroare.

</details>

## 6. Întrebarea proprietarului

În [Lab 10.4](Lab10.4-Limitele-fisierelor), proprietarul a întrebat: **„Câte persoane vin vineri seara pe terasă?”** Cu fișierul CSV, programul trebuia să citească tot. Acum scrieți răspunsul voi.

`DAYOFWEEK(data)` dă ziua săptămânii: 1 pentru duminică, 2 pentru luni, ..., 6 pentru vineri. „Seara” înseamnă de la 17:00.

<details>
<summary>Soluție</summary>

```sql
SELECT data, SUM(persoane) AS persoane
FROM rezervari
WHERE DAYOFWEEK(data) = 6
  AND ora >= '17:00'
  AND zona = 'terasa'
  AND data >= CURDATE()
GROUP BY data
ORDER BY data;
```

Pentru vinerea viitoare, adăugați `LIMIT 1`. Dacă rezultatul e gol, în datele voastre nu există rezervări care să respecte toate condițiile. Încercați fără condiția pe zonă.

</details>

O singură comandă, iar serverul face tot: filtrează, grupează, adună. Programul PHP primește doar răspunsul, câteva rânduri, oricât de mare ar fi tabelul.

## Checkpoint

* Ce face `COUNT(*)`? Cu ce diferă de `COUNT(email)`?
* Ce face `GROUP BY`?
* Ce coloane pot sta în `SELECT` lângă `GROUP BY`?
* Care e diferența dintre `WHERE` și `HAVING`?
* Ce cifră dă `DAYOFWEEK` pentru vineri?

**Pasul următor:** [Provocări opționale](Lab12-Provocari)

**Laboratorul următor:** [Laborator 13: Pregătire](Lab13.0-Pregatire)
