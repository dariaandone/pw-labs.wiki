# Laborator 6: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, verificați în modul telefon și pe desktop. Puteți folosi un AI pentru explicații, dar codul îl scrieți voi.

## 1. Antetul care rămâne sus

Pe pagina principală, derulați în jos: antetul cu meniul dispare. Faceți ca antetul să rămână lipit de marginea de sus a ferestrei în timp ce derulați, fără să acopere conținutul la început.

**Întrebare:** pe un telefon, ce dezavantaj are un antet care rămâne mereu pe ecran?

<details>
<summary>Soluție</summary>

```css
header {
    position: sticky;
    top: 0;
}
```

`position: sticky` lasă elementul în locul lui obișnuit până când, la derulare, ar ieși din ecran; din acel moment rămâne lipit la `top: 0`. Pe un telefon, un antet lipit ocupă permanent o parte din ecranul și așa mic. O variantă e să-l lipiți doar pe ecrane mari, într-o media query cu `min-width`.

</details>

## 2. Modul întunecat

Multe telefoane și calculatoare au o setare pentru tema întunecată. Faceți ca site-ul cafenelei să folosească automat culori închise pentru fundal și deschise pentru text când vizitatorul are activată tema întunecată.

Puteți testa fără să schimbați setările sistemului: în Chrome, DevTools → meniul cu trei puncte → **More tools → Rendering** → **Emulate CSS media feature prefers-color-scheme**.

<details>
<summary>Soluție</summary>

```css
@media (prefers-color-scheme: dark) {
    body {
        color: #f1e6da;
        background-color: #1f1712;
    }

    h1,
    h2 {
        color: #e8c39e;
    }

    #oferta li {
        border-color: #4a3a2f;
        background-color: #2b211a;
    }
}
```

Dacă ați rezolvat provocarea cu variabile din Laboratorul 5, e și mai simplu: în media query redefiniți doar variabilele din `:root`.

</details>

## 3. Zonele paginii, cu nume

Pe ecrane late (peste 900 de pixeli), afișați pagina principală pe două coloane: în stânga, secțiunile „Despre noi” și „Cum ne pregătim cafeaua”, iar în dreapta, pe toată înălțimea lor, „Oferta zilei”. Galeria rămâne dedesubt, pe toată lățimea. Folosiți `grid-template-areas`.

<details>
<summary>Soluție</summary>

```css
@media (min-width: 901px) {
    main {
        display: grid;
        grid-template-columns: 2fr 1fr;
        grid-template-areas:
            "titlu    titlu"
            "intro    intro"
            "despre   oferta"
            "preparare oferta"
            "galerie  galerie";
        column-gap: 32px;
        max-width: 1100px;
    }

    main h1 { grid-area: titlu; }
    main > p { grid-area: intro; }
    #despre { grid-area: despre; }
    #preparare { grid-area: preparare; }
    #oferta { grid-area: oferta; }
    #galerie { grid-area: galerie; }

    #oferta ul {
        flex-direction: column;
    }

    #oferta li {
        flex: 0 0 auto;
    }
}
```

Fiecare șir de caractere din `grid-template-areas` e un rând, iar fiecare cuvânt, o celulă. Un nume repetat întinde zona peste mai multe celule. `main > p` înseamnă „paragrafele care sunt copii **direcți** ai lui `main`”.

De ce e nevoie de `#oferta li { flex: 0 0 auto; }`? În Laboratorul 6.1, cardurile au `flex: 1 1 200px`. Când direcția devine `column`, `flex-basis` nu mai înseamnă lățime, ci **înălțime**: fiecare card ar avea 200 de pixeli înălțime. Cu `flex: 0 0 auto`, cardurile își iau înălțimea după conținut.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 7: Pregătire](Lab7.0-Pregatire)
