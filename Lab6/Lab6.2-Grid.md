# 2. Grid

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** așezați elemente pe rânduri **și** coloane în același timp, cu CSS Grid.

## 1. Flexbox sau Grid?

| | Flexbox | Grid |
| --- | --- | --- |
| Dimensiuni | una: un rând **sau** o coloană | două: rânduri **și** coloane |
| Cine decide lățimea | conținutul elementelor | containerul, prin coloanele definite |
| Potrivit pentru | meniuri, bare de butoane, carduri care curg | galerii, formulare, zonele unei pagini |

Ca analogie: Flexbox e o coadă la casă, unde oamenii se așază unul după altul și se strâng cum pot. Grid e o tablă de șah, unde fiecare piesă are pătratul ei.

## 2. Galeria pe trei coloane

Adăugați în `stil.css`:

```css
#galerie {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
}
```

* `grid-template-columns` definește coloanele;
* `repeat(3, 1fr)` înseamnă „trei coloane de câte `1fr`”;
* `fr` (*fraction*) e o parte din spațiul disponibil: trei coloane de `1fr` împart lățimea în trei părți egale.

**Predicție:** secțiunea `#galerie` conține un `h2` și trei imagini. Cum se vor așeza?

Reîmprospătați.

<details>
<summary>Ce se întâmplă</summary>

Titlul „Galerie” ocupă prima celulă, ca și cum ar fi o imagine, iar a treia imagine trece pe al doilea rând. Grid-ul așază **toți copiii direcți** ai containerului, iar `h2` e unul dintre ei.

Mai mult, galeria iese în dreapta, mai lată decât restul paginii: fiecare imagine are 400 de pixeli lățime proprie, iar coloanele se lățesc ca să le cuprindă.

</details>

## 3. Titlul pe tot rândul

Liniile unui grid sunt numerotate, de la stânga la dreapta, începând cu 1:

```text
1         2         3         4
│ celula  │ celula  │ celula  │
│         │         │         │
-4        -3        -2        -1  ← numerotarea de la dreapta
```

Spuneți titlului să se întindă de la prima linie până la ultima:

```css
#galerie h2 {
    grid-column: 1 / -1;
}
```

`1 / -1` înseamnă „de la linia 1 până la ultima linie”, oricâte coloane ar fi.

## 4. Imaginile care nu încap

Adăugați o regulă pentru toate imaginile:

```css
img {
    max-width: 100%;
    height: auto;
}
```

`max-width: 100%` spune: „nu fi mai lată decât părintele”. `height: auto` păstrează proporțiile când lățimea scade. Această regulă e prezentă pe aproape orice site.

> **Întrebare:** de ce `max-width`, și nu `width: 100%`? Ce s-ar întâmpla cu logo-ul?

## 5. Pagina de contact pe două coloane

Pe pagina de contact, adresa și programul pot sta una lângă alta. În `contact.html`, puneți cele două secțiuni într-un `div`:

```html
<div class="doua-coloane">
    <section id="adresa">
        ...
    </section>

    <section id="program">
        ...
    </section>
</div>
```

Aici `div` e alegerea corectă: nu adaugă niciun sens, servește doar așezării în pagină.

Scrieți singuri regula `.doua-coloane`: grid cu două coloane egale și 24 de pixeli între ele.

<details>
<summary>Soluție</summary>

```css
.doua-coloane {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 24px;
}
```

</details>

## 6. O galerie care se adaptează singură

Cu `repeat(3, 1fr)`, galeria are mereu trei coloane, chiar și pe un telefon. Încercați această variantă:

```css
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
```

**Predicție:** micșorați fereastra. Câte coloane are galeria la 1000, la 600 și la 400 de pixeli?

`auto-fit` pune atâtea coloane câte încap, `minmax(200px, 1fr)` spune că o coloană are cel puțin 200 de pixeli și cel mult o parte egală din spațiu.

Puneți la loc `repeat(3, 1fr)`: în pagina următoare veți controla explicit ce se întâmplă pe ecrane mici.

## Checkpoint

* Când alegeți Grid în loc de Flexbox?
* Ce înseamnă unitatea `fr`?
* De ce titlul galeriei a ajuns în prima celulă? Cum l-ați întins pe tot rândul?
* Ce face `img { max-width: 100%; }`?

**Pasul următor:** [3. Responsive](Lab6/Lab6.3-Responsive)
