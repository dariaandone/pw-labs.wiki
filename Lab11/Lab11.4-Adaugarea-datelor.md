# 4. Adăugarea datelor

**Obiectiv:** puneți tot meniul în tabelul `produse` și primele rezervări în `rezervari`, scriind comenzile SQL într-un fișier.

## 1. Comenzile într-un fișier

Comenzile lungi se scriu greu direct în `mysql>`: o greșeală pe rândul 5 înseamnă să le scrieți pe toate din nou. Se scriu într-un fișier, iar fișierul se trimite serverului.

În VS Code, creați folderul `sql` în folderul personal și fișierul `~/sql/meniu.sql`:

```sql
-- Restul meniului cafenelei. Espresso e deja in tabel.
INSERT INTO produse (nume, pret, pret_mare) VALUES
    ('Cappuccino', 12, 15),
    ('Latte', 13, 16),
    ('Flat white', 14, NULL),
    ('Cheesecake cu vișine', 18, NULL),
    ('Brioșă cu afine', 11, NULL),
    ('Tartă cu lămâie', 16, NULL),
    ('Limonadă cu mentă', 14, NULL);
```

| Cod | Ce înseamnă |
| --- | ----------- |
| `--` | comentariu până la sfârșitul rândului, ca `//` în PHP. Spațiul de după `--` e obligatoriu |
| mai multe paranteze după `VALUES` | mai multe rânduri, într-o singură comandă |
| `NULL` | fără ghilimele: nu e textul „NULL”, ci lipsa valorii |

Într-un terminal Linux (nu în `mysql>`), trimiteți fișierul:

```bash
sudo mysql cafenea < ~/sql/meniu.sql
```

`<` trimite conținutul fișierului ca și cum l-ați fi tastat. Dacă nu apare nimic, totul a mers.

> [!WARNING]
> Rulați fișierul **o singură dată**. A doua oară, produsele apar de două ori, cu alte `id`-uri. Dacă s-a întâmplat, nu ștergeți încă nimic: în [Lab 13.1](Lab13.1-Modificare-si-stergere) învățați cum.

În `mysql>`:

```sql
SELECT * FROM produse;
```

```text
+----+----------------------+-------+-----------+------------+
| id | nume                 | pret  | pret_mare | disponibil |
+----+----------------------+-------+-----------+------------+
|  1 | Espresso             |  9.00 |     12.00 |          1 |
|  2 | Cappuccino           | 12.00 |     15.00 |          1 |
|  3 | Latte                | 13.00 |     16.00 |          1 |
|  4 | Flat white           | 14.00 |      NULL |          1 |
|  5 | Cheesecake cu vișine | 18.00 |      NULL |          1 |
|  6 | Brioșă cu afine      | 11.00 |      NULL |          1 |
|  7 | Tartă cu lămâie      | 16.00 |      NULL |          1 |
|  8 | Limonadă cu mentă    | 14.00 |      NULL |          1 |
+----+----------------------+-------+-----------+------------+
```

Diacriticele au ajuns întregi. Dacă vedeți `viÈ™ine` sau `?`, citiți [Probleme frecvente](Probleme-frecvente), la „Diacriticele apar stricate în MySQL”.

## 2. Prima rezervare

O rezervare completă, cu toate câmpurile:

```sql
INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon, email, ocazie, mesaj, newsletter)
VALUES ('2027-02-14', '19:00', 2, 'interior', 'Andrei Stan', '0721000111',
        'andrei@example.com', 'aniversare', 'O masă la geam, vă rog.', TRUE);
```

Și una cu doar câmpurile obligatorii:

```sql
INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon)
VALUES ('2027-02-14', '12:30', 3, 'terasa', 'Maria Pop', '0745000222');
```

Citiți-le:

```sql
SELECT * FROM rezervari;
```

**Predicție:** ce valori au, la a doua rezervare, coloanele pe care nu le-ați scris?

<details>
<summary>Ce se întâmplă</summary>

| Coloana | Valoarea | De unde |
| ------- | -------- | ------- |
| `id` | 2 | `AUTO_INCREMENT` |
| `creata_la` | momentul de acum, în UTC | `DEFAULT CURRENT_TIMESTAMP` |
| `email`, `ocazie`, `mesaj` | `NULL` | pot lipsi, nu au valoare implicită |
| `newsletter` | 0 | `DEFAULT FALSE` |

Ora `'19:00'` apare ca `19:00:00`: `TIME` are și secunde.

Tabelul e mai lat decât terminalul. Pentru tabele late, terminați comanda cu `\G` în loc de `;`. Fiecare rând se afișează pe verticală, câte o coloană pe linie:

```sql
SELECT * FROM rezervari WHERE id = 2\G
```

`WHERE id = 2` păstrează doar rândul cu `id` 2. Despre `WHERE`, în [Lab 12.2](Lab12.2-Filtrare).

</details>

## 3. Experiment: o rezervare greșită

Un formular trimis cu `curl` poate conține orice ([Lab 9.3](Lab9.3-Validare-pe-server)). Să zicem că validarea din PHP ar lipsi.

**Predicție:** care dintre aceste rezervări intră în tabel?

```sql
INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon)
VALUES ('2027-02-14', '12:00', 2, 'gradina', 'Ion', '0700000000');

INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon)
VALUES ('2027-02-14', '12:00', -1, 'interior', 'Ion', '0700000000');

INSERT INTO rezervari (data, ora, persoane, zona, nume, telefon)
VALUES ('2027-02-14', '12:00', 50, 'interior', 'Ion', '0700000000');
```

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1265 (01000): Data truncated for column 'zona' at row 1
ERROR 1264 (22003): Out of range value for column 'persoane' at row 1
Query OK, 1 row affected (0.00 sec)
```

* `'gradina'` nu e în lista `ENUM`.
* `-1` nu încape într-o coloană `UNSIGNED`, care primește doar numere de la 0 în sus.
* **50 de persoane intră.** Pentru `TINYINT UNSIGNED`, 50 e o valoare bună. Regula „cel mult 10 persoane” e a cafenelei, nu a tipului de date.

Tipurile de date opresc valorile fără sens. Regulile afacerii (cel mult 10 persoane, rezervări doar de azi încolo, între 07:30 și 19:30) rămân în validarea din PHP.

</details>

Rezervarea cu 50 de persoane e acum în tabel. Ștergeți-o:

```sql
DELETE FROM rezervari WHERE persoane = 50;
```

`DELETE` șterge rândurile care respectă condiția din `WHERE`. O folosiți pe larg în [Lab 13.1](Lab13.1-Modificare-si-stergere).

## 4. Ce urmează

Ați scris de mână 8 produse și 2 rezervări. Fișierul `~/date/rezervari.csv` mai are câteva zeci de rezervări, iar o cafenea reală are mii.

```bash
wc -l ~/date/rezervari.csv
```

În Laboratorul 12 le aduceți pe toate în tabel, dintr-o singură comandă, și începeți să puneți întrebări: cine vine mâine, câte persoane vin vineri seara, care e ora cea mai aglomerată.

Ieșiți din `mysql` cu `exit`.

## Checkpoint

* De ce se scriu comenzile lungi într-un fișier? Cum îl trimiteți serverului?
* Cum adăugați mai multe rânduri cu un singur `INSERT`?
* Ce primește o coloană pe care nu o scrieți în `INSERT`?
* Ce face `\G` la sfârșitul unei comenzi?
* Ce reguli opresc tipurile de date și ce reguli rămân în PHP?

**Pasul următor:** [Provocări opționale](Lab11-Provocari)

**Laboratorul următor:** [Laborator 12: Pregătire](Lab12.0-Pregatire)
