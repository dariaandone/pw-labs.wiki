# 4. De ce nu apare modificarea?

**Obiectiv:** înțelegeți cum păstrează browserul fișierele în cache, de ce uneori o modificare din CSS „nu apare” și cum se rezolvă problema pe site-urile reale.

Ați salvat `stil.css`, ați apăsat F5, iar pagina arată la fel. Este una dintre cele mai frecvente situații în dezvoltarea web. Pe această pagină o provocați intenționat, ca să știți ce e de făcut când vi se întâmplă.

## 1. Ce se întâmplă la F5

Urmăriți jurnalul:

```bash
sudo tail -f /var/log/nginx/access.log
```

Reîmprospătați pagina principală de câteva ori, cu F5. Ce vedeți în jurnal pentru `/css/stil.css`: codul `200`, codul `304` sau nicio linie?

<details>
<summary>Ce se întâmplă</summary>

Depinde de browser, dar după prima vizită, `stil.css` aproape niciodată nu mai vine cu `200`:

* **`304`**: browserul păstrase fișierul și l-a întrebat pe server „l-ai modificat de când l-am primit?”. Serverul a răspuns `304 Not Modified`, adică „nu, folosește-l pe al tău”, fără să-l mai trimită. Observați dimensiunea răspunsului, aproape zero.
* **nicio linie**: browserul a decis singur că fișierul e încă „proaspăt” și nici nu a mai întrebat. Când serverul nu spune cât să păstreze fișierul, browserul estimează singur, după cât de vechi e.

În ambele cazuri, browserul folosește o copie păstrată local, în **cache**.

</details>

Partea cu `304` o puteți reproduce cu `curl`. Întâi aflați „amprenta” fișierului:

```bash
curl -I localhost/css/stil.css
```

Căutați antetul `ETag`, de exemplu `ETag: "6adca36f-75d"`. Apoi trimiteți-o înapoi, cum face browserul:

```bash
curl -I -H 'If-None-Match: "6adca36f-75d"' localhost/css/stil.css
```

Înlocuiți valoarea cu cea primită de voi, cu tot cu ghilimelele duble. Răspunsul trebuie să fie `304 Not Modified`.

Modificați ceva în `stil.css`, salvați și repetați ultima comandă. Acum primiți `200`: fișierul s-a schimbat, deci și amprenta lui.

## 2. Când browserul nici nu mai întreabă

Verificarea cu `304` costă totuși o cerere pentru fiecare fișier. Site-urile reale îi spun browserului: „păstrează fișierul o oră și nu mă mai întreba”.

Deschideți configurația:

```bash
sudo nano /etc/nginx/sites-available/default
```

Adăugați, în blocul `server`, **deasupra** lui `location / {`:

```nginx
    location /css/ {
        expires 1h;
    }
```

Verificați și aplicați:

```bash
sudo nginx -t
sudo service nginx reload
curl -I localhost/css/stil.css
```

Au apărut două antete noi: `Expires` și `Cache-Control: max-age=3600`, adică 3600 de secunde.

## 3. Experiment: modificarea care nu apare

1. Reîncărcați pagina principală în browser, ca să primească noile antete.
2. În `stil.css`, schimbați culoarea fundalului din `body` în ceva foarte vizibil, de exemplu `#ffd6d6`. Salvați.
3. Porniți urmărirea jurnalului, apoi apăsați **F5** în browser.

**Predicție:** se schimbă fundalul? Apare în jurnal cererea pentru `stil.css`?

<details>
<summary>Ce se întâmplă</summary>

De obicei, fundalul rămâne cel vechi, iar în jurnal apare cererea pentru pagină, dar **nu** și pentru `stil.css`. Browserul are o copie pe care serverul i-a spus să o folosească o oră, deci nu mai întreabă.

Comportamentul exact diferă puțin de la un browser la altul, dar ideea e aceeași: fișierul vechi e folosit din cache.

</details>

Acum apăsați **Ctrl+F5**. Această reîncărcare forțată ignoră cache-ul și cere din nou toate fișierele. Fundalul se schimbă, iar în jurnal apare `stil.css` cu `200`.

Puneți la loc culoarea `#fdf8f2`.

## 4. Cum rezolvă site-urile reale problema

Vizitatorii nu știu de Ctrl+F5. Dacă schimbați CSS-ul pe un site real, unii ar vedea zile întregi varianta veche. Soluția: când fișierul se schimbă, i se schimbă și **adresa**.

```html
<link rel="stylesheet" href="css/stil.css?v=2">
```

Pentru browser, `stil.css?v=2` e altă adresă decât `stil.css`, deci nu are nimic în cache și cere fișierul. Parametrii din URL, precum `?v=2`, nu fac parte din calea fișierului de pe disc. Nginx îi folosește pentru procesarea cererii HTTP, dar, în configurația noastră, servește același fișier `stil.css`. La următoarea modificare, scrieți `?v=3`.

Încercați: schimbați din nou fundalul, adăugați `?v=2` în `index.html` și reîncărcați cu F5 simplu.

> **Întrebare:** ce alte fișiere ale unui site ar merita păstrate mult timp în cache? Pe care nu le-ați păstra deloc?

## 5. În timpul lucrului

Cât lucrați la site, cache-ul vă încurcă mai mult decât vă ajută. Două variante:

* ștergeți blocul `location /css/` și dați `reload`;
* sau lăsați DevTools deschis, cu bifa **Disable cache** din fila **Network**. Cât timp DevTools e deschis, browserul nu folosește cache-ul.

## Checkpoint

* Ce înseamnă codul `304`? Cine îl trimite și de ce?
* Ce face `expires 1h` în Nginx? Cum vedeți efectul cu `curl`?
* De ce F5 uneori nu aduce CSS-ul nou, iar Ctrl+F5 da?
* Cum faceți ca toți vizitatorii să primească noul CSS?

**Pasul următor:** [Provocări opționale](Lab5-Provocari)

**Laboratorul următor:** [Laborator 6: Pregătire](Lab6.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
