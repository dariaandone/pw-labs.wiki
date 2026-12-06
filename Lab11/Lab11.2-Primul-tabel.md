# 2. Baza de date și primul tabel

**Obiectiv:** creați baza de date a cafenelei și tabelul cu produsele din meniu, apoi adăugați primul produs.

## 1. Baza de date

În `mysql>`:

```sql
CREATE DATABASE cafenea;
SHOW DATABASES;
```

Apare `cafenea` în listă. Spuneți-i acum serverului că lucrați în ea:

```sql
USE cafenea;
```

```text
Database changed
```

De acum, toate comenzile se referă la baza `cafenea`, până la `USE` altă bază sau până ieșiți din `mysql`.

> [!TIP]
> Data viitoare puteți intra direct în bază: `sudo mysql cafenea`.

## 2. De la tablou la tabel

În [Lab 8.3](Lab8.3-Tablouri-si-bucle), meniul era un tablou PHP, scris direct în `meniu.php`:

```php
$cafea = [
    ['nume' => 'Espresso',   'mic' => 9,  'mare' => 12],
    ['nume' => 'Flat white', 'mic' => 14, 'mare' => null],
];
```

Într-o bază de date, aceleași informații stau într-un **tabel**: fiecare produs e un **rând**, fiecare informație despre produs e o **coloană**.

| id | nume | pret | pret_mare | disponibil |
| -- | ---- | ---- | --------- | ---------- |
| 1 | Espresso | 9.00 | 12.00 | 1 |
| 2 | Flat white | 14.00 | NULL | 1 |

Diferența față de tabloul PHP: înainte să puneți vreun rând, îi spuneți serverului **ce coloane are tabelul și ce fel de valori primește fiecare**.

## 3. Tabelul `produse`

```sql
CREATE TABLE produse (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nume VARCHAR(100) NOT NULL,
    pret DECIMAL(6,2) NOT NULL,
    pret_mare DECIMAL(6,2) NULL,
    disponibil BOOLEAN NOT NULL DEFAULT TRUE
);
```

O comandă pe mai multe rânduri: promptul devine `->` până la `;`.

| Coloana | Tipul și regulile | Ce înseamnă |
| ------- | ----------------- | ----------- |
| `id` | `INT` | număr întreg |
| | `AUTO_INCREMENT` | serverul îl completează singur: 1, 2, 3... |
| | `PRIMARY KEY` | **cheia primară**: identifică un rând. Nu pot exista două rânduri cu același `id` |
| `nume` | `VARCHAR(100)` | text de cel mult 100 de caractere |
| | `NOT NULL` | obligatoriu |
| `pret` | `DECIMAL(6,2)` | număr cu exact 2 zecimale, cel mult 6 cifre în total: până la 9999.99 |
| `pret_mare` | `NULL` | poate lipsi: nu orice produs are porție mare |
| `disponibil` | `BOOLEAN` | adevărat sau fals |
| | `DEFAULT TRUE` | dacă nu spuneți nimic, produsul e disponibil |

`NULL` înseamnă „nu există valoare”. Nu e `0` și nu e textul gol `''`: un Flat white fără porție mare nu costă 0 lei, ci pur și simplu nu există în varianta mare. E exact `null` din tabloul PHP.

> **Întrebare:** de ce are tabelul o coloană `id`, deși numele produsului e deja unic?

<details>
<summary>Răspuns</summary>

Pentru că numele se poate schimba. Dacă mâine „Espresso” devine „Espresso dublu”, rândul rămâne același, cu același `id`. Restul aplicației (comenzi, rezervări, linkuri ca `produs.php?id=1`) se referă la produs prin `id`, care nu se schimbă niciodată. În plus, un număr mic se caută mult mai repede decât un text.

</details>

## 4. Ce ați creat?

```sql
SHOW TABLES;
DESCRIBE produse;
```

```text
+------------+--------------+------+-----+---------+----------------+
| Field      | Type         | Null | Key | Default | Extra          |
+------------+--------------+------+-----+---------+----------------+
| id         | int          | NO   | PRI | NULL    | auto_increment |
| nume       | varchar(100) | NO   |     | NULL    |                |
| pret       | decimal(6,2) | NO   |     | NULL    |                |
| pret_mare  | decimal(6,2) | YES  |     | NULL    |                |
| disponibil | tinyint(1)   | NO   |     | 1       |                |
+------------+--------------+------+-----+---------+----------------+
```

`DESCRIBE` e harta tabelului: coloanele, tipurile, care pot fi `NULL` (`YES`), care e cheia primară (`PRI`).

`BOOLEAN` apare ca `tinyint(1)`: MySQL nu are un tip separat pentru adevărat/fals. Păstrează un număr mic, `1` pentru adevărat și `0` pentru fals.

## 5. Primul produs

```sql
INSERT INTO produse (nume, pret, pret_mare) VALUES ('Espresso', 9, 12);
```

```text
Query OK, 1 row affected (0.01 sec)
```

| Parte | Ce înseamnă |
| ----- | ----------- |
| `INSERT INTO produse` | adaugă un rând în tabelul `produse` |
| `(nume, pret, pret_mare)` | coloanele pe care le completați voi |
| `VALUES ('Espresso', 9, 12)` | valorile, **în aceeași ordine** ca lista coloanelor |

Textul stă între ghilimele simple, numerele nu. `id` și `disponibil` nu apar: le completează serverul.

Citiți tabelul:

```sql
SELECT * FROM produse;
```

```text
+----+----------+------+-----------+------------+
| id | nume     | pret | pret_mare | disponibil |
+----+----------+------+-----------+------------+
|  1 | Espresso | 9.00 |     12.00 |          1 |
+----+----------+------+-----------+------------+
```

`*` înseamnă „toate coloanele”. Serverul a pus singur `id` = 1 și `disponibil` = 1. Prețul are două zecimale, deși ați scris `9`.

## 6. Experiment: regulile tabelului

Încercați, pe rând, comenzile de mai jos.

**Predicție:** care dintre ele reușesc?

```sql
INSERT INTO produse (nume) VALUES ('Latte');
INSERT INTO produse (nume, pret) VALUES ('Latte');
INSERT INTO produse (id, nume, pret) VALUES (1, 'Latte', 13);
SELECT * FROM produs;
```

<details>
<summary>Ce se întâmplă</summary>

Niciuna nu reușește:

```text
ERROR 1364 (HY000): Field 'pret' doesn't have a default value
ERROR 1136 (21S01): Column count doesn't match value count at row 1
ERROR 1062 (23000): Duplicate entry '1' for key 'produse.PRIMARY'
ERROR 1146 (42S02): Table 'cafenea.produs' doesn't exist
```

1. `pret` e `NOT NULL` și nu are valoare implicită: un produs fără preț nu intră în tabel.
2. Două coloane, o singură valoare.
3. Există deja un rând cu `id` = 1, iar cheia primară nu se poate repeta.
4. Tabelul se numește `produse`, nu `produs`.

</details>

Comparați cu fișierul CSV din [Lab 9.4](Lab9.4-Salvarea-rezervarilor): acolo, orice linie ajungea în fișier, iar regulile trebuiau verificate de programul PHP. Aici, tabelul însuși refuză datele care nu respectă regulile, oricine ar încerca să le scrie.

> [!NOTE]
> Asta nu înseamnă că validarea din PHP dispare. Mesajul `Field 'pret' doesn't have a default value` nu e pentru vizitatori. Validarea din `rezerva.php` le spune clar ce au greșit, iar regulile tabelului sunt a doua plasă de siguranță.

## Checkpoint

* Ce face `USE cafenea`?
* Ce este cheia primară? De ce se folosește un `id` numeric?
* Ce înseamnă `NULL`? Cu ce diferă de `0` și de `''`?
* De ce nu apar `id` și `disponibil` în `INSERT`?
* Ce se întâmplă când un `INSERT` nu respectă regulile tabelului?

**Pasul următor:** [3. Tipuri de date](Lab11.3-Tipuri-de-date)
