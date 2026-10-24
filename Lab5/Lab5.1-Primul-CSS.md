# 1. Legarea CSS și primele reguli

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** legați o foaie de stil de toate paginile, scrieți primele reguli CSS și urmăriți cum ajunge fișierul CSS de la server la browser.

HTML spune **ce** este în pagină. CSS (Cascading Style Sheets) spune **cum arată**: culori, fonturi, spații, poziții. În Laboratorul 4 ați văzut pagina cu stilul implicit al browserului. Acum îl înlocuiți cu al vostru.

## 1. Unde se poate scrie CSS

Există trei locuri:

```html
<!-- 1. În atributul style al unui element -->
<h1 style="color: brown;">Boabe</h1>

<!-- 2. Într-un element <style>, în <head> -->
<style>
    h1 { color: brown; }
</style>

<!-- 3. Într-un fișier separat, legat din <head> -->
<link rel="stylesheet" href="css/stil.css">
```

Încercați rapid prima variantă: adăugați `style="color: brown;"` la `h1` din `index.html` și reîmprospătați. Funcționează.

> **Întrebare:** site-ul are trei pagini. Ce trebuie să faceți dacă vreți ca **toate** titlurile să fie maro? Dar dacă mâine vreți să fie verzi?

Ștergeți atributul `style`. Folosim a treia variantă, fișierul separat: îl scrieți o singură dată și îl legați de toate paginile.

## 2. Creați foaia de stil

În VS Code, în folderul `site`, creați folderul `css` și în el fișierul `stil.css`:

```css
/* Stilul site-ului Boabe */

body {
    font-family: Arial, Helvetica, sans-serif;
    line-height: 1.6;
    color: #3b2a20;
    background-color: #fdf8f2;
}
```

Legați-l în `<head>`, sub `<title>`, în **toate** cele trei pagini:

```html
<link rel="stylesheet" href="css/stil.css">
```

Salvați și reîmprospătați. Fontul, culoarea textului și fundalul trebuie să se schimbe pe toate paginile.

## 3. Anatomia unei reguli

```text
body {                              ← selectorul: CUI i se aplică
    color: #3b2a20;                 ← o declarație
    └─┬─┘  └──┬──┘
      │       └── valoarea
      └────────── proprietatea
}
```

Fiecare declarație se termină cu `;`. Comentariile se scriu între `/*` și `*/`.

## 4. Experiment: legătura greșită

În `index.html`, schimbați `href="css/stil.css"` în `href="stil.css"`. Salvați.

**Predicție:** ce se întâmplă? Va afișa browserul vreo eroare?

Reîmprospătați. Apoi căutați problema în două locuri:

1. DevTools (**F12**) → fila **Network** → reîmprospătați pagina. Căutați rândul roșu.
2. Jurnalul serverului:

```bash
sudo tail -n 5 /var/log/nginx/access.log
```

<details>
<summary>Ce se întâmplă</summary>

Pagina revine la aspectul implicit, fără niciun mesaj de eroare. În **Network**, cererea pentru `stil.css` apare cu roșu și codul `404`. În jurnal vedeți `GET /stil.css ... 404`: browserul a căutat fișierul lângă pagină, nu în folderul `css`.

Când „CSS-ul nu merge deloc”, primul lucru de verificat este dacă fișierul se încarcă.

</details>

Puneți la loc `css/stil.css`.

Verificați și ce trimite serverul pentru fișierul CSS:

```bash
curl -I localhost/css/stil.css
```

`Content-Type: text/css` îi spune browserului că primește o foaie de stil. Dacă serverul ar trimite alt tip, de exemplu `text/plain`, browserul ar refuza să o aplice.

## 5. Culori și fonturi

**Culorile** se pot scrie în mai multe feluri:

| Scriere | Exemplu | Observații |
| ------- | ------- | ---------- |
| nume | `brown`, `white` | puține culori, ușor de citit |
| hexazecimal | `#6b3e26` | roșu, verde, albastru, câte două cifre de la `00` la `ff`; cea mai folosită |
| `rgb()` | `rgb(107, 62, 38)` | aceleași trei componente, în zecimal, de la 0 la 255 |

**Fonturile** se scriu ca o listă: browserul îl folosește pe primul pe care îl găsește instalat pe calculatorul vizitatorului. Ultimul din listă este o familie generică (`serif`, `sans-serif`, `monospace`), care există mereu.

Adăugați în `stil.css`:

```css
h1,
h2 {
    font-family: Georgia, "Times New Roman", serif;
    color: #6b3e26;
}

a {
    color: #a0522d;
}
```

`h1, h2` înseamnă „regula se aplică și lui `h1`, și lui `h2`”. Numele de fonturi cu spații se scriu între ghilimele.

## 6. Moștenirea

Ați pus `color: #3b2a20` doar pe `body`, dar paragrafele, listele și tabelele au primit și ele culoarea.

**Predicție:** înainte să adăugați regula pentru `a`, ce culoare aveau linkurile? Au moștenit culoarea de la `body`?

<details>
<summary>Ce se întâmplă</summary>

Nu. Unele proprietăți se moștenesc de la părinte la copii (culoarea textului, fontul, înălțimea rândului), dar browserul are deja reguli proprii pentru unele elemente. Pentru `a`, regula browserului (albastru, subliniat) e mai „aproape” de element decât culoarea moștenită de la `body`, deci câștigă. De aceea ați scris o regulă separată pentru `a`.

Alte proprietăți nu se moștenesc deloc: fundalul, chenarele, spațiile. Dacă s-ar moșteni chenarul, fiecare cuvânt din paragraf ar avea chenarul lui.

</details>

## Checkpoint

* De ce folosim un fișier CSS separat, și nu atributul `style`?
* Unde vedeți dacă fișierul CSS s-a încărcat?
* Ce înseamnă `h1, h2` într-un selector?
* Numiți o proprietate care se moștenește și una care nu se moștenește.

**Pasul următor:** [2. Selectori și cascada](Lab5/Lab5.2-Selectori)
