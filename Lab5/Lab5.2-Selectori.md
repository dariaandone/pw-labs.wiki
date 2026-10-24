# 2. Selectori și cascada

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI. Scrieți predicțiile **înainte** de fiecare experiment.

**Obiectiv:** alegeți precis elementele cărora li se aplică o regulă și înțelegeți ce regulă câștigă când mai multe se contrazic.

## 1. Selectorii de bază

| Selector | Se aplică | Exemplu |
| -------- | --------- | ------- |
| `p` | tuturor elementelor `p` | `p { ... }` |
| `.pret` | elementelor cu `class="pret"` | `<span class="pret">` |
| `#oferta` | elementului cu `id="oferta"` | `<section id="oferta">` |
| `nav a` | elementelor `a` aflate **oriunde în interiorul** unui `nav` | linkurile din meniu, nu și cele din pagină |
| `h1, h2` | și lui `h1`, și lui `h2` | |
| `a.activ` | elementelor `a` care au și clasa `activ` | |

Spre deosebire de `id`, o clasă se poate pune pe oricâte elemente, iar un element poate avea mai multe clase: `class="pret redus"`.

## 2. Antetul, subsolul și meniul

Adăugați în `stil.css`:

```css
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
```

> **Întrebare:** de ce am scris `nav a`, și nu doar `a`? Ce s-ar fi întâmplat cu linkurile de telefon și e-mail din pagina de contact?

## 3. Clase: pagina curentă și prețurile

Vizitatorul trebuie să vadă pe ce pagină se află. În `index.html`, adăugați clasa `activ` linkului **Acasă**:

```html
<li><a href="index.html" class="activ">Acasă</a></li>
```

În `meniu.html`, clasa merge pe linkul **Meniu**, iar în `contact.html`, pe **Contact**. Apoi, în `stil.css`:

```css
nav a.activ {
    text-decoration: underline;
}
```

Acum prețurile din oferta zilei. Ca să colorați doar prețul, nu tot rândul, aveți nevoie de un element în jurul lui. `span` este pentru text ce `div` este pentru blocuri: o cutie fără sens, folosită doar ca să-i dați un stil.

```html
<li>Espresso dublu <span class="pret">12 lei</span></li>
```

Faceți la fel pentru celelalte două produse (și ștergeți virgulele dinaintea prețurilor), apoi:

```css
.pret {
    color: #a0522d;
    font-weight: bold;
}
```

## 4. Cine câștigă?

Când mai multe reguli setează aceeași proprietate pentru același element, se aplică una singură. Faceți experimentele de mai jos **la finalul** lui `stil.css`, pe rând. Pentru fiecare, scrieți întâi predicția.

**Experimentul A**

```css
p { color: blue; }
p { color: green; }
```

**Predicție:** paragrafele vor fi albastre sau verzi?

**Experimentul B.** Ștergeți regulile de la A și scrieți:

```css
.pret { color: red; }
span { color: blue; }
```

**Predicție:** prețurile vor fi roșii sau albastre? Regula `span` e scrisă mai jos.

**Experimentul C.** Ștergeți regulile de la B și scrieți:

```css
#despre p { color: orange; }
p { color: green; }
```

**Predicție:** de ce culoare vor fi paragrafele din „Despre noi”? Dar cele din „Oferta zilei”?

**Experimentul D.** Păstrați regulile de la C și adăugați în HTML, primului paragraf din „Despre noi”, `style="color: purple;"`.

**Predicție:** de ce culoare va fi acest paragraf?

<details>
<summary>Rezultatele</summary>

* **A:** verzi. La reguli la fel de specifice, câștigă **ultima** scrisă.
* **B:** roșii. Un selector cu **clasă** e mai specific decât unul cu **element**, oricare ar fi ordinea.
* **C:** în „Despre noi”, portocalii, pentru că un selector cu **id** e mai specific decât unul cu element. În restul paginii, verzi.
* **D:** mov. Atributul `style` e mai specific decât orice selector din foaia de stil.

</details>

Pe scurt, de la cel mai puternic la cel mai slab:

```text
style="..."  >  #id  >  .clasa  >  element
```

La egalitate, câștigă regula scrisă mai jos. Această ordine se numește **specificitate**, iar mecanismul care decide se numește **cascadă**: de aici vine „Cascading” din numele CSS.

## 5. Uitați-vă cu DevTools

Lăsați experimentul D pe loc. Clic dreapta pe paragraful mov → **Inspect**. În panoul **Styles** vedeți toate regulile care se potrivesc elementului, de la cea mai specifică la cea mai slabă. Regulile pierzătoare apar **tăiate cu o linie**.

Acesta e cel mai important instrument când „o regulă nu se aplică”: arată dacă regula se potrivește elementului și, dacă da, cine o bate.

> [!WARNING]
> Există și `!important` (`color: red !important;`), care câștigă aproape orice. Nu-l folosiți ca să „reparați” o regulă care nu se aplică: ascunde problema și o face mai greu de rezolvat data viitoare. Aflați întâi cine câștigă, cu DevTools.

Ștergeți toate regulile de experiment și atributul `style` de la D.

## 6. Clasă sau `id`?

| | `id` | clasă |
| --- | --- | --- |
| De câte ori apare în pagină | o singură dată | de oricâte ori |
| Specificitate | mare | medie |
| Folosit pentru | o secțiune anume, linkuri `#oferta` | stiluri refolosite: `pret`, `activ` |

Pentru stiluri, preferați clasele. Cu `id`-uri ajungeți repede la reguli greu de bătut.

## Checkpoint

* Ce diferență este între `nav a` și `a`?
* Două reguli cu același selector setează culori diferite. Care câștigă?
* Ordonați după specificitate: `p`, `#despre`, `.pret`, `style="..."`.
* Unde vedeți în DevTools că o regulă a pierdut?

**Pasul următor:** [3. Box model](Lab5/Lab5.3-Box-model)
