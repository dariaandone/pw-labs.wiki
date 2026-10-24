# Laborator 4: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, verificați rezultatul în browser sau cu `curl`. Puteți folosi un AI pentru explicații, dar codul îl scrieți voi.

## 1. Pagina 404 a cafenelei

Când cineva greșește adresa, Nginx afișează pagina lui, albă, cu `404 Not Found`. Faceți o pagină `404.html` în stilul site-ului, cu un mesaj prietenos și un link spre pagina principală, apoi configurați Nginx să o folosească.

Ați configurat deja ceva asemănător în laboratoarele de server: căutați directiva care alege pagina afișată pentru o eroare.

**Verificare:** `curl -i localhost/nu-exista` trebuie să întoarcă **tot** codul `404`, dar cu conținutul paginii voastre.

**Întrebare:** de ce e important ca pagina de eroare să păstreze codul `404` și să nu răspundă cu `200`?

<details>
<summary>Soluție</summary>

În `/etc/nginx/sites-available/default`, în blocul `server`:

```nginx
    error_page 404 /404.html;
```

Apoi `sudo nginx -t` și `sudo service nginx reload`.

Dacă pagina de eroare ar răspunde cu `200`, motoarele de căutare ar indexa fiecare adresă greșită ca pe o pagină reală, iar programele care verifică linkurile nu ar mai găsi linkurile stricate.

</details>

## 2. Iconița din filă

Urmăriți jurnalul cu `sudo tail -f /var/log/nginx/access.log` și reîncărcați pagina principală. Ce cerere vedeți, pe care nu ați scris-o nicăieri în HTML? Ce cod primește?

Faceți ca fila browserului să afișeze logo-ul cafenelei, fără să creați fișierul cerut.

<details>
<summary>Soluție</summary>

Browserul cere singur `/favicon.ico`, iconița din filă, și primește `404`. Îi puteți spune ce imagine să folosească, în `<head>`, pe fiecare pagină:

```html
<link rel="icon" href="imagini/logo.svg">
```

După ce browserul află de iconiță, nu mai cere `/favicon.ico`. Browserele țin minte iconițele mult timp, deci s-ar putea să trebuiască să reîncărcați cu **Ctrl+F5**.

</details>

## 3. Întrebări frecvente, fără JavaScript

Adăugați în `contact.html` o secțiune **Întrebări frecvente** în care răspunsul apare doar după clic pe întrebare. De exemplu: „Pot veni cu câinele?”, „Aveți lapte vegetal?”. Nu folosiți JavaScript: HTML are un element pentru asta.

<details>
<summary>Soluție</summary>

```html
<section id="intrebari">
    <h2>Întrebări frecvente</h2>
    <details>
        <summary>Pot veni cu câinele?</summary>
        <p>Da, pe terasă. Îi aducem și un bol cu apă.</p>
    </details>
    <details>
        <summary>Aveți lapte vegetal?</summary>
        <p>Da: de ovăz și de migdale, fără cost suplimentar.</p>
    </details>
</section>
```

</details>

## 4. Programul, ca tabel cu celule unite

Transformați programul din `contact.html` într-un tabel cu zilele săptămânii pe rânduri și orele de deschidere și închidere pe coloane. Zilele de luni până vineri au același program: folosiți **o singură celulă** pentru toate cinci, unită pe verticală. Căutați atributul care unește celule pe mai multe rânduri.

<details>
<summary>Soluție</summary>

```html
<table>
    <caption>Program</caption>
    <thead>
        <tr><th>Zi</th><th>Deschidem</th><th>Închidem</th></tr>
    </thead>
    <tbody>
        <tr><td>Luni</td><td rowspan="5">7:30</td><td rowspan="5">20:00</td></tr>
        <tr><td>Marți</td></tr>
        <tr><td>Miercuri</td></tr>
        <tr><td>Joi</td></tr>
        <tr><td>Vineri</td></tr>
        <tr><td>Sâmbătă</td><td rowspan="2">9:00</td><td rowspan="2">18:00</td></tr>
        <tr><td>Duminică</td></tr>
    </tbody>
</table>
```

`rowspan` unește celule pe verticală, iar `colspan`, pe orizontală. Rândurile de sub o celulă unită au mai puține `td`-uri, pentru că locul lor e deja ocupat.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 5: Pregătire](Lab5.0-Pregatire)
