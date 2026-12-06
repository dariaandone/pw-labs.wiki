# 4. Limitele unui fișier

**Obiectiv:** găsiți punctul în care un fișier CSV nu mai ajunge pentru o aplicație și vedeți ce problemă rezolvă o bază de date.

## 1. Cererile proprietarului

Panoul merge. Proprietarul e mulțumit și vine cu cereri noi:

1. „Radu Marin a sunat să anuleze. Șterge-i rezervarea.”
2. „Câte persoane vin vineri seara pe terasă?”
3. „De acum, și Ioana de la bar folosește panoul. Uneori lucrăm amândoi în același timp.”

> **Întrebare:** pentru fiecare cerere, ce trebuie să facă programul cu fișierul `rezervari.csv`? Gândiți-vă înainte să deschideți răspunsul.

<details>
<summary>Răspuns</summary>

1. **Ștergerea:** un fișier text nu are „șterge linia 4”. Programul citește **tot** fișierul, îl scrie din nou, fără linia lui Radu, și înlocuiește fișierul vechi.
2. **Întrebarea:** programul citește **toate** rezervările, din toți anii, ca să le păstreze pe cele câteva de vineri seara, pe terasă.
3. **Doi oameni deodată:** proprietarul șterge rezervarea lui Radu (citește tot, scrie tot, fără Radu). În aceeași secundă, un client trimite o rezervare nouă, adăugată la sfârșitul fișierului vechi. Proprietarul scrie fișierul nou, peste el: rezervarea clientului a dispărut, fără nicio eroare.

</details>

## 2. Experiment: 300 000 de rezervări

O cafenea cu succes are în câțiva ani sute de mii de rezervări. Simulați asta.

Faceți întâi o copie a rezervărilor reale:

```bash
cp ~/date/rezervari.csv ~/date/rezervari-copie.csv
```

Creați, în folderul personal (**nu** în `~/site`), fișierul `~/genereaza.php`:

```php
<?php
// Scrie 300 000 de rezervări de test, toate pe 1 iunie 2027
$iesire = fopen('php://stdout', 'w');
for ($i = 1; $i <= 300000; $i++) {
    fputcsv($iesire, ['2026-01-01 10:00:00', '2027-06-01', '18:00', 2, 'interior',
                      "Client de test $i", '0700000000', '', '', '', 'nu']);
}
```

`php://stdout` e ieșirea programului în terminal. Rulați-l și adăugați rezultatul la sfârșitul fișierului cu rezervări:

```bash
php ~/genereaza.php | sudo tee -a ~/date/rezervari.csv > /dev/null
wc -l ~/date/rezervari.csv
ls -lh ~/date/rezervari.csv
```

Fișierul are acum aproximativ 25 MB. Deschideți panoul, filtrat pe **ziua de mâine**, unde sunt doar câteva rezervări reale.

**Predicție:** cât durează? Ce se afișează?

<details>
<summary>Ce se întâmplă</summary>

`500`. În jurnal:

```text
PHP Fatal error:  Allowed memory size of 134217728 bytes exhausted (tried to allocate 2097152 bytes)
in /home/student/site/admin/rezervari.php
```

Ați cerut rezervările unei singure zile, dar programul a încercat să încarce în memorie **toate** cele 300 000 de rânduri, ca să le aleagă apoi pe cele câteva de mâine. Fiecare proces PHP are voie să folosească cel mult 128 MB (134 217 728 de octeți). Fișierul are doar 25 MB, dar în memorie, fiecare valoare din fiecare tablou ocupă mult mai mult decât pe disc.

Chiar dacă limita ar fi mai mare, fiecare deschidere a panoului ar citi 25 MB de pe disc. Zece angajați care reîncarcă pagina înseamnă 250 MB citiți, pentru câteva rânduri.

</details>

Puneți la loc rezervările reale și ștergeți fișierele de test:

```bash
sudo cp ~/date/rezervari-copie.csv ~/date/rezervari.csv
rm ~/date/rezervari-copie.csv ~/genereaza.php
```

Verificați că panoul merge din nou.

## 3. Ce face o bază de date

O **bază de date** e un program-server, ca Nginx sau PHP-FPM, care păstrează datele și răspunde la întrebări despre ele. Programul PHP nu mai citește fișiere, ci întreabă:

```sql
SELECT nume, ora, persoane FROM rezervari WHERE data = '2026-11-28' AND zona = 'terasa';
```

| Problema, cu fișierul CSV | Cu o bază de date |
| ------------------------- | ----------------- |
| pentru câteva rânduri se citește tot fișierul | baza de date folosește un **index**, ca cel de la sfârșitul unei cărți, și găsește direct rândurile cerute |
| ștergerea unei rezervări înseamnă rescrierea întregului fișier | `DELETE` șterge doar rândul cerut |
| doi oameni care scriu deodată pot pierde date | baza de date pune cererile simultane în ordine, fără să piardă nimic |
| totul e text: `persoane` poate fi orice | fiecare coloană are un **tip**: număr, dată, oră |
| coloanele sunt poziții: `$r[5]` e numele | coloanele au nume: `$r['nume']` |

## 4. Ce rămâne și ce se schimbă

În laboratoarele următoare, datele trec în **MySQL**. Din tot ce ați construit, se schimbă foarte puțin:

```text
rezervare.php   formularul                         rămâne la fel
rezerva.php     citire, validare, 422, redirect    rămân la fel
                fopen / fputcsv / fclose           →  o comandă SQL
admin/          login, sesiune, e(), tabel         rămân la fel
                fopen / fgetcsv / filtrul în PHP   →  o comandă SQL
```

Validarea, `e()`, sesiunile și Post/Redirect/Get nu depind de locul unde stau datele. Le veți folosi la fel în orice aplicație web, în orice limbaj.

## Checkpoint

* De ce ștergerea unei singure rezervări rescrie tot fișierul?
* Cum se poate pierde o rezervare când două persoane lucrează deodată?
* De ce panoul a dat `500` pentru o zi cu doar câteva rezervări?
* Ce este un index într-o bază de date?
* Ce părți ale aplicației nu se schimbă când trecem la MySQL?

**Pasul următor:** [Provocări opționale](Lab10-Provocari)

**Laboratorul următor:** [Laborator 11: Pregătire](Lab11.0-Pregatire)
