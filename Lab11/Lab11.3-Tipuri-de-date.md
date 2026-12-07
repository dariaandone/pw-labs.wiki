# 3. Tipuri de date

**Obiectiv:** alegeți tipul potrivit pentru fiecare coloană, vedeți ce se strică atunci când tipul e greșit și creați tabelul rezervărilor.

## 1. Tipurile pe care le folosiți

| Tip | Ce păstrează | Exemplu |
| --- | ------------ | ------- |
| `INT` | număr întreg, până la aproximativ 2 miliarde | `id`, numărul de bucăți |
| `TINYINT UNSIGNED` | număr întreg mic, de la 0 la 255 | numărul de persoane |
| `DECIMAL(6,2)` | număr cu zecimale exacte | prețuri, sume de bani |
| `VARCHAR(n)` | text de cel mult `n` caractere | nume, e-mail |
| `CHAR(n)` | rezervă o lungime fixă `n` și completează valorile mai scurte cu spații; nu validează singur numărul exact de caractere, lungimea o verifică PHP | un telefon de 10 cifre |
| `DATE` | o dată: `'2026-12-24'` | data rezervării |
| `TIME` | o oră: `'18:30'` | ora rezervării |
| `DATETIME` | dată și oră: `'2026-12-24 18:30:00'` | când s-a făcut rezervarea |
| `BOOLEAN` | adevărat sau fals | newsletter da/nu |
| `ENUM('a', 'b')` | doar una dintre valorile din listă | `'interior'` sau `'terasa'` |

Datele și orele se scriu mereu în ordinea **an-lună-zi** și **oră:minut**, ca în câmpurile `type="date"` și `type="time"` din [Lab 7.1](Lab7.1-Elementele-formularului).

## 2. Un tabel de încercări

Creați un tabel doar pentru experimente. Îl ștergeți la final.

```sql
CREATE TABLE teste (
    telefon_numar INT,
    telefon_text CHAR(10),
    pret_float FLOAT,
    pret_decimal DECIMAL(6,2),
    zi DATE,
    scurt VARCHAR(5)
);
```

Fără `NOT NULL`: orice coloană poate rămâne goală, ca să puteți completa câte una pe rând.

## 3. Experiment: telefonul ca număr

```sql
INSERT INTO teste (telefon_numar, telefon_text) VALUES (0722123456, '0722123456');
SELECT telefon_numar, telefon_text FROM teste;
```

**Predicție:** cele două coloane arată la fel?

<details>
<summary>Ce se întâmplă</summary>

```text
+---------------+--------------+
| telefon_numar | telefon_text |
+---------------+--------------+
|     722123456 | 0722123456   |
+---------------+--------------+
```

Ca număr, `0722123456` e același lucru cu `722123456`: zeroul din față nu are valoare, așa că dispare. Încercați și `INSERT INTO teste (telefon_numar) VALUES (9999999999);`: primiți `Out of range value`, pentru că numărul trece de limita lui `INT`.

Un telefon e alcătuit din cifre, dar **nu e un număr**: nu se adună, nu se înmulțește, iar zeroul din față contează. La fel codul poștal, CNP-ul, numărul de card. Se păstrează ca text.

</details>

## 4. Experiment: prețurile cu zecimale

```sql
INSERT INTO teste (pret_float, pret_decimal) VALUES (0.1, 0.1), (0.2, 0.2);
SELECT SUM(pret_float), SUM(pret_decimal) FROM teste;
```

`SUM` adună valorile din coloană. Despre ea, mai multe în [Lab 12.4](Lab12.4-Totaluri).

**Predicție:** cât face 0.1 + 0.2?

<details>
<summary>Ce se întâmplă</summary>

```text
+---------------------+-------------------+
| SUM(pret_float)     | SUM(pret_decimal) |
+---------------------+-------------------+
| 0.30000000447034836 |              0.30 |
+---------------------+-------------------+
```

`FLOAT` păstrează numerele în baza 2, ca procesorul. Acolo, 0.1 nu se poate scrie exact, la fel cum 1/3 nu se poate scrie exact cu zecimale: 0.3333... Eroarea e mică, dar la mii de bonuri ajunge la bani lipsă din casă, iar `SUM(pret_float) = 0.3` dă fals.

`DECIMAL` păstrează cifrele exact așa cum le-ați scris. **Banii se păstrează mereu în `DECIMAL`.**

</details>

## 5. Experiment: valori care nu se potrivesc

Încercați, pe rând:

```sql
INSERT INTO teste (zi) VALUES ('2027-02-30');
INSERT INTO teste (zi) VALUES ('30.01.2027');
INSERT INTO teste (telefon_numar) VALUES ('abc');
INSERT INTO teste (scurt) VALUES ('cafenea');
```

**Predicție:** care dintre ele intră în tabel?

<details>
<summary>Ce se întâmplă</summary>

Niciuna:

```text
ERROR 1292 (22007): Incorrect date value: '2027-02-30' for column 'zi' at row 1
ERROR 1292 (22007): Incorrect date value: '30.01.2027' for column 'zi' at row 1
ERROR 1366 (HY000): Incorrect integer value: 'abc' for column 'telefon_numar' at row 1
ERROR 1406 (22001): Data too long for column 'scurt' at row 1
```

* 30 februarie nu există. MySQL cunoaște calendarul, inclusiv anii bisecți.
* Data trebuie scrisă `an-lună-zi`. Formatul românesc e doar pentru afișare.
* `'abc'` nu e număr.
* `'cafenea'` are 7 caractere, coloana primește cel mult 5. MySQL nu taie textul pe ascuns, refuză tot rândul.

</details>

În fișierul CSV, coloana `persoane` putea conține orice: `abc`, `-3`, `2.5`. Într-o coloană `TINYINT UNSIGNED`, nimic din acestea nu intră.

Ștergeți tabelul de încercări:

```sql
DROP TABLE teste;
```

> [!WARNING]
> `DROP TABLE` șterge tabelul cu tot cu date, fără să ceară confirmare și fără coș de gunoi. Verificați de două ori numele înainte de **Enter**.

## 6. Exercițiu: tabelul rezervărilor

Rezervările din `~/date/rezervari.csv` trebuie să treacă în MySQL. Uitați-vă la câteva linii, într-un terminal Linux:

```bash
head -n 5 ~/date/rezervari.csv
```

Alegeți tipul și regulile fiecărei coloane, înainte să deschideți soluția:

| Coloana | Exemplu din fișier | Tipul vostru | Obligatorie? |
| ------- | ------------------ | ------------ | ------------ |
| `creata_la` | `2026-11-27 10:52:00` | | |
| `data` | `2026-11-30` | | |
| `ora` | `18:00` | | |
| `persoane` | `5` (de la 1 la 10) | | |
| `zona` | `interior` sau `terasa` | | |
| `nume` | `Sorin Dinu` (cel mult 100 de caractere) | | |
| `telefon` | `0757938347` | | |
| `email` | `sorin@example.com` sau nimic | | |
| `ocazie` | `aniversare`, `afaceri` sau nimic | | |
| `mesaj` | text de cel mult 500 de caractere, sau nimic | | |
| `newsletter` | `da` sau `nu` | | |

Folosiți regulile din `rezerva.php` ([Lab 9.3](Lab9.3-Validare-pe-server)): ce e obligatoriu în formular e `NOT NULL` și în tabel.

<details>
<summary>Soluție</summary>

```sql
CREATE TABLE rezervari (
    id INT AUTO_INCREMENT PRIMARY KEY,
    creata_la DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data DATE NOT NULL,
    ora TIME NOT NULL,
    persoane TINYINT UNSIGNED NOT NULL,
    zona ENUM('interior', 'terasa') NOT NULL,
    nume VARCHAR(100) NOT NULL,
    telefon CHAR(10) NOT NULL,
    email VARCHAR(255) NULL,
    ocazie ENUM('aniversare', 'afaceri') NULL,
    mesaj VARCHAR(500) NULL,
    newsletter BOOLEAN NOT NULL DEFAULT FALSE
);
```

| Alegere | De ce |
| ------- | ----- |
| `id` nou | fișierul nu avea un număr pentru rezervare. Fără el, o rezervare nu poate fi anulată sigur (vă amintiți provocarea 3 din [Lab 10](Lab10-Provocari)) |
| `DEFAULT CURRENT_TIMESTAMP` | dacă nu spuneți altceva, serverul pune momentul în care a primit rândul |
| `ENUM` la `zona` | doar cele două valori din formular. Orice altceva e refuzat |
| `email`, `ocazie`, `mesaj` cu `NULL` | sunt opționale în formular. „Nicio ocazie” se păstrează ca `NULL`, nu ca text gol |
| `newsletter` `BOOLEAN` | răspunsul e da sau nu, deci adevărat sau fals |
| `VARCHAR(255)` la e-mail | o adresă de e-mail poate fi lungă. 255 e alegerea obișnuită |

Dacă ați ales altceva la o coloană, nu e neapărat greșit. Important e să știți de ce ați ales așa.

</details>

Creați tabelul cu comanda din soluție, apoi verificați:

```sql
DESCRIBE rezervari;
```

## Checkpoint

* De ce telefonul se păstrează ca text, nu ca număr?
* De ce banii se păstrează în `DECIMAL`, nu în `FLOAT`?
* În ce format se scriu datele și orele în SQL?
* Ce face MySQL cu un text prea lung pentru coloană?
* Ce face `ENUM`?

**Pasul următor:** [4. Adăugarea datelor](Lab11.4-Adaugarea-datelor)
