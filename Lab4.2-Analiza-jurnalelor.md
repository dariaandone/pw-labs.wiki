# 2. Analiza jurnalelor

**Obiectiv:** extrageți informații dintr-un jurnal real de mii de linii folosind comenzi Linux, ca un administrator de server.

Până acum ați citit jurnalele linie cu linie. Un site real primește însă mii de cereri pe zi. Nimeni nu le citește una câte una. Se pun întrebări, iar comenzile dau răspunsul.

## Povestea

Proprietarul unei cafenele are un site mic: `cafenea.local`. Vă trimite jurnalul serverului pe o zi întreagă și vă spune: „Mi se pare că site-ul merge greu uneori. Poți să te uiți?”

## 1. Descărcați jurnalul

```bash
cd ~
curl -O https://raw.githubusercontent.com/wiki/dariaandone/pw-labs/jurnal-exemplu.log
```

Verificați:

```bash
head -n 3 jurnal-exemplu.log
wc -l jurnal-exemplu.log
```

`head` afișează primele linii, iar `wc -l` le numără. Câte cereri a primit site-ul într-o zi?

## 2. Instrumentele

Veți combina câteva comenzi simple prin **`|`** (pipe). Rezultatul unei comenzi devine intrarea următoarei.

| Comandă              | Ce face                                                         |
| -------------------- | --------------------------------------------------------------- |
| `awk '{print $9}'`   | Afișează coloana 9 din fiecare linie                            |
| `sort`               | Ordonează liniile                                               |
| `uniq -c`            | Numără liniile identice aflate una după alta                    |
| `sort -rn`           | Ordonează numeric, descrescător                                 |
| `head -n 5`          | Păstrează primele 5 linii                                       |
| `grep text`          | Păstrează liniile care conțin textul                            |

Coloanele unei linii, separate prin spații:

```text
192.0.2.28 - - [12/Nov/2026:00:09:34 +0200] "GET /contact.html HTTP/1.1" 200 1210 ...
    $1     $2 $3          $4           $5     $6       $7        $8      $9  $10
```

## 3. Cum a mers site-ul?

Numărați răspunsurile după cod:

```bash
awk '{print $9}' jurnal-exemplu.log | sort | uniq -c | sort -rn
```

Citiți comanda de la stânga la dreapta: extrage codul, ordonează, numără, ordonează după număr.

> **Întrebare:** Ce procent din cereri s-au terminat cu eroare? Ce coduri de eroare apar?

## 4. Ce pagini lipsesc?

```bash
awk '$9 == 404 {print $7}' jurnal-exemplu.log | sort | uniq -c | sort -rn | head -n 5
```

`$9 == 404` păstrează doar liniile cu codul `404`, iar `$7` afișează adresa cerută.

O adresă apare de sute de ori. Aflați **de unde** au venit aceste cereri:

```bash
grep "logo.png" jurnal-exemplu.log | head -n 3
```

Uitați-vă la textul dintre ghilimele de după dimensiunea răspunsului: este pagina din care a venit cererea (antetul `Referer`).

> **Întrebare:** Ce greșeală are site-ul cafenelei și cum ar repara-o proprietarul?

## 5. Când are site-ul cei mai mulți vizitatori?

Ora se află în coloana 4, după data: `[12/Nov/2026:00:09:34`. `substr` decupează caracterele 14 și 15:

```bash
awk '{print substr($4, 14, 2)}' jurnal-exemplu.log | sort | uniq -c | sort -rn | head -n 5
```

Rezultatul este surprinzător. O cafenea are mulți vizitatori seara, dar ce se întâmplă la ora `02`, în mijlocul nopții?

## 6. Cine trimite cele mai multe cereri?

```bash
awk '{print $1}' jurnal-exemplu.log | sort | uniq -c | sort -rn | head -n 5
```

O adresă iese mult în evidență. Vedeți ce a făcut:

```bash
grep "203.0.113.99" jurnal-exemplu.log | head -n 5
grep "203.0.113.99" jurnal-exemplu.log | awk '{print $9}' | sort | uniq -c
```

> **Întrebare:** Ce încerca această adresă? Folosiți ce ați învățat în Laboratorul 3 despre codul `401`.

Acum priviți ultimele cereri ale aceleiași adrese:

```bash
grep "203.0.113.99" jurnal-exemplu.log | tail -n 3
```

> **Întrebare:** A reușit? Ce a obținut? Ce ar trebui să facă urgent proprietarul?

## 7. Cine sunt vizitatorii?

Ultimul câmp dintre ghilimele este programul care a făcut cererea (`User-Agent`). Separăm acum coloanele după ghilimele, cu `-F'"'`:

```bash
awk -F'"' '{print $6}' jurnal-exemplu.log | sort | uniq -c | sort -rn
```

Recunoașteți browsere de pe telefon și de pe calculator, robotul Google, dar și programe care nu sunt browsere.

Căutați cererile programului `zgrab`:

```bash
grep "zgrab" jurnal-exemplu.log | awk '{print $7}' | sort -u
```

Este un **scanner**: un program care încearcă automat adrese unde se găsesc de obicei fișiere vulnerabile sau uitate. Recunoașteți vreuna din Laboratorul 3?

> [!NOTE]
> Orice server conectat la internet primește astfel de cereri, de obicei în primele minute de la pornire. Nu este un atac țintit asupra cafenelei, ci un robot care încearcă toate adresele pe rând.

## 8. Raportul pentru proprietar

Pe baza răspunsurilor de mai sus, scrieți 3–5 propoziții pentru proprietarul cafenelei: ce probleme are site-ul și ce ar trebui să facă. Pentru fiecare problemă, indicați ce ați învățat în laboratoarele anterioare care ar fi ajutat.

<details>
<summary>Ce ar trebui să conțină raportul</summary>

* imaginea `/imagini/logo.png` lipsește, dar este cerută de pagina principală la fiecare vizită;
* cineva a încercat sute de parole pe `/admin/` și, la final, a reușit: parola trebuie schimbată imediat, iar zona protejată după adresă (Lab 3, provocarea 2) și prin limitarea cererilor (Lab 3.4);
* un scanner a căutat fișiere sensibile; fișierele ascunse și copiile de siguranță nu trebuie ținute în folderul site-ului (Lab 3.1 și provocarea 3).

</details>

## Și jurnalul vostru?

Aceleași comenzi funcționează pe jurnalul serverului vostru:

```bash
sudo awk '{print $9}' /var/log/nginx/access.log | sort | uniq -c | sort -rn
```

**Pasul următor:** [3. Proiect: site de producție](Lab4.3-Proiect)
