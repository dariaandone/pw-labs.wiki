# 1. Elemente noi

**Obiectiv:** construiți pe pagina de meniu o „Comandă mea”: butoane create din JavaScript, o listă care crește la fiecare clic și totalul calculat în browser.

## 1. Ideea

Clientul vrea să vadă cât îl costă ce urmează să comande. Nimic nu se trimite la server: e un calcul făcut în browser, pentru el.

```text
Espresso      10 lei   [Adaugă]          Comanda mea
Cappuccino    12 lei   [Adaugă]  ──▶     • Espresso, 10 lei
...                                      • Cappuccino, 12 lei
                                         Total: 22 lei
```

## 2. Datele, în HTML

JavaScript-ul are nevoie de numele și prețul fiecărui produs. PHP le pune direct pe rând, în atribute `data-`. În `meniu.php`:

```php
                <tr data-nume="<?= e($produs['nume']) ?>" data-pret="<?= e($produs['pret']) ?>">
```

Atributele `data-...` sunt ale voastre: browserul nu face nimic cu ele, dar JavaScript-ul le citește prin `dataset`, ca în [Lab 20.2](Lab20.2-Mesajul-de-langa-camp). Trec prin `e()`: numele vin din baza de date.

Locul comenzii, înainte de „Prețurile includ TVA”:

```html
        <section id="comanda" hidden>
            <h2>Comanda mea</h2>
            <ul id="lista-comanda"></ul>
            <p>Total: <strong id="total-comanda">0 lei</strong></p>
            <button type="button" id="goleste-comanda">Golește</button>
        </section>
```

`hidden`: comanda apare abia la primul produs adăugat.

## 3. Prețul, ca în PHP

În `site.js`, aceeași regulă ca `pret()` din [Lab 15.2](Lab15.2-Meniul-din-baza-de-date):

```js
// Lab 21: prețul afișat, ca funcția pret() din PHP: 12 -> "12 lei", 12.5 -> "12,50 lei"
function formateazaPret(lei) {
    return lei.toFixed(2).replace('.', ',').replace(',00', '') + ' lei';
}
```

`toFixed(2)` scrie numărul cu exact 2 zecimale, ca text, și rotunjește: `0.1 + 0.2` devine `'0.30'` ([Lab 19.1](Lab19.1-Consola)).

## 4. Butoanele și lista

```js
// Lab 21: „Comanda mea” pe pagina de meniu
const sectiuneComanda = document.querySelector('#comanda');
if (sectiuneComanda) {
    const listaComanda = document.querySelector('#lista-comanda');
    const totalComanda = document.querySelector('#total-comanda');
    let total = 0;

    // O coloană nouă în fiecare tabel, cu un buton pe fiecare rând
    document.querySelectorAll('main thead tr').forEach(function (rand) {
        const cap = document.createElement('th');
        cap.textContent = 'Comandă';
        rand.append(cap);
    });

    document.querySelectorAll('tr[data-pret]').forEach(function (rand) {
        const buton = document.createElement('button');
        buton.type = 'button';
        buton.textContent = 'Adaugă';

        buton.addEventListener('click', function () {
            const pret = Number(rand.dataset.pret);
            const element = document.createElement('li');
            element.textContent = `${rand.dataset.nume}, ${formateazaPret(pret)}`;
            listaComanda.append(element);

            total = total + pret;
            totalComanda.textContent = formateazaPret(total);
            sectiuneComanda.hidden = false;
        });

        const celula = document.createElement('td');
        celula.append(buton);
        rand.append(celula);
    });

    document.querySelector('#goleste-comanda').addEventListener('click', function () {
        listaComanda.replaceChildren();
        total = 0;
        totalComanda.textContent = formateazaPret(0);
        sectiuneComanda.hidden = true;
    });
}
```

| Cod | Ce face |
| --- | ------- |
| `document.createElement('button')` | creează un element nou. Există doar în memorie, încă nu e pe pagină |
| `buton.type`, `buton.textContent` | îi dați atributele și textul |
| `rand.append(celula)` | abia acum elementul apare pe pagină, la sfârșitul rândului |
| `.forEach(function (rand) { ... })` | rulează funcția pentru fiecare element găsit, ca `foreach` |
| `rand.dataset.pret` | valoarea atributului `data-pret`, ca text: `"10.00"`. `Number` o face număr |
| `let total` | se schimbă la fiecare clic, deci `let`, nu `const` |
| `replaceChildren()` | scoate tot ce e în listă |

Funcția de la `click` folosește `rand`, variabila din `forEach`. Fiecare buton își amintește **rândul lui**, chiar dacă bucla s-a terminat de mult. Așa știe fiecare buton ce produs să adauge.

Butoanele sunt create de JavaScript, nu scrise în HTML: fără JavaScript nu ar avea ce face, deci nu apar.

Adăugați câteva produse, apoi apăsați **Golește**.

## 5. Experiment: `textContent` sau `innerHTML`

Rândul din listă se putea scrie și așa:

```js
element.innerHTML = `${rand.dataset.nume}, ${formateazaPret(pret)}`;
```

`innerHTML` citește textul ca **HTML**, iar `textContent` îl pune ca text simplu.

**Întrebare:** în panou, un angajat adaugă un produs cu numele `<img src="x" onerror="alert('XSS')">`. Ce se întâmplă cu fiecare variantă, când un client îl adaugă la comandă?

<details>
<summary>Răspuns</summary>

Cu `textContent`, în listă apare exact textul `<img src=...>`. Cu `innerHTML`, browserul creează o imagine, care nu se încarcă, iar `onerror` rulează codul. E XSS ([Lab 9.2](Lab9.2-XSS)), de data aceasta făcut în browser, nu în PHP.

`e()` din PHP a protejat HTML-ul trimis de server, iar `data-nume` conține textul corect. Dar JavaScript-ul îl poate transforma la loc în HTML, dacă îl pune cu `innerHTML`. Regula: **`textContent`** pentru orice text care vine din date. `innerHTML` doar pentru HTML scris de voi, în cod.

Puteți încerca: adăugați produsul din panou, schimbați temporar în `innerHTML`, adăugați-l la comandă. Apoi puneți `textContent` la loc și ștergeți produsul.

</details>

## Checkpoint

* Ce face `createElement`? Când apare elementul pe pagină?
* Cum ajung numele și prețul de la PHP la JavaScript?
* De ce sunt butoanele create din JavaScript, nu scrise în HTML?
* Cum știe fiecare buton ce produs să adauge?
* De ce `textContent` și nu `innerHTML`?

**Pasul următor:** [2. Confirmarea ștergerii](Lab21.2-Confirmarea-stergerii)
