# 1. Flexbox

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI. Scrieți predicțiile înainte de fiecare modificare.

**Obiectiv:** așezați elemente pe un rând, aliniați-le și lăsați-le să treacă pe rândul următor când nu mai încap.

Până acum, elementele bloc s-au așezat unul sub altul. Pentru un meniu pe orizontală sau pentru carduri puse unul lângă altul aveți nevoie de un mod de așezare: **Flexbox**.

## 1. Meniul pe un rând

Acum, linkurile din meniu sunt o listă verticală, cu buline. Adăugați în `stil.css`:

```css
nav ul {
    display: flex;
}
```

**Predicție:** ce se întâmplă cu cele trei elemente `li`?

Reîmprospătați.

<details>
<summary>Ce se întâmplă</summary>

Cele trei elemente se așază pe un rând, lipite unul de altul. Bulinele dispar, pentru că un element dintr-un container flex nu mai e afișat ca element de listă.

</details>

`display: flex` se pune pe **părinte** (containerul), iar efectul se vede la **copiii** lui direcți. Completați regula:

```css
nav ul {
    display: flex;
    gap: 24px;
    margin: 0;
    padding: 0;
    list-style: none;
}
```

`gap` este spațiul dintre elemente. `margin`, `padding` și `list-style` șterg stilurile implicite ale listei.

## 2. Cele două axe

Un container flex are două axe:

```text
            axa principală (justify-content) →
          ┌───────────────────────────────────────┐
  axa     │ ┌───────┐  ┌───────┐  ┌───────┐       │
secundară │ │ Acasă │  │ Meniu │  │Contact│       │
  (align- │ └───────┘  └───────┘  └───────┘       │
  items)  └───────────────────────────────────────┘
    ↓
```

* `justify-content` aranjează elementele **pe** axa principală: la început, la sfârșit, centrat, cu spațiu între ele.
* `align-items` le aliniază **pe** axa secundară: sus, jos, la mijloc.
* `flex-direction` alege axa principală: `row` (rând, implicit) sau `column` (coloană).

Pe rând, încercați în `nav ul` fiecare dintre valorile de mai jos. Pentru fiecare, scrieți întâi predicția.

| Adăugați | Predicția voastră | Ce s-a întâmplat |
| -------- | ----------------- | ---------------- |
| `justify-content: center;` | | |
| `justify-content: flex-end;` | | |
| `justify-content: space-between;` | | |
| `flex-direction: column;` | | |

Ștergeți-le pe toate după experiment.

## 3. Antetul: logo în stânga, meniu în dreapta

Antetul conține două elemente: logo-ul și `nav`. Faceți din antet un container flex:

```css
header {
    display: flex;
    align-items: center;
    justify-content: space-between;
}
```

**Predicție:** unde ajunge logo-ul și unde ajunge meniul? Ce face `align-items: center`?

Verificați în Inspect: selectați `header`. Lângă el apare eticheta `flex`. Dați clic pe ea, iar browserul desenează axele și spațiile.

## 4. Cardurile ofertei

Cele trei carduri ale ofertei sunt unul sub altul. Puneți-le pe un rând:

```css
#oferta ul {
    display: flex;
    flex-wrap: wrap;
    gap: 16px;
    padding: 0;
    list-style: none;
}
```

În regula `#oferta li` existentă, ștergeți `margin-bottom: 8px;` (acum spațiul îl dă `gap`) și adăugați:

```css
    flex: 1 1 200px;
```

`flex: 1 1 200px` înseamnă, în ordine:

| Valoare | Proprietate | Ce face |
| ------- | ----------- | ------- |
| `1` | `flex-grow` | cardul poate **crește** ca să umple spațiul rămas |
| `1` | `flex-shrink` | cardul se poate **micșora** când nu e loc |
| `200px` | `flex-basis` | lățimea de pornire, înainte de creștere sau micșorare |

**Predicție:** micșorați încet fereastra browserului. Ce se întâmplă cu cardurile când nu mai încap trei de câte 200 de pixeli pe un rând?

<details>
<summary>Ce se întâmplă</summary>

Pe ecran lat, cele trei carduri împart rândul în mod egal. Când nu mai încap trei, al treilea trece pe rândul următor și se lățește cât tot rândul, iar apoi, la o fereastră și mai îngustă, fiecare card ocupă un rând. Asta face `flex-wrap: wrap`: permite trecerea pe rândul următor. Fără el, cardurile s-ar înghesui pe un singur rând.

Încercați să ștergeți `flex-wrap: wrap;` și comparați.

</details>

## Checkpoint

* Pe ce element se pune `display: flex`: pe container sau pe elementele pe care vreți să le așezați?
* Ce diferență este între `justify-content` și `align-items`?
* Ce face `gap`?
* De ce cardurile trec pe rândul următor? Ce proprietate permite asta?

**Pasul următor:** [2. Grid](Lab6/Lab6.2-Grid)
