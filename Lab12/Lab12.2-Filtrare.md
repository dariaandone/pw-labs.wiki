# 2. Filtrare cu `WHERE`

**Obiectiv:** alegeți doar rândurile care vă interesează, cu condiții pe date, numere și text, și ocoliți capcanele cu `OR` și `NULL`.

## 1. Cine vine mâine?

În [Lab 10.1](Lab10.1-Panoul-de-administrare), panoul citea toate rezervările și păstra în PHP doar ziua aleasă. Acum îi cereți serverului direct ce vă trebuie:

```sql
SELECT nume, ora, persoane
FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY;
```

```text
+-----------------+----------+----------+
| nume            | ora      | persoane |
+-----------------+----------+----------+
| Ana Popescu     | 09:00:00 |        2 |
| Mihai Ionescu   | 12:30:00 |        4 |
| Simona Ene      | 16:00:00 |        2 |
| Ioana Rădulescu | 18:00:00 |        6 |
| Mara Neagu      | 19:00:00 |        1 |
+-----------------+----------+----------+
```

| Parte | Ce face |
| ----- | ------- |
| `SELECT nume, ora, persoane` | ce coloane vreți |
| `FROM rezervari` | din ce tabel |
| `WHERE ...` | ce rânduri: doar cele pentru care condiția e adevărată |
| `CURDATE() + INTERVAL 1 DAY` | data de azi plus o zi. Merge și `- INTERVAL 7 DAY`, `+ INTERVAL 1 MONTH` |

Comanda se poate scrie pe un singur rând sau pe mai multe. Pe mai multe se citește mai ușor.

Comparațiile sunt cele din PHP, cu o diferență: egalitatea se scrie cu **un singur** `=`.

| SQL | PHP |
| --- | --- |
| `=` | `===` |
| `<>` sau `!=` | `!==` |
| `<`, `<=`, `>`, `>=` | la fel |
| `AND`, `OR`, `NOT` | `&&`, `\|\|`, `!` |

## 2. Mai multe condiții

Rezervările mari, pe terasă:

```sql
SELECT nume, data, ora, persoane
FROM rezervari
WHERE zona = 'terasa' AND persoane >= 4;
```

Exercițiu, înainte de soluție: toate rezervările de **ieri**, din interior.

<details>
<summary>Soluție</summary>

```sql
SELECT nume, ora, persoane
FROM rezervari
WHERE data = CURDATE() - INTERVAL 1 DAY AND zona = 'interior';
```

</details>

## 3. Experiment: `AND` și `OR`

Proprietarul vrea rezervările de pe terasă care sunt fie mari (4 persoane sau mai multe), fie aniversări. Comparați:

```sql
SELECT COUNT(*) FROM rezervari
WHERE zona = 'terasa' AND persoane >= 4 OR ocazie = 'aniversare';

SELECT COUNT(*) FROM rezervari
WHERE zona = 'terasa' AND (persoane >= 4 OR ocazie = 'aniversare');
```

**Predicție:** dau același număr?

<details>
<summary>Ce se întâmplă</summary>

Nu: 18 și 13. `AND` se calculează înaintea lui `OR`, ca înmulțirea înaintea adunării. Prima comandă înseamnă:

```text
(zona = 'terasa' AND persoane >= 4)  OR  ocazie = 'aniversare'
```

adică terasa cu grupuri mari, **plus toate aniversările, și cele din interior**. Când amestecați `AND` și `OR`, puneți mereu paranteze, chiar dacă vi se pare că nu e nevoie.

</details>

## 4. Liste și intervale

```sql
SELECT nume, persoane FROM rezervari WHERE persoane IN (1, 8);

SELECT nume, ora FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY AND ora BETWEEN '08:00' AND '12:00';
```

| Cod | Înseamnă |
| --- | -------- |
| `persoane IN (1, 8)` | `persoane = 1 OR persoane = 8` |
| `ora BETWEEN '08:00' AND '12:00'` | `ora >= '08:00' AND ora <= '12:00'`, inclusiv capetele |

Exercițiu: rezervările pentru aniversări sau întâlniri de afaceri din următoarele 7 zile.

<details>
<summary>Soluție</summary>

```sql
SELECT data, ora, nume, ocazie
FROM rezervari
WHERE ocazie IN ('aniversare', 'afaceri')
  AND data BETWEEN CURDATE() AND CURDATE() + INTERVAL 7 DAY;
```

</details>

## 5. Experiment: căutarea lui `NULL`

Câte rezervări nu au e-mail?

```sql
SELECT COUNT(*) FROM rezervari WHERE email = NULL;
```

**Predicție:** cât dă?

<details>
<summary>Ce se întâmplă</summary>

0. Și totuși, multe rezervări nu au e-mail. `NULL` înseamnă „valoare necunoscută”. Este `email` egal cu o valoare necunoscută? Răspunsul e tot „necunoscut”, nu „adevărat”, iar `WHERE` păstrează doar rândurile pentru care condiția e **adevărată**.

`NULL` se caută cu `IS NULL` și `IS NOT NULL`:

```sql
SELECT COUNT(*) FROM rezervari WHERE email IS NULL;
```

```text
18
```

</details>

## 6. Căutarea în text

`LIKE` caută după un model:

| Model | Se potrivește cu |
| ----- | ---------------- |
| `'Ana%'` | orice text care începe cu „Ana” |
| `'%escu'` | orice text care se termină cu „escu” |
| `'%ion%'` | orice text care conține „ion” |
| `'_ana'` | 4 caractere, ultimele trei „ana”: „Dana”, „Oana” |

`%` înseamnă „orice, oricât de lung, chiar nimic”. `_` înseamnă „exact un caracter”.

```sql
SELECT nume FROM rezervari WHERE nume LIKE '%escu';
```

## 7. Experiment: diacriticele

Un angajat caută clienta Rădulescu, dar tastatura lui nu are diacritice:

```sql
SELECT nume FROM rezervari WHERE nume LIKE '%radulescu%';
SELECT DISTINCT nume FROM rezervari WHERE nume LIKE 'stefan%';
```

**Predicție:** găsește ceva? Ce ar fi făcut `mb_stripos` din [Lab 9.1](Lab9.1-Datele-formularului)?

<details>
<summary>Ce se întâmplă</summary>

Găsește „Ioana Rădulescu” și „Ștefan Ilie”. Tabelul compară textul după regula `utf8mb4_0900_ai_ci`:

* `ci`, *case insensitive*: `r` = `R`;
* `ai`, *accent insensitive*: `a` = `ă`, `s` = `ș`.

`mb_stripos('Rădulescu', 'radulescu')` dă `false`: PHP nu face diferența între majuscule, dar face între `a` și `ă`. Căutarea mutată în baza de date devine, fără niciun cod în plus, mai prietenoasă.

`DISTINCT` afișează fiecare nume o singură dată, chiar dacă are mai multe rezervări.

</details>

> [!NOTE]
> Aceeași regulă se aplică și la `=`: `WHERE nume = 'ana popescu'` găsește „Ana Popescu”. De obicei e exact ce vreți. Pentru parole, nu comparați niciodată în SQL: folosiți `password_verify`, ca în [Lab 10.3](Lab10.3-Sesiuni-si-autentificare).

## Checkpoint

* Cum se scrie egalitatea în SQL? Dar „diferit”?
* De ce `AND` și `OR` amestecate au nevoie de paranteze?
* De ce `email = NULL` nu găsește nimic? Ce scrieți în loc?
* Ce înseamnă `%` și `_` în `LIKE`?
* De ce găsește `'%radulescu%'` numele „Rădulescu”?

**Pasul următor:** [3. Ordonare și calcule](Lab12.3-Ordonare-si-calcule)
