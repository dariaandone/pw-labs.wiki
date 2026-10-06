# 2. Analiza jurnalelor

**Obiectiv:** investigați un incident pe baza unui jurnal real de mii de linii și scrieți un raport cu dovezi.

## Incidentul

Proprietarul unei cafenele are site-ul `cafenea.local`. Vă scrie:

> „Clienții se plâng că site-ul merge greu uneori, mai ales seara. Și ieri dimineață am găsit setările din panoul de administrare schimbate. Îți trimit jurnalul serverului pe o zi. Poți să te uiți?”

Sarcina voastră: aflați ce s-a întâmplat și susțineți fiecare concluzie cu o comandă și rezultatul ei.

## Metoda

Lucrați ca la un incident real. Pentru fiecare problemă, parcurgeți:

```text
observație → ipoteză → dovezi → comandă → rezultat → concluzie
```

O concluzie fără comanda și rezultatul care o susțin este doar o presupunere.

## Descărcați jurnalul

```bash
cd ~
curl -O https://raw.githubusercontent.com/wiki/dariaandone/pw-labs/jurnal-exemplu.log
head -n 3 jurnal-exemplu.log
```

Jurnalul folosește formatul Nginx pe care îl cunoașteți din Lab 1.4, cu un câmp în plus **la final**: timpul de răspuns, în secunde.

```text
192.0.2.28 - - [12/Nov/2026:00:09:34 +0200] "GET /contact.html HTTP/1.1" 200 1210 "-" "Mozilla/5.0 ..." 0.006
    $1         $3           $4           $5     $6        $7        $8      $9  $10   $11      $12...    $NF
```

Câmpurile sunt separate prin spații. `$NF` înseamnă „ultimul câmp”, oricâte ar fi.

## Instrumentele

Comenzile se combină cu `|` (pipe): rezultatul uneia devine intrarea următoarei.

| Comandă                     | Ce face                                              |
| --------------------------- | ---------------------------------------------------- |
| `wc -l fisier`              | Numără liniile                                       |
| `grep text fisier`          | Păstrează liniile care conțin textul                 |
| `awk '{print $9}'`          | Afișează câmpul 9 din fiecare linie                  |
| `awk '$9 == 404'`           | Păstrează liniile în care câmpul 9 este `404`        |
| `awk '$NF > 1'`             | Păstrează liniile în care ultimul câmp e mai mare ca 1 |
| `awk '{print substr($4, 14, 2)}'` | Decupează ora din câmpul cu data             |
| `sort`, `sort -rn`          | Ordonează; numeric, descrescător                     |
| `uniq -c`                   | Numără liniile identice consecutive                  |
| `head -n 5`, `tail -n 5`    | Primele, ultimele 5 linii                            |

## Construiți o comandă, bucată cu bucată

Nu copiați comenzi lungi. Construiți-le adăugând câte o bucată și priviți rezultatul după fiecare pas. `head` vă arată doar începutul, ca să nu umpleți ecranul.

1. Extrageți codul de răspuns din fiecare linie:

   ```bash
   awk '{print $9}' jurnal-exemplu.log | head
   ```

2. **Predicție:** ce se schimbă dacă adăugați `sort` înainte de `head`? Verificați.
3. Adăugați `uniq -c`. Ce înseamnă numărul din stânga? De ce trebuie ca `sort` să fie **înainte** de `uniq -c`? Încercați fără el.
4. Cum ordonați rezultatul astfel încât codul cel mai frecvent să fie primul?

Ați obținut o rețetă: **extrage câmpul → ordonează → numără → ordonează după număr**. O veți folosi la aproape fiecare întrebare de mai jos, schimbând doar câmpul sau adăugând un filtru (`grep`, `awk '$9 == 404'`) la început.

## Investigația

Pentru fiecare întrebare, construiți singuri comanda. Notați comanda și rezultatul.

**Orientare**

1. Câte cereri a primit site-ul?
2. Câte răspunsuri a dat pentru fiecare cod? Ce procent sunt erori?

**„Merge greu”**

3. Câte cereri au durat mai mult de o secundă?
4. Ce pagini au cerut acele cereri lente?
5. La ce ore au avut loc?
6. Ce dimensiune are răspunsul pentru pagina lentă (câmpul `$10`)? Comparați cu celelalte pagini.

**Erorile**

7. Ce adrese produc cele mai multe `404`?
8. Din ce pagină vin cererile pentru adresa cea mai frecventă? Căutați câmpul `Referer`, textul dintre ghilimele de după dimensiune.

**Panoul de administrare**

9. Ce adrese IP au trimis cele mai multe cereri?
10. Ce a făcut adresa care iese în evidență? Ce coduri a primit, în ce interval orar?
11. A reușit? Ce a accesat după aceea?

**Alți vizitatori**

12. Ce programe au accesat site-ul (câmpul `User-Agent`)? Pentru acest câmp e mai simplu să separați după ghilimele: `awk -F'"' '{print $6}'`.
13. Ce adrese a încercat programul `zgrab`? Recunoașteți vreuna din Lab 3?

Blocați? Vedeți [indiciile pentru 4.2](Indicii-Lab4#lab-42).

> [!NOTE]
> Orice server conectat la internet primește cereri de la scannere, de obicei în primele minute de la pornire. Nu sunt atacuri țintite, ci roboți care încearcă toate adresele pe rând.

## Mini-raportul

Scrieți proprietarului un raport scurt. Pentru fiecare problemă găsită, includeți:

1. **Problema observată:** ce simte proprietarul sau clientul.
2. **Dovezile:** liniile sau numerele din jurnal.
3. **Ipoteza:** cauza probabilă.
4. **Comenzile folosite:** exact cum ați obținut dovezile.
5. **Concluzia:** ce s-a întâmplat și ce recomandați. La recomandări, folosiți ce ați învățat în laboratoarele 1–4.
6. **Ce ați investiga în continuare:** ce nu poate arăta acest jurnal și unde ați căuta, dacă ați avea acces la server.

## Checkpoint

* Ce rol are `sort` înainte de `uniq -c`?
* Pentru panoul de administrare: ce dovadă arată că atacul a **reușit**, nu doar că a fost încercat?
* La ce întrebare a proprietarului nu puteți răspunde doar din acest jurnal?

## Și jurnalul vostru?

Aceleași comenzi funcționează pe jurnalul serverului vostru:

```bash
sudo awk '{print $9}' /var/log/nginx/access.log | sort | uniq -c | sort -rn
```

## Challenge

Jurnalul vostru nu are timpul de răspuns. Adăugați-l la finalul fiecărei linii, ca în jurnalul cafenelei, fără să schimbați restul formatului. Căutați în documentația Nginx variabila `$request_time` și directiva `log_format`.

Apoi găsiți, cu o singură comandă, cele mai lente 3 cereri din jurnalul vostru.

**Pasul următor:** [3. Proiect: site de producție](Lab4.3-Proiect)
