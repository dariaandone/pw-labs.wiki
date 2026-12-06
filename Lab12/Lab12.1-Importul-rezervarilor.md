# 1. Importul rezervărilor

**Obiectiv:** aduceți toate rezervările din fișierul CSV în tabelul `rezervari`, dintr-o singură comandă, și vedeți cum se transformă textul din fișier în valori cu tip.

## 1. Fișierul

Într-un terminal Linux:

```bash
wc -l ~/date/rezervari.csv
head -n 3 ~/date/rezervari.csv
```

```text
47 /home/student/date/rezervari.csv
"2026-11-27 10:52:00",2026-11-30,18:00,5,interior,"Sorin Dinu",0757938347,sorin@example.com,,"Avem un cărucior pentru copil.",da
...
```

47 de rezervări, câte una pe linie, cu valorile despărțite prin virgulă, în ordinea din [Lab 10](Lab10.0-Pregatire). Datele din fișierul vostru sunt altele: rezervările sunt create în jurul zilei în care ați rulat scriptul.

Comparați cu tabelul:

| În fișier | În tabel |
| --------- | -------- |
| câmp gol, de exemplu `,,` la e-mail | `NULL` |
| `da` / `nu` la newsletter | `TRUE` / `FALSE` |
| nu există | `id`, completat de server |

Importul trebuie să facă aceste transformări.

## 2. Experiment: serverul citește fișiere?

În `mysql>`, încercați să citiți fișierul direct din folderul vostru:

```sql
LOAD DATA INFILE '/home/student/date/rezervari.csv' INTO TABLE rezervari;
```

**Predicție:** reușește?

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1290 (HY000): The MySQL server is running with the --secure-file-priv option so it cannot execute this statement
```

Fișierul nu e citit de programul `mysql` din terminal, ci de **serverul** MySQL, care rulează ca utilizatorul `mysql`. Dacă serverul ar putea citi orice fișier, o comandă SQL strecurată de un atacator ar putea citi, de exemplu, `/etc/passwd` sau codul site-ului.

De aceea serverul citește fișiere dintr-un singur folder:

```sql
SHOW VARIABLES LIKE 'secure_file_priv';
```

```text
+------------------+-----------------------+
| Variable_name    | Value                 |
+------------------+-----------------------+
| secure_file_priv | /var/lib/mysql-files/ |
+------------------+-----------------------+
```

E aceeași idee ca la Nginx în [Lab 3.1](Lab3.1-Permisiuni): un server are acces doar unde trebuie.

</details>

Copiați fișierul în folderul permis, din terminalul Linux:

```bash
sudo cp ~/date/rezervari.csv /var/lib/mysql-files/
```

## 3. Importul

În `mysql>`:

```sql
LOAD DATA INFILE '/var/lib/mysql-files/rezervari.csv'
INTO TABLE rezervari
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
(creata_la, data, ora, persoane, zona, nume, telefon, @email, @ocazie, @mesaj, @newsletter)
SET email = NULLIF(@email, ''),
    ocazie = NULLIF(@ocazie, ''),
    mesaj = NULLIF(@mesaj, ''),
    newsletter = (@newsletter = 'da');
```

```text
Query OK, 47 rows affected (0.01 sec)
Records: 47  Deleted: 0  Skipped: 0  Warnings: 0
```

Citiți comanda pe rânduri:

| Rând | Ce face |
| ---- | ------- |
| `LOAD DATA INFILE '...'` | citește fișierul, linie cu linie |
| `INTO TABLE rezervari` | fiecare linie devine un rând în tabel |
| `FIELDS TERMINATED BY ','` | valorile sunt despărțite prin virgulă |
| `OPTIONALLY ENCLOSED BY '"'` | unele valori sunt între ghilimele: cele cu spații sau virgule, ca `"Sorin Dinu"`. Ghilimelele nu fac parte din valoare |
| `(creata_la, data, ...)` | a câta valoare din linie intră în ce coloană |
| `@email` | valoarea nu intră direct în tabel, ci într-o **variabilă**, ca s-o puteți transforma |
| `NULLIF(@email, '')` | `NULL` dacă valoarea e textul gol, altfel valoarea însăși |
| `(@newsletter = 'da')` | o comparație: `1` (adevărat) pentru `da`, `0` (fals) pentru `nu` |

> [!WARNING]
> Rulați importul **o singură dată**. A doua oară, toate rezervările apar de două ori. Dacă s-a întâmplat, rulați din nou scriptul de [Pregătire](Lab12.0-Pregatire) și reluați această pagină.

Ștergeți copia, nu mai e nevoie de ea:

```bash
sudo rm /var/lib/mysql-files/rezervari.csv
```

## 4. Verificați

```sql
SELECT COUNT(*) FROM rezervari;
```

```text
+----------+
| COUNT(*) |
+----------+
|       49 |
+----------+
```

Cele 2 rezervări din Laboratorul 11 și cele 47 din fișier. `COUNT(*)` numără rândurile. O folosiți pe larg în pagina 4.

Primele rezervări, doar câteva coloane:

```sql
SELECT id, data, ora, nume, email, ocazie, newsletter FROM rezervari LIMIT 5;
```

```text
+----+------------+----------+-------------+--------------------+------------+------------+
| id | data       | ora      | nume        | email              | ocazie     | newsletter |
+----+------------+----------+-------------+--------------------+------------+------------+
|  1 | 2027-02-14 | 19:00:00 | Andrei Stan | andrei@example.com | aniversare |          1 |
|  2 | 2027-02-14 | 12:30:00 | Maria Pop   | NULL               | NULL       |          0 |
|  3 | 2026-11-30 | 18:00:00 | Sorin Dinu  | sorin@example.com  | NULL       |          1 |
|  4 | 2026-11-30 | 19:30:00 | Sorin Dinu  | NULL               | NULL       |          0 |
|  5 | 2026-11-30 | 19:30:00 | Ștefan Ilie | NULL               | NULL       |          0 |
+----+------------+----------+-------------+--------------------+------------+------------+
```

În loc de `*`, scrieți coloanele care vă interesează, în ordinea în care vreți să le vedeți. `LIMIT 5` oprește rezultatul după 5 rânduri.

Câmpurile goale au devenit `NULL`, iar `da`/`nu` au devenit `1`/`0`.

## 5. Rezervarea cu `<script>`

Vă amintiți rezervarea din [Lab 10.1](Lab10.1-Panoul-de-administrare), cu un script în loc de nume? A venit și ea, odată cu celelalte:

```sql
SELECT nume FROM rezervari WHERE nume LIKE '%script%';
```

```text
+-----------------------------------------------------------------------------+
| nume                                                                        |
+-----------------------------------------------------------------------------+
| <script>document.querySelector('h1').textContent='Titlu modificat'</script> |
+-----------------------------------------------------------------------------+
```

> **Întrebare:** baza de date verifică tipurile. De ce a primit totuși acest „nume”?

<details>
<summary>Răspuns</summary>

Pentru că e un text de 75 de caractere, iar coloana primește orice text de cel mult 100. Pentru MySQL, `<` e un caracter ca oricare altul: baza de date nu știe nimic despre HTML.

Datele rămân așa cum le-a trimis vizitatorul. Ce le face sigure e afișarea: `e()` din [Lab 9.2](Lab9.2-XSS), aplicată la fiecare valoare citită din baza de date, exact ca la cele citite din fișier.

</details>

## Checkpoint

* Cine citește fișierul la `LOAD DATA INFILE`: programul `mysql` sau serverul?
* De ce poate citi serverul fișiere doar din `/var/lib/mysql-files/`?
* Ce face `NULLIF(@email, '')`?
* Cum a devenit `da` valoarea `1`?
* De ce baza de date nu oprește un nume cu `<script>`? Unde se oprește atacul?

**Pasul următor:** [2. Filtrare cu `WHERE`](Lab12.2-Filtrare)
