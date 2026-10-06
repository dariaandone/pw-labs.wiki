# 1. Cache și compresie

**Obiectiv:** descoperiți cum evită serverul și browserul să trimită aceleași date de două ori și cum le micșorează pe cele trimise.

## Problema

Un site rapid nu înseamnă doar un server rapid, ci și un server care trimite **puțin**. Pagina principală a unui site e cerută de mii de ori, deși se schimbă rar. Și HTML-ul are multe repetiții.

> **Întrebare:** cum ar putea browserul să afle dacă o pagină s-a schimbat, fără s-o descarce din nou?

## Investigație: validarea

```bash
curl -I localhost
```

Găsiți antetele `Last-Modified` și `ETag`. `ETag` este o „amprentă” a fișierului: se schimbă când se schimbă fișierul.

Browserul ține minte `ETag`-ul și, la cererea următoare, îl trimite înapoi în antetul `If-None-Match`, cu întrebarea „s-a schimbat?”. Puneți voi întrebarea: copiați valoarea `ETag`, **cu ghilimele**:

```bash
curl -I -H 'If-None-Match: "VALOAREA_ETAG"' localhost
```

**Predicție:** ce cod veți primi? Va conține răspunsul pagina?

Modificați acum un cuvânt în `/var/www/html/index.html` și repetați **exact** aceeași comandă. Ce s-a schimbat?

În browser: **F12 → Network** (Rețea), apoi reîncărcați cu **F5** și cu **Ctrl + F5**. Comparați coloana **Status**.

## Investigație: prospețimea

Un `304` tot înseamnă o cerere și un răspuns. Pentru fișiere care se schimbă rar, serverul poate spune: „păstrează fișierul un timp și nu mă mai întreba deloc”. Asta face antetul `Cache-Control: max-age=SECUNDE`.

| Mecanism                   | Rol            | Întrebarea la care răspunde                                 |
| -------------------------- | -------------- | ----------------------------------------------------------- |
| `ETag` / `Last-Modified`   | **validator**  | „S-a schimbat resursa față de copia mea?”                   |
| `Cache-Control: max-age`   | **prospețime** | „Cât timp poate fi folosită copia fără să mai întreb?”      |

`ETag` și `Last-Modified` permit validarea unei reprezentări atunci când clientul face o cerere de validare (cu `If-None-Match` sau `If-Modified-Since`). `max-age` stabilește perioada în care reprezentarea poate fi considerată proaspătă (*fresh*), fără o nouă validare. Abia după expirarea ei browserul folosește validatorul.

## Rezolvare

Creați `/var/www/html/stil/stil.css` (orice regulă CSS, de exemplu `body { font-family: sans-serif; }`).

Faceți ca fișierele din `/stil/` să fie păstrate de browser **o oră**. Directiva Nginx este `expires`.

Demonstrați cu `curl -I` că răspunsul conține `Cache-Control: max-age=3600`.

Blocați? Vedeți [indiciile pentru 4.1](Indicii-Lab4#lab-41).

## Problema cache-ului

Ați schimbat culoarea în `stil.css`. Un vizitator care a intrat pe site acum 10 minute încă vede culoarea veche.

> **Întrebare:** de ce? Cum ați putea forța browserul vizitatorului să descarce varianta nouă, fără să-i cereți să șteargă ceva? Gândiți-vă la numele fișierului.

## Investigație: compresia

Creați o pagină mare și un fișier CSS mare:

```bash
for i in $(seq 1 2000); do echo "<p>Paragraful $i: un text care se repetă.</p>"; done | sudo tee /var/www/html/mare.html > /dev/null
for i in $(seq 1 2000); do echo ".clasa-$i { color: #333; margin: 0 auto; }"; done | sudo tee /var/www/html/stil/mare.css > /dev/null
```

Măsurați câți octeți primiți fără și cu antetul `Accept-Encoding: gzip`, prin care clientul spune că acceptă răspunsuri comprimate:

```bash
curl -s -o /dev/null -w "%{size_download}\n" localhost/mare.html
curl -s -o /dev/null -w "%{size_download}\n" -H "Accept-Encoding: gzip" localhost/mare.html
```

Repetați pentru `stil/mare.css`.

**Întrebare:** ce fișier e comprimat și ce fișier nu? Nu presupuneți ce comprimă Nginx „de obicei”. În configurația acestui laborator, observați ce tipuri sunt comprimate și inspectați configurația efectivă:

```bash
sudo nginx -T | grep gzip
```

`nginx -T` afișează toată configurația, din toate fișierele, așa cum o vede Nginx.

## Rezolvare

Faceți ca și fișierele CSS și JavaScript să fie comprimate. Puneți setarea într-un fișier nou, `/etc/nginx/conf.d/compresie.conf`, ca să se aplice tuturor site-urilor. Demonstrați cu măsurătoarea și cu antetul `Content-Encoding`.

## Checkpoint

* Cine decide dacă un răspuns se comprimă: clientul, serverul sau amândoi?
* Imaginile JPEG și PNG sunt deja comprimate. Ce s-ar întâmpla dacă le-ați comprima din nou?
* Un vizitator revine a doua zi. Care mecanism îl ajută mai mult: `ETag` sau `max-age`? Dar dacă revine după 10 minute?
* Ce comandă ați folosit pentru a demonstra că un răspuns este comprimat? Ce linie din rezultat o dovedește?

## Challenge

Pagina principală `index.html` se schimbă des, iar fișierele din `/stil/` au versiunea în nume (de exemplu `stil.v2.css`).

1. Faceți ca browserul să **revalideze** `index.html` la fiecare utilizare (să-l poată păstra, dar să întrebe serverul de fiecare dată). Căutați valorile posibile ale antetului `Cache-Control` și directiva Nginx care adaugă un antet la răspuns.
2. **Predicție:** cu această setare, ce cod veți vedea în **F12 → Network** la reîncărcarea paginii, dacă `index.html` nu s-a schimbat?
3. Demonstrați cu `curl -I` antetul primit pentru `index.html` și pentru `stil/stil.css`.

**Pasul următor:** [2. Analiza jurnalelor](Lab4.2-Analiza-jurnalelor)
