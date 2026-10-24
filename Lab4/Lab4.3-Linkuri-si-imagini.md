# 3. Mai multe pagini: linkuri și imagini

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** construiți un site cu mai multe pagini legate între ele, adăugați imagini și urmăriți în jurnalul Nginx ce cere browserul.

## 1. Pagina de contact

În VS Code, creați fișierul `contact.html` în folderul `site` (clic dreapta pe folder → **New File**). Scrieți scheletul, ca în pagina 1, cu:

* titlul din fila browserului: `Contact | Boabe`;
* un `h1` cu textul `Contact`;
* o secțiune `h2` **Unde ne găsiți**, cu adresa, telefonul și e-mailul din `continut.txt`, fiecare într-un paragraf;
* o secțiune `h2` **Program**, cu cele două intervale orare într-o listă.

Verificați la `http://IP:PORT_SITE/contact.html`.

> [!TIP]
> Nu reporniți Nginx după ce creați o pagină nouă. Nginx citește fișierul de pe disc la fiecare cerere.

## 2. Primul link

Un link (o legătură) se scrie cu elementul `a` (*anchor*). Atributul `href` spune unde duce:

```html
<a href="contact.html">Contact</a>
```

Adăugați acest link în `index.html`, sub `h1`, și un link înapoi în `contact.html`:

```html
<a href="index.html">Acasă</a>
```

Testați: puteți merge de pe o pagină pe alta și înapoi.

## 3. Meniul de navigare

Un site are de obicei aceleași linkuri pe toate paginile. Sunt o enumerare, deci le puneți într-o listă. Înlocuiți linkurile de la pasul 2 cu această listă, la începutul lui `<body>`, **pe ambele pagini**:

```html
<ul>
    <li><a href="index.html">Acasă</a></li>
    <li><a href="meniu.html">Meniu</a></li>
    <li><a href="contact.html">Contact</a></li>
</ul>
```

Pagina `meniu.html` nu există încă.

**Predicție:** ce se întâmplă când dați clic pe **Meniu**?

Pregătiți un terminal (în VS Code: **Terminal → New Terminal**) și urmăriți jurnalul în timp real:

```bash
sudo tail -f /var/log/nginx/access.log
```

Dați clic pe **Meniu** și uitați-vă în terminal. Opriți urmărirea cu **Ctrl+C**.

<details>
<summary>Ce se întâmplă</summary>

Browserul afișează pagina de eroare `404 Not Found` a lui Nginx. În jurnal apare o linie de tipul:

```text
"GET /meniu.html HTTP/1.1" 404 ...
```

Un link nu „știe” dacă destinația există. Browserul doar trimite cererea, iar serverul răspunde cum poate. Exact ce ați văzut în laboratoarele de server.

</details>

Creați acum `meniu.html`, cu scheletul obișnuit, titlul `Meniu | Boabe`, un `h1` cu textul `Meniu` și aceeași listă de navigare. Conținutul meniului îl adăugați în pagina următoare. Puneți lista de navigare și în `contact.html`, dacă nu ați făcut-o.

## 4. Căi relative și absolute

Valoarea din `href` este o **cale**. Există mai multe feluri de a o scrie:

| `href` | Ce înseamnă |
| ------ | ----------- |
| `contact.html` | relativ: fișierul `contact.html` din **același folder** cu pagina curentă |
| `imagini/logo.svg` | relativ: fișierul `logo.svg` din subfolderul `imagini` |
| `../index.html` | relativ: urcă un folder, apoi `index.html` |
| `/contact.html` | absolut pe același site: pornește de la rădăcina site-ului (`root` din Nginx) |
| `https://example.com/` | adresă completă, către alt site |

> **Întrebare:** în configurația Nginx, `root` este `/home/student/site`. În ce fișier de pe disc caută Nginx pentru adresa `/imagini/logo.svg`?

## 5. Linkuri speciale

În `contact.html`, transformați telefonul și e-mailul în linkuri:

```html
<p>Telefon: <a href="tel:+40700000000">0700 000 000</a></p>
<p>E-mail: <a href="mailto:salut@boabe.example">salut@boabe.example</a></p>
```

Pe telefon, primul link pornește un apel, iar al doilea deschide aplicația de e-mail. Observați că textul afișat și valoarea din `href` pot fi diferite.

## 6. Imagini

În folderul `imagini` există logo-ul cafenelei și trei imagini. O imagine se adaugă cu elementul `img`:

```html
<img src="imagini/logo.svg" alt="Boabe" width="64" height="64">
```

| Atribut | Rol |
| ------- | --- |
| `src` | calea către fișierul imaginii |
| `alt` | textul alternativ: ce reprezintă imaginea, pentru cine nu o vede |
| `width`, `height` | dimensiunea afișată, în pixeli |

`img` nu are tag de închidere: nu are conținut, doar atribute. Astfel de elemente se numesc **elemente vide**. Ați mai întâlnit unul: `meta`.

Adăugați logo-ul deasupra listei de navigare, pe toate cele trei pagini.

Apoi, în `index.html`, la finalul paginii, adăugați o secțiune **Galerie**, cu un `h2` și cele trei imagini: `cafea.svg`, `desert.svg` și `terasa.svg`. Scrieți voi textul `alt` al fiecăreia, după ce vă uitați la ea.

## 7. Experiment: imaginea care lipsește

În `index.html`, scrieți greșit numele unei imagini, de exemplu `src="imagini/Cafea.svg"`, cu majusculă. Salvați.

**Predicție:** ce apare în locul imaginii? Va apărea linia în jurnal?

```bash
sudo tail -n 5 /var/log/nginx/access.log
```

<details>
<summary>Ce se întâmplă</summary>

În locul imaginii apare textul din `alt` (și, în unele browsere, o pictogramă de imagine lipsă). În jurnal apare cererea pentru `/imagini/Cafea.svg`, cu codul `404`.

Pe Linux, numele de fișiere țin cont de majuscule: `Cafea.svg` și `cafea.svg` sunt fișiere diferite. Pe Windows și pe Mac, de obicei, nu. De aceea un site care merge pe laptop poate avea imagini lipsă după ce îl puneți pe server.

Observați și că pentru o singură pagină, browserul a trimis **mai multe cereri**: una pentru HTML și câte una pentru fiecare imagine. Le vedeți în DevTools, fila **Network**.

</details>

Corectați numele.

## 8. Cine spune că e o imagine?

```bash
curl -I localhost/imagini/cafea.svg
```

Uitați-vă la antetul `Content-Type`. Comparați cu:

```bash
curl -I localhost/index.html
```

Nginx alege `Content-Type` după extensia fișierului, folosind lista din `/etc/nginx/mime.types`. Browserul decide cum afișează răspunsul după acest antet, nu după extensia din adresă.

## 9. Un text alternativ bun

| Imagine | `alt` slab | `alt` bun |
| ------- | ---------- | --------- |
| ceașca de cappuccino | `imagine`, `cafea.svg` | `Ceașcă de cappuccino cu o inimă desenată în spumă` |
| logo-ul, lângă care nu mai scrie numele cafenelei | `logo` | `Boabe` |
| o imagine pur decorativă, fără informație | lipsa atributului | `alt=""` (gol, dar prezent) |

Întrebați-vă: dacă cineva v-ar citi pagina la telefon, ce ar trebui să audă în locul imaginii?

## Checkpoint

* Ce face browserul când un link duce la o pagină care nu există? Unde vedeți asta?
* Care e diferența dintre `contact.html` și `/contact.html` în `href`?
* De ce o imagine poate apărea pe Windows și lipsi pe server?
* Câte cereri trimite browserul pentru `index.html` cu galeria?

**Pasul următor:** [4. Structura semantică și tabele](Lab4/Lab4.4-Structura-si-tabele)
