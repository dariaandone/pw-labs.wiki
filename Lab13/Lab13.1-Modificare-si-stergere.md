# 1. Modificarea și ștergerea

**Obiectiv:** schimbați și ștergeți rânduri cu `UPDATE` și `DELETE`, apoi folosiți o tranzacție ca plasă de siguranță pentru greșelile care nu se mai pot repara.

## 1. Un preț nou

Espressoul se scumpește: porția mică ajunge la 10 lei. Întâi găsiți rândul:

```sql
SELECT id, nume, pret FROM produse WHERE nume = 'Espresso';
```

```text
+----+----------+------+
| id | nume     | pret |
+----+----------+------+
|  1 | Espresso | 9.00 |
+----+----------+------+
```

Apoi îl modificați:

```sql
UPDATE produse SET pret = 10 WHERE id = 1;
```

```text
Query OK, 1 row affected (0.00 sec)
Rows matched: 1  Changed: 1  Warnings: 0
```

| Parte | Ce face |
| ----- | ------- |
| `UPDATE produse` | modifică rânduri din tabelul `produse` |
| `SET pret = 10` | ce coloană primește ce valoare. Mai multe, cu virgulă: `SET pret = 10, pret_mare = 13` |
| `WHERE id = 1` | **care** rânduri. Aceeași condiție ca la `SELECT` |
| `Rows matched: 1` | câte rânduri respectă condiția |
| `Changed: 1` | câte s-au schimbat de fapt |

Rulați aceeași comandă încă o dată: `Rows matched: 1  Changed: 0`. Rândul a fost găsit, dar prețul era deja 10.

Exercițiu: brioșele s-au terminat. Marcați produsul ca indisponibil.

<details>
<summary>Soluție</summary>

```sql
SELECT id, nume FROM produse WHERE nume LIKE 'Brio%';
UPDATE produse SET disponibil = FALSE WHERE id = 6;
```

Produsul rămâne în tabel, cu tot cu preț. Mâine, când vin brioșele, `disponibil` redevine `TRUE`. E mai bine decât să-l ștergeți și să-l scrieți din nou.

</details>

## 2. Experiment: o greșeală de scriere

```sql
UPDATE produse SET pret = 5 WHERE nume = 'Espreso';
```

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

```text
Query OK, 0 rows affected (0.00 sec)
Rows matched: 0  Changed: 0  Warnings: 0
```

Nicio eroare. „Modifică toate produsele numite Espreso” e o comandă corectă: nu există niciunul, deci nu se modifică nimic. Uitați-vă mereu la `Rows matched`. În PHP veți verifica același număr ca să știți dacă modificarea a avut loc.

</details>

## 3. Anularea unei rezervări

Prima cerere a proprietarului din [Lab 10.4](Lab10.4-Limitele-fisierelor): **„Radu Marin a sunat să anuleze.”** Cu fișierul CSV, programul trebuia să rescrie tot fișierul.

Găsiți rezervarea:

```sql
SELECT id, data, ora, nume, telefon FROM rezervari WHERE nume = 'Radu Marin';
```

Notați `id`-ul și ștergeți **doar** acel rând:

```sql
DELETE FROM rezervari WHERE id = 21;
```

Folosiți `id`-ul vostru: poate fi altul decât 21.

> **Întrebare:** de ce ștergeți după `id`, după ce l-ați căutat, și nu direct `WHERE nume = 'Radu Marin'`?

<details>
<summary>Răspuns</summary>

Pentru că Radu Marin poate avea mai multe rezervări, în zile diferite, sau pot exista doi clienți cu același nume. A anunțat că nu vine la o anumită rezervare, nu la toate. `id`-ul identifică exact un rând.

Pe site va fi la fel: butonul **Anulează** trimite `id`-ul rezervării, nu numele clientului.

</details>

## 4. Experiment: fără `WHERE`

`UPDATE` și `DELETE` fără `WHERE` se aplică **tuturor** rândurilor. Nu cer confirmare și nu au **Undo**.

De data aceasta, porniți întâi o **tranzacție**:

```sql
START TRANSACTION;
UPDATE produse SET pret = 0;
SELECT nume, pret FROM produse;
```

**Predicție:** ce prețuri vedeți?

<details>
<summary>Ce se întâmplă</summary>

```text
Rows matched: 8  Changed: 8  Warnings: 0
+----------------------+------+
| nume                 | pret |
+----------------------+------+
| Espresso             | 0.00 |
| Cappuccino           | 0.00 |
...
```

Tot meniul costă 0 lei. Acum anulați:

```sql
ROLLBACK;
SELECT nume, pret FROM produse;
```

Prețurile sunt la loc.

</details>

O **tranzacție** e un grup de comenzi care se aplică toate sau niciuna:

| Comandă | Ce face |
| ------- | ------- |
| `START TRANSACTION` | de aici, modificările sunt doar provizorii |
| `COMMIT` | le păstrează definitiv |
| `ROLLBACK` | le anulează pe toate, până la `START TRANSACTION` |

Fără `START TRANSACTION`, fiecare comandă se păstrează definitiv imediat ce s-a terminat.

Pentru o modificare la care nu sunteți siguri, procedați astfel:

1. Scrieți întâi `SELECT` cu exact același `WHERE` și verificați rândurile.
2. Porniți o tranzacție.
3. Rulați `UPDATE` sau `DELETE` și verificați `Rows matched` și rezultatul.
4. `COMMIT` dacă e bine, `ROLLBACK` dacă nu.

> [!WARNING]
> Comenzile care schimbă structura tabelelor (`CREATE`, `ALTER`, `DROP`) nu pot fi anulate cu `ROLLBACK`. Mai mult, ele închid singure tranzacția deschisă, cu `COMMIT`.

## Checkpoint

* Ce face `UPDATE produse SET pret = 10 WHERE id = 1`?
* Ce înseamnă `Rows matched: 0`? E o eroare?
* De ce se șterge o rezervare după `id`?
* Ce se întâmplă cu `UPDATE` sau `DELETE` fără `WHERE`?
* Ce fac `START TRANSACTION`, `COMMIT` și `ROLLBACK`?

**Pasul următor:** [2. Categorii și cheia străină](Lab13.2-Categorii-si-cheia-straina)
