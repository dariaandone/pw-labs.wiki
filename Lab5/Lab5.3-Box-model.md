# 3. Box model

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** înțelegeți că fiecare element este o cutie, controlați spațiile din jurul și din interiorul ei și centrați conținutul paginii.

## 1. Fiecare element este o cutie

Browserul desenează fiecare element ca un dreptunghi format din patru straturi:

```text
┌──────────────────────── margin ────────────────────────┐
│                  spațiul față de vecini                │
│   ┌──────────────────── border ────────────────────┐   │
│   │                    chenarul                    │   │
│   │   ┌──────────────── padding ───────────────┐   │   │
│   │   │      spațiul dintre chenar și text     │   │   │
│   │   │   ┌────────── conținut ────────────┐   │   │   │
│   │   │   │  textul, imaginea              │   │   │   │
│   │   │   └────────────────────────────────┘   │   │   │
│   │   └────────────────────────────────────────┘   │   │
│   └────────────────────────────────────────────────┘   │
└────────────────────────────────────────────────────────┘
```

Fundalul (`background-color`) acoperă conținutul și `padding`-ul, dar nu și `margin`-ul.

## 2. Marginea misterioasă

Uitați-vă atent la antetul maro: între el și marginea ferestrei rămâne o bandă subțire, deschisă la culoare.

**Predicție:** al cui spațiu este? Al antetului? Al paginii?

Clic dreapta pe bandă sau pe antet → **Inspect**, apoi selectați în arbore elementul `body`. Mergeți în fila **Computed** (sau priviți desenul cu straturi colorate din **Styles**).

<details>
<summary>Ce se întâmplă</summary>

E `margin`-ul lui `body`: browserul îi dă implicit 8 pixeli pe fiecare parte. Fundalul lui `header` nu ajunge până la marginea ferestrei, pentru că `header` e în interiorul lui `body`.

</details>

Adăugați `margin: 0;` în regula pentru `body`. Antetul și subsolul ajung acum de la o margine la alta.

## 3. Cardurile ofertei

Faceți din fiecare produs al ofertei un card:

```css
#oferta li {
    margin-bottom: 8px;
    padding: 12px;
    border: 1px solid #e0d2c3;
    border-radius: 8px;
    background-color: #ffffff;
}
```

| Proprietate | Ce face |
| ----------- | ------- |
| `margin-bottom: 8px` | spațiu de 8 pixeli sub fiecare card |
| `padding: 12px` | 12 pixeli între chenar și text, pe toate laturile |
| `border: 1px solid #e0d2c3` | chenar: grosime, stil, culoare |
| `border-radius: 8px` | colțuri rotunjite |

Selectați un card în Inspect și găsiți în **Computed** cele patru straturi, cu valorile lor.

Proprietățile cu patru laturi se pot scrie în mai multe feluri:

```css
padding: 12px;              /* toate laturile */
padding: 12px 24px;         /* sus și jos 12, stânga și dreapta 24 */
padding: 4px 8px 12px 16px; /* sus, dreapta, jos, stânga: ca acele ceasornicului */
padding-top: 4px;           /* o singură latură */
```

## 4. Lățimea conținutului

Pe un ecran lat, rândurile de text se întind pe toată lățimea și devin greu de citit. Limitați lățimea conținutului principal și centrați-l:

```css
main {
    max-width: 800px;
    margin: 0 auto;
    padding: 16px;
}
```

`margin: 0 auto` înseamnă: 0 sus și jos, iar stânga și dreapta, cât rămâne, împărțit egal. Așa se centrează un bloc cu lățime limitată.

Micșorați și măriți fereastra browserului. Ce se întâmplă sub 800 de pixeli?

## 5. Experiment: cât de lat e cardul?

Adăugați temporar în regula `#oferta li`:

```css
    width: 300px;
```

**Predicție:** cât de lat va fi cardul pe ecran, de la chenar la chenar?

Măsurați în Inspect: treceți cu mouse-ul peste card, iar browserul afișează dimensiunea lui.

<details>
<summary>Ce se întâmplă</summary>

Cardul are 326 de pixeli: 300 de conținut, plus 12 + 12 de `padding`, plus 1 + 1 de chenar. Implicit, `width` se referă doar la conținut.

</details>

Acum adăugați, la **începutul** lui `stil.css`:

```css
* {
    box-sizing: border-box;
}
```

`*` selectează toate elementele. Reîmprospătați și măsurați din nou cardul.

<details>
<summary>Ce se întâmplă</summary>

Cardul are exact 300 de pixeli. Cu `box-sizing: border-box`, `width` include `padding`-ul și chenarul, iar browserul micșorează conținutul ca să încapă. E mult mai ușor de calculat, de aceea aproape toate site-urile pornesc cu această regulă.

</details>

Ștergeți `width: 300px;`. Păstrați regula cu `box-sizing`.

## 6. Bloc sau în linie?

Unele elemente ocupă tot rândul și încep pe un rând nou (`h1`, `p`, `section`, `li`): sunt **elemente bloc**. Altele stau în interiorul textului, unul lângă altul (`a`, `strong`, `span`, `img`): sunt **elemente în linie**.

Elementele în linie ignoră `width`, `height` și `margin` pe verticală. Dacă aveți nevoie de ele, schimbați comportamentul cu `display: block` sau `display: inline-block`.

## 7. Tabelele meniului

Aplicați ce ați învățat pe tabelele din `meniu.html`:

```css
table {
    width: 100%;
    margin-bottom: 24px;
    border-collapse: collapse;
}

caption {
    font-weight: bold;
    text-align: left;
}

th,
td {
    padding: 8px;
    border-bottom: 1px solid #e0d2c3;
    text-align: left;
}

footer p {
    margin: 0;
    text-align: center;
}
```

`border-collapse: collapse` unește chenarele celulelor vecine într-unul singur. Încercați fără el și comparați.

<details>
<summary>Fișierul stil.css complet, la finalul acestei pagini</summary>

```css
/* Stilul site-ului Boabe */

* {
    box-sizing: border-box;
}

body {
    margin: 0;
    font-family: Arial, Helvetica, sans-serif;
    line-height: 1.6;
    color: #3b2a20;
    background-color: #fdf8f2;
}

h1,
h2 {
    font-family: Georgia, "Times New Roman", serif;
    color: #6b3e26;
}

a {
    color: #a0522d;
}

header,
footer {
    padding: 16px;
    background-color: #3b2a20;
    color: #fdf8f2;
}

nav a {
    color: #fdf8f2;
    font-weight: bold;
    text-decoration: none;
}

nav a.activ {
    text-decoration: underline;
}

main {
    max-width: 800px;
    margin: 0 auto;
    padding: 16px;
}

#oferta li {
    margin-bottom: 8px;
    padding: 12px;
    border: 1px solid #e0d2c3;
    border-radius: 8px;
    background-color: #ffffff;
}

.pret {
    color: #a0522d;
    font-weight: bold;
}

table {
    width: 100%;
    margin-bottom: 24px;
    border-collapse: collapse;
}

caption {
    font-weight: bold;
    text-align: left;
}

th,
td {
    padding: 8px;
    border-bottom: 1px solid #e0d2c3;
    text-align: left;
}

footer p {
    margin: 0;
    text-align: center;
}
```

</details>

## Checkpoint

* Care sunt cele patru straturi ale unei cutii? Pe care îl acoperă fundalul?
* De unde venea banda deschisă din jurul antetului?
* Ce face `margin: 0 auto` unui element cu `max-width`?
* Ce schimbă `box-sizing: border-box`?

**Pasul următor:** [4. De ce nu apare modificarea?](Lab5/Lab5.4-Cache)
