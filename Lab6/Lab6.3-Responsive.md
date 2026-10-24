# 3. Responsive

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** faceți site-ul ușor de folosit pe telefon, cu aceleași fișiere HTML și reguli CSS diferite pentru ecrane mici.

Majoritatea vizitatorilor unei cafenele de cartier deschid site-ul de pe telefon, pe drum. Un site **responsive** se adaptează la lățimea ecranului.

## 1. Modul telefon din DevTools

Deschideți DevTools (**F12**) și apăsați **Ctrl+Shift+M** (pe Mac, **Cmd+Shift+M**). Browserul simulează un ecran de telefon. Sus, alegeți un model de telefon din listă, de exemplu **iPhone SE** (375 de pixeli lățime). Alegeți un model anume, nu doar o lățime: numai așa browserul se poartă exact ca un telefon.

**Predicție:** cum va arăta pagina principală pe un ecran de 375 de pixeli?

<details>
<summary>Ce se întâmplă</summary>

Pagina apare **micșorată**, ca și cum ați privi tot site-ul de pe desktop de la distanță: textul e minuscul, iar pe un telefon real ar trebui să măriți cu două degete ca să citiți ceva.

Telefoanele presupun că un site fără instrucțiuni speciale a fost făcut pentru desktop. Îl desenează pe o lățime de aproximativ 980 de pixeli, apoi îl micșorează ca să încapă pe ecran.

</details>

## 2. Linia care lipsea

Adăugați în `<head>`, pe **toate** paginile, sub `<meta charset="UTF-8">`:

```html
<meta name="viewport" content="width=device-width, initial-scale=1">
```

Această linie îi spune telefonului: „lățimea paginii este lățimea ecranului, fără micșorare”.

Reîmprospătați în modul telefon. Textul are acum o mărime normală.

## 3. Ce nu merge încă

Rămâneți la 375 de pixeli și parcurgeți cele trei pagini. Notați ce arată prost:

| Pagina | Problema |
| ------ | -------- |
| | |
| | |
| | |

<details>
<summary>Ce am găsit noi</summary>

* antetul: logo-ul și meniul se înghesuie pe un rând;
* galeria: trei imagini minuscule pe un rând;
* contactul: două coloane foarte înguste.

Cardurile ofertei arată deja bine: trec singure unul sub altul, datorită lui `flex-wrap`.

</details>

## 4. Media queries

O **media query** aplică reguli doar când ecranul îndeplinește o condiție:

```css
@media (max-width: 600px) {
    /* reguli aplicate doar când fereastra are cel mult 600 de pixeli */
}
```

Adăugați la **finalul** lui `stil.css`:

```css
@media (max-width: 600px) {
    header {
        flex-direction: column;
        gap: 12px;
    }

    #galerie,
    .doua-coloane {
        grid-template-columns: 1fr;
    }
}
```

> **Întrebare:** de ce regula trebuie scrisă la **finalul** fișierului? Ce s-ar întâmpla dacă ar fi la început? Gândiți-vă la ce ați aflat despre cascadă în Laboratorul 5.

Testați în modul telefon la 375 de pixeli, apoi trageți de marginea zonei simulate și treceți încet peste 600 de pixeli. Urmăriți momentul în care se schimbă așezarea.

## 5. Unde puneți limita?

Valoarea `600px` nu vine de la un anumit telefon. Limita se pune acolo unde **conținutul** începe să arate prost. Lărgiți încet fereastra de la 320 de pixeli în sus și căutați momentul în care galeria ar putea trece pe două coloane. Pentru asta puteți adăuga o a doua media query.

<details>
<summary>O variantă</summary>

```css
@media (min-width: 601px) and (max-width: 800px) {
    #galerie {
        grid-template-columns: 1fr 1fr;
    }
}
```

</details>

## 6. Mobile first

Voi ați scris întâi stilul pentru desktop și apoi excepțiile pentru ecrane mici. Multe echipe fac invers: scriu întâi stilul pentru telefon, cel mai simplu, și apoi adaugă așezări mai complexe pentru ecrane mari, cu `min-width`:

```css
#galerie {
    display: grid;
    grid-template-columns: 1fr;
}

@media (min-width: 601px) {
    #galerie {
        grid-template-columns: repeat(3, 1fr);
    }
}
```

Rezultatul e același. Avantajul: telefonul, care are cel mai slab procesor și cea mai lentă conexiune, primește regulile cele mai simple.

## Checkpoint

* Ce face linia `meta viewport`? Ce se întâmplă fără ea?
* Când se aplică regulile dintr-o `@media (max-width: 600px)`?
* De ce media query stă la finalul foii de stil?
* După ce alegeți lățimea la care se schimbă așezarea?

**Pasul următor:** [4. Cu AI: de la descriere la layout](Lab6/Lab6.4-Cu-AI)
