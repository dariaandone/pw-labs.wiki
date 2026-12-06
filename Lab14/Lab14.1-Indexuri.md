# 1. Indexuri

**Obiectiv:** refaceți experimentul cu 300 000 de rezervări din [Lab 10.4](Lab10.4-Limitele-fisierelor), de data aceasta în MySQL, și vedeți cum un index schimbă felul în care serverul caută.

## 1. 300 000 de rezervări

În Lab 10.4, programul PHP a dat `500`: încerca să încarce tot fișierul în memorie, ca să găsească câteva rânduri. Generați aceleași date de test, direct în tabel:

```sql
SET SESSION cte_max_recursion_depth = 300000;

INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon)
WITH RECURSIVE numere AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM numere WHERE i < 300000
)
SELECT CURDATE() - INTERVAL (i % 3000) DAY - INTERVAL 30 DAY,
       '18:00', 2, 'interior', CONCAT('Client de test ', i), '0700000000'
FROM numere;
```

```text
Query OK, 300000 rows affected (1.54 sec)
```

Nu trebuie să înțelegeți fiecare rând al comenzii. Pe scurt: `WITH RECURSIVE numere` produce numerele de la 1 la 300 000, iar pentru fiecare număr `i` se adaugă o rezervare de test. Rezervările sunt împrăștiate pe 3 000 de zile din trecut, deci nu se amestecă cu cele reale.

```sql
SELECT COUNT(*) FROM rezervari;
```

## 2. Cât îl costă pe server o căutare?

Rezervările de mâine, ca în panou:

```sql
SELECT nume, ora, persoane FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY;
```

```text
5 rows in set (0.07 sec)
```

MySQL nu a dat eroare, ca PHP. Dar ce a făcut pentru cele 5 rânduri? Puneți `EXPLAIN` în fața aceleiași comenzi:

```sql
EXPLAIN SELECT nume, ora, persoane FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY\G
```

```text
         type: ALL
possible_keys: NULL
          key: NULL
         rows: 300048
```

`EXPLAIN` nu execută comanda. Arată **planul**: cum o va executa serverul.

| Rând | Ce înseamnă |
| ---- | ----------- |
| `type: ALL` | serverul citește **toate** rândurile tabelului |
| `key: NULL` | nu are niciun index pe care să-l folosească |
| `rows: 300048` | estimează că trebuie să se uite la 300 048 de rânduri |

E ce făcea și PHP cu fișierul: citește tot ca să găsească 5 rânduri. Serverul o face mai repede și fără să încarce tot în memorie, dar munca e aceeași. 0.07 secunde par puțin. Înmulțiți însă cu fiecare deschidere a panoului, de către fiecare angajat, la fiecare reîmprospătare.

## 3. Indexul

```sql
CREATE INDEX idx_data ON rezervari (data);
```

Un **index** e o listă separată, ordonată după `data`, în care fiecare dată are lângă ea locul rândurilor din tabel. Ca indexul de la sfârșitul unei cărți: căutați cuvântul în ordine alfabetică și mergeți direct la pagină, fără să citiți toată cartea.

Rulați din nou căutarea și `EXPLAIN`:

```sql
SELECT nume, ora, persoane FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY;

EXPLAIN SELECT nume, ora, persoane FROM rezervari
WHERE data = CURDATE() + INTERVAL 1 DAY\G
```

**Predicție:** ce se schimbă în `type`, `key` și `rows`?

<details>
<summary>Ce se întâmplă</summary>

```text
5 rows in set (0.00 sec)

         type: ref
possible_keys: idx_data
          key: idx_data
         rows: 5
```

Serverul folosește indexul `idx_data` și se uită la **5 rânduri**, nu la 300 048. Rezultatul e același, munca e de 60 000 de ori mai mică.

</details>

## 4. Experiment: unde nu ajută indexul

Căutați un client după o bucată din nume:

```sql
EXPLAIN SELECT COUNT(*) FROM rezervari WHERE nume LIKE '%Ionescu%'\G
```

**Predicție:** ce `type` apare? Ar ajuta un index pe `nume`?

<details>
<summary>Ce se întâmplă</summary>

`type: ALL`, `rows: 300048`. Chiar și cu un index pe `nume`, rezultatul ar fi același: un index ordonat alfabetic ajută când știți **începutul** textului (`'Ionescu%'`), la fel cum, într-o carte de telefon, găsiți repede numele care încep cu „Ion”, dar nu și pe cele care conțin „escu” undeva la mijloc.

</details>

## 5. Indexurile pe care le aveți deja

```sql
SHOW INDEX FROM rezervari;
SHOW INDEX FROM produse;
```

* `idx_data` pe `rezervari.data`: cel creat de voi.
* `PRIMARY` pe `id`: cheia primară are mereu un index. De aceea `WHERE id = 21` e mereu rapid.
* `fk_produse_categorie` pe `produse.categorie_id`: creat automat odată cu cheia străină ([Lab 13.2](Lab13.2-Categorii-si-cheia-straina)), ca serverul să găsească repede produsele unei categorii.

> **Întrebare:** de ce nu puneți un index pe fiecare coloană, ca să fie totul rapid?

<details>
<summary>Răspuns</summary>

Pentru că fiecare index trebuie ținut la zi. La fiecare `INSERT`, `UPDATE` sau `DELETE`, serverul modifică și tabelul, și toate indexurile lui. Un index ocupă și spațiu pe disc.

Se pun indexuri pe coloanele după care **căutați des**: cele din `WHERE`, din `JOIN ... ON` și din `ORDER BY` ale interogărilor folosite pe site. Pentru cafenea: `data`, pentru panou.

</details>

## 6. Curățenie

Ștergeți rezervările de test:

```sql
DELETE FROM rezervari WHERE nume LIKE 'Client de test %';
SELECT COUNT(*) FROM rezervari;
```

Ștergerea durează câteva secunde: serverul scoate 300 000 de rânduri din tabel **și** din index. Indexul `idx_data` rămâne: e util și pentru rezervările reale.

## Checkpoint

* Ce face `EXPLAIN`? Ce înseamnă `type: ALL`?
* Ce este un index? Cu ce seamănă?
* De ce nu ajută un index la `LIKE '%Ionescu%'`?
* Ce coloane au index fără să-l fi creat voi?
* Ce costă un index?

**Pasul următor:** [2. Doi oameni deodată](Lab14.2-Doi-oameni-deodata)
