# 3. Interogări pe mai multe tabele

**Obiectiv:** afișați produsele împreună cu numele categoriei, cu `JOIN`, și vedeți ce se întâmplă cu rândurile care nu au pereche în celălalt tabel.

## 1. Numele categoriei

`produse` păstrează doar numărul categoriei. Pentru meniu, vreți numele:

```sql
SELECT produse.nume, produse.pret, categorii.nume
FROM produse
JOIN categorii ON categorii.id = produse.categorie_id;
```

```text
+----------------------+-------+--------------+
| nume                 | pret  | nume         |
+----------------------+-------+--------------+
| Espresso             | 10.00 | Cafea        |
| Cappuccino           | 12.00 | Cafea        |
| Latte                | 13.00 | Cafea        |
| Flat white           | 14.00 | Cafea        |
| Cheesecake cu vișine | 18.00 | Deserturi    |
| Brioșă cu afine      | 11.00 | Deserturi    |
| Tartă cu lămâie      | 16.00 | Deserturi    |
| Limonadă cu mentă    | 14.00 | Băuturi reci |
+----------------------+-------+--------------+
```

| Parte | Ce face |
| ----- | ------- |
| `FROM produse JOIN categorii` | lucrează cu ambele tabele |
| `ON categorii.id = produse.categorie_id` | **cum** se potrivesc rândurile: fiecare produs, cu categoria al cărei `id` e egal cu `categorie_id` al lui |
| `produse.nume`, `categorii.nume` | ambele tabele au coloana `nume`, deci spuneți din care tabel e fiecare |

Serverul ia fiecare produs, caută categoria cu `id`-ul potrivit și lipește cele două rânduri într-unul singur.

## 2. Nume scurte

Interogările cu `JOIN` devin lungi. Tabelele pot primi nume scurte, iar coloanele cu același nume, nume diferite:

```sql
SELECT p.nume AS produs, p.pret, c.nume AS categorie
FROM produse p
JOIN categorii c ON c.id = p.categorie_id
WHERE c.nume = 'Deserturi'
ORDER BY p.pret;
```

`produse p` înseamnă că, în această comandă, `p` e tabelul `produse`. Restul merge ca până acum: `WHERE`, `ORDER BY`, `LIMIT` se aplică pe rândurile lipite.

Exercițiu: tot meniul, ordonat după categorie, apoi după nume, cu coloanele `categorie`, `produs`, `pret`, `pret_mare`. Doar produsele disponibile.

<details>
<summary>Soluție</summary>

```sql
SELECT c.nume AS categorie, p.nume AS produs, p.pret, p.pret_mare
FROM produse p
JOIN categorii c ON c.id = p.categorie_id
WHERE p.disponibil = TRUE
ORDER BY c.nume, p.nume;
```

Brioșa lipsește: ați marcat-o indisponibilă în pagina 1. Exact interogarea aceasta va construi pagina de meniu în Laboratorul 15.

</details>

## 3. Experiment: un produs fără categorie

Cafeneaua începe să vândă apă, dar nimeni nu i-a ales încă o categorie:

```sql
INSERT INTO produse (nume, pret) VALUES ('Apă plată', 7);
```

Rulați din nou interogarea de la pasul 1.

**Predicție:** apare apa în rezultat?

<details>
<summary>Ce se întâmplă</summary>

Nu. `JOIN` păstrează doar produsele care **au pereche**. Apa are `categorie_id` = `NULL`, deci nu se potrivește cu nicio categorie și dispare din rezultat, fără niciun avertisment.

Dacă vreți toate produsele, cu sau fără categorie, folosiți `LEFT JOIN`:

```sql
SELECT p.nume, c.nume AS categorie
FROM produse p
LEFT JOIN categorii c ON c.id = p.categorie_id;
```

```text
| Limonadă cu mentă | Băuturi reci |
| Apă plată         | NULL         |
```

`LEFT JOIN` păstrează **toate** rândurile din tabelul din stânga (`produse`). Unde nu găsește pereche, coloanele din dreapta sunt `NULL`.

</details>

## 4. Câte produse are fiecare categorie?

Adăugați o categorie nouă, încă goală:

```sql
INSERT INTO categorii (nume) VALUES ('Sandvișuri');
```

Pornind de la categorii, numărați produsele:

```sql
SELECT c.nume, COUNT(p.id) AS produse
FROM categorii c
LEFT JOIN produse p ON p.categorie_id = c.id
GROUP BY c.id, c.nume
ORDER BY c.nume;
```

```text
+--------------+---------+
| nume         | produse |
+--------------+---------+
| Băuturi reci |       1 |
| Cafea        |       4 |
| Deserturi    |       3 |
| Sandvișuri   |       0 |
+--------------+---------+
```

**Experiment:** înlocuiți `COUNT(p.id)` cu `COUNT(*)`. Ce număr apare la Sandvișuri?

<details>
<summary>Ce se întâmplă</summary>

1. `LEFT JOIN` păstrează categoria Sandvișuri și pune `NULL` în coloanele produsului. Rezultatul are un rând pentru ea.
2. `COUNT(*)` numără rândurile: 1.
3. `COUNT(p.id)` numără doar valorile care nu sunt `NULL` ([Lab 12.4](Lab12.4-Totaluri)): 0, răspunsul corect.

</details>

Exercițiu: puneți apa în categoria „Băuturi reci”. Verificați cu interogarea de mai sus: „Băuturi reci” trebuie să aibă 2 produse.

<details>
<summary>Soluție</summary>

```sql
SELECT id FROM produse WHERE nume = 'Apă plată';
UPDATE produse SET categorie_id = 3 WHERE id = 9;
```

Folosiți `id`-urile voastre, dacă sunt altele.

</details>

## Checkpoint

* Ce face `JOIN ... ON ...`?
* De ce scrieți `produse.nume` și nu doar `nume`?
* Ce se întâmplă, într-un `JOIN`, cu un produs fără categorie?
* Ce face `LEFT JOIN` diferit?
* De ce `COUNT(p.id)` și nu `COUNT(*)` când numărați produsele pe categorii?

**Pasul următor:** [4. Ștergerea unei categorii](Lab13.4-Stergerea-unei-categorii)
