# 2. Primul fișier JavaScript

**Obiectiv:** legați un fișier `.js` de toate paginile site-ului și scrieți primul cod care schimbă pagina: ziua de azi, evidențiată în program.

## 1. Fișierul

Ca CSS-ul, JavaScript-ul stă într-un fișier separat, inclus în toate paginile. Creați folderul `js` și fișierul `js/site.js`:

```js
// JavaScript-ul site-ului Boabe
// Fiecare bucată verifică întâi dacă elementele ei există pe pagina curentă.

console.log('site.js a pornit');
```

`console.log` scrie în consolă. E echivalentul lui `var_dump` pentru depanare, doar că mesajul apare în DevTools, nu în pagină.

În `parti/antet.php`, sub rândul cu `stil.css`:

```html
    <script src="/js/site.js" defer></script>
```

Reîncărcați orice pagină: în **Console** apare `site.js a pornit`.

> [!NOTE]
> Tema 2 cere ca JavaScript-ul să stea în fișiere `.js` separate, nu în atribute ca `onclick="..."` în HTML. Motivul e același ca la CSS: HTML-ul descrie conținutul, iar comportamentul stă într-un singur loc, ușor de găsit.

## 2. Experiment: fără `defer`

Ștergeți `defer` și adăugați în `site.js`:

```js
console.log(document.querySelector('h1'));
```

**Predicție:** ce apare în consolă?

<details>
<summary>Ce se întâmplă</summary>

`null`. Browserul citește HTML-ul de sus în jos. Când ajunge la `<script>`, în `<head>`, se oprește, descarcă și rulează fișierul. În acel moment, `<h1>` nu a fost încă citit: pentru JavaScript, nu există.

Cu `defer`, browserul descarcă fișierul în paralel, dar îl rulează abia **după** ce a citit toată pagina. Puneți `defer` la loc. Ștergeți rândul de test.

</details>

## 3. Ziua de azi în program

Pe pagina de contact, programul are două rânduri: „Luni - Vineri” și „Sâmbătă - Duminică”. Faceți rândul valabil azi să iasă în evidență. Adăugați în `site.js`:

```js
// Lab 19: ziua de azi, evidențiată în programul de pe pagina de contact
const programul = document.querySelectorAll('#program li');
if (programul.length === 2) {
    const zi = new Date().getDay(); // 0 = duminică, 1 = luni, ..., 6 = sâmbătă
    const esteWeekend = zi === 0 || zi === 6;
    if (esteWeekend) {
        programul[1].classList.add('azi');
    } else {
        programul[0].classList.add('azi');
    }
}
```

Și în `css/stil.css`:

```css
/* Lab 19: JavaScript */
#program li.azi {
    font-weight: bold;
}

#program li.azi::after {
    content: " (azi)";
}
```

| Cod | Ce face |
| --- | ------- |
| `querySelectorAll('#program li')` | rândurile din lista cu `id="program"` |
| `programul.length === 2` | dacă pagina nu are programul (orice pagină în afară de contact), lista e goală și codul nu face nimic |
| `new Date()` | data și ora de acum, **de pe calculatorul vizitatorului** |
| `.getDay()` | ziua săptămânii. Atenție: 0 e duminică, nu luni |
| `===`, `\|\|` | ca în PHP |
| `programul[0]` | primul element din listă, ca în tablourile PHP |
| `.classList.add('azi')` | adaugă clasa `azi`. Stilul îl dă CSS-ul, nu JavaScript-ul |
| `::after` cu `content` | CSS adaugă textul „(azi)” după element |

Deschideți pagina de contact: rândul de azi e îngroșat, cu „(azi)” după el.

Fișierul `site.js` e inclus în **toate** paginile, dar programul există doar pe contact. De aceea fiecare bucată de cod verifică întâi dacă găsește elementele de care are nevoie. Fără verificare, pe celelalte pagini, `programul[0].classList` ar da o eroare care ar opri tot restul fișierului.

## 4. Experiment: ora cui?

Pe pagina principală, „Acum suntem deschiși/închiși” e calculat de PHP ([Lab 8.2](Lab8.2-Primele-instructiuni)). Programul evidențiat e calculat de JavaScript.

> **Întrebare:** un turist din Japonia deschide site-ul. După ce oră se calculează fiecare?

<details>
<summary>Răspuns</summary>

PHP folosește ora serverului, cu `Europe/Bucharest`: corect pentru cafenea. JavaScript folosește ora calculatorului vizitatorului: în Japonia e deja ziua următoare, deci vinerea de la București e sâmbătă în Tokyo, iar programul evidențiat e cel de weekend.

Pentru „ziua de azi” la o cafenea din București, ora serverului e cea corectă. JavaScript e bun pentru ce ține de vizitator: ora lui, ecranul lui, ce face el pe pagină.

</details>

## Checkpoint

* Unde se pune `<script>`? Ce face `defer`?
* De ce a afișat `querySelector('h1')` valoarea `null` fără `defer`?
* De ce verifică fiecare bucată de cod dacă elementele ei există?
* De ce schimbă JavaScript o **clasă**, în loc să scrie direct stilul?
* A cui oră folosește `new Date()`?

**Pasul următor:** [3. Evenimente](Lab19.3-Evenimente)
