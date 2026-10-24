# Laborator 5: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, verificați rezultatul în browser și în DevTools. Puteți folosi un AI pentru explicații, dar codul îl scrieți voi.

## 1. Paleta într-un singur loc

Culoarea maro `#6b3e26` și celelalte apar de mai multe ori în `stil.css`. Dacă proprietarul vrea alt maro, trebuie să căutați fiecare apariție.

Definiți culorile site-ului o singură dată, ca **variabile CSS**, și folosiți variabilele în toate regulile. Apoi schimbați o culoare într-un singur loc și verificați că se schimbă peste tot.

<details>
<summary>Soluție</summary>

La începutul lui `stil.css`:

```css
:root {
    --maro-inchis: #3b2a20;
    --maro: #6b3e26;
    --scortisoara: #a0522d;
    --crem: #fdf8f2;
    --bej: #e0d2c3;
}
```

Apoi, de exemplu:

```css
body {
    color: var(--maro-inchis);
    background-color: var(--crem);
}
```

`:root` este elementul `html`. Variabilele definite acolo sunt disponibile în toată pagina. Numele lor încep obligatoriu cu `--`.

</details>

## 2. Tabel ușor de citit

În tabelele din `meniu.html`, colorați **un rând din două** cu un fundal puțin diferit, iar rândul de sub mouse, cu altă culoare. Nu adăugați nicio clasă în HTML.

<details>
<summary>Soluție</summary>

```css
tbody tr:nth-child(even) {
    background-color: #f5ece2;
}

tbody tr:hover {
    background-color: #ead9c6;
}
```

`:nth-child(even)` și `:hover` sunt **pseudo-clase**: selectează elemente după poziția sau starea lor, nu după ce ați scris în HTML.

</details>

## 3. Meniul care răspunde

Faceți ca linkurile din meniul de navigare să-și schimbe culoarea când treceți cu mouse-ul peste ele **și** când ajungeți la ele cu tasta **Tab**. Testați navigarea doar din tastatură.

<details>
<summary>Soluție</summary>

```css
nav a:hover,
nav a:focus {
    color: #e8c39e;
}
```

`:focus` se aplică elementului selectat cu tastatura. Cine nu folosește mouse-ul are nevoie să vadă unde se află.

</details>

## 4. Un font de pe internet

Alegeți un font de pe [Google Fonts](https://fonts.google.com/) pentru titluri și folosiți-l pe site.

Apoi deschideți DevTools → **Network**, reîncărcați pagina și uitați-vă la ce servere cere browserul fișiere.

**Întrebare:** ce află Google despre vizitatorii cafenelei, de fiecare dată când cineva deschide site-ul? Cum ați putea evita asta?

<details>
<summary>Soluție</summary>

Google Fonts vă dă o linie `<link href="https://fonts.googleapis.com/css2?family=...">` de pus în `<head>` și numele fontului de folosit în `font-family`.

În **Network** apar cereri către `fonts.googleapis.com` și `fonts.gstatic.com`. Fiecare vizitator își trimite astfel adresa IP către Google. Ca să evitați asta, descărcați fișierele fontului, puneți-le pe serverul vostru (de exemplu în `site/fonturi/`) și declarați-le cu `@font-face`.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 6: Pregătire](Lab6.0-Pregatire)
