# 2. Doi oameni deodată

**Obiectiv:** vedeți, cu două terminale, cum pune MySQL în ordine două modificări făcute în același timp, fără să piardă vreuna.

## 1. Problema

A treia cerere a proprietarului din [Lab 10.4](Lab10.4-Limitele-fisierelor): **„Uneori lucrăm amândoi în același timp.”** Cu fișierul CSV, o modificare o putea șterge pe cealaltă, fără nicio eroare: fiecare program citea tot fișierul, își făcea modificarea și scria tot fișierul la loc, peste ce scrisese celălalt.

Simulați doi angajați care lucrează deodată. Aveți nevoie de **două** terminale, fiecare cu `sudo mysql cafenea`. Le numim **A** și **B**. Puneți-le unul lângă altul.

## 2. Experiment: aceeași modificare, în același timp

Ambii angajați scumpesc Espressoul cu 1 leu. Prețul de pornire:

```sql
SELECT pret FROM produse WHERE id = 1;
```

```text
10.00
```

În **A**, porniți o tranzacție și faceți modificarea, **fără** `COMMIT`:

```sql
START TRANSACTION;
UPDATE produse SET pret = pret + 1 WHERE id = 1;
```

`pret = pret + 1`: noua valoare se calculează din cea existentă.

În **B**, citiți prețul:

```sql
SELECT pret FROM produse WHERE id = 1;
```

**Predicție:** ce preț vede B: 10 sau 11?

<details>
<summary>Ce se întâmplă</summary>

10. Modificarea lui A nu e încă definitivă: A poate oricând să dea `ROLLBACK`. Până la `COMMIT`, ceilalți văd valoarea veche. Nimeni nu vede o modificare făcută pe jumătate.

</details>

Tot în **B**, faceți aceeași modificare:

```sql
UPDATE produse SET pret = pret + 1 WHERE id = 1;
```

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

Nimic. Terminalul B **așteaptă**, fără să afișeze vreun mesaj. Rândul Espressoului e „blocat” de tranzacția lui A, iar B trebuie să aștepte până când A termină.

</details>

În **A**, terminați tranzacția:

```sql
COMMIT;
```

Uitați-vă imediat în B: comanda s-a terminat, cu timpul de așteptare:

```text
Query OK, 1 row affected (8.42 sec)
```

Citiți prețul în oricare terminal:

```sql
SELECT pret FROM produse WHERE id = 1;
```

**Predicție:** 11 sau 12?

<details>
<summary>Ce se întâmplă</summary>

12. B a așteptat ca A să termine, apoi a calculat `pret + 1` pornind de la valoarea lui A, adică 11. Nicio modificare nu s-a pierdut.

```text
Timp   A                                   B
 1     START TRANSACTION
 2     UPDATE: 10 → 11 (blochează rândul)
 3                                         SELECT: vede 10
 4                                         UPDATE: așteaptă...
 5     COMMIT (deblochează)
 6                                         UPDATE: 11 → 12
```

</details>

Puneți prețul la loc:

```sql
UPDATE produse SET pret = 10 WHERE id = 1;
```

## 3. Experiment: așteptarea are o limită

Repetați experimentul, dar în A **nu** dați `COMMIT`. Lăsați B să aștepte.

<details>
<summary>Ce se întâmplă</summary>

După aproximativ 50 de secunde, B renunță:

```text
ERROR 1205 (HY000): Lock wait timeout exceeded; try restarting transaction
```

Serverul nu lasă pe nimeni să aștepte la nesfârșit. Pe un site, înseamnă o pagină cu eroare pentru un vizitator. De aceea, o tranzacție trebuie să fie **scurtă**: o porniți, faceți modificările, `COMMIT`. Nu o lăsați deschisă cât un om se gândește.

</details>

În A, dați `ROLLBACK;`.

## 4. De ce contează pentru site

Fiecare vizitator al site-ului e servit de un proces PHP-FPM separat, cu propria conexiune la MySQL. Zece clienți care trimit rezervări în aceeași secundă sunt zece „terminale” care scriu deodată. MySQL le pune în ordine singur, fără niciun cod în plus în PHP.

| Cu fișierul CSV | Cu MySQL |
| --------------- | -------- |
| două programe scriu peste același fișier | fiecare rând e blocat cât timp e modificat |
| o modificare o poate șterge pe cealaltă, fără eroare | a doua modificare așteaptă și pornește de la rezultatul primei |
| un cititor poate vedea un fișier scris pe jumătate | un cititor vede doar modificări terminate (`COMMIT`) |

## Checkpoint

* Ce vede B cât timp tranzacția lui A nu e terminată?
* De ce așteaptă `UPDATE`-ul din B?
* De ce rezultatul final e 12 și nu 11?
* Ce se întâmplă dacă A nu termină niciodată tranzacția?
* De ce trebuie să fie scurtă o tranzacție?

**Pasul următor:** [3. Utilizatorul aplicației](Lab14.3-Utilizatorul-aplicatiei)
