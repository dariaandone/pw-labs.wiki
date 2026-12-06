# 4. Filtrarea fără reîncărcare

**Obiectiv:** faceți câmpul de căutare din meniu să ascundă, în timp ce vizitatorul scrie, produsele care nu se potrivesc, fără să mai ceară pagina de la server.

## 1. Două căutări

Căutarea din [Lab 16.2](Lab16.2-Cautarea-in-meniu) trimite formularul, iar serverul răspunde cu o pagină nouă. Merge oricând, chiar fără JavaScript, iar adresa se poate trimite cuiva.

Pentru un meniu de câteva produse, toate sunt deja pe pagină. JavaScript-ul le poate ascunde pe cele care nu se potrivesc, la fiecare tastă, fără nicio cerere. Păstrați-le pe amândouă: cea din JavaScript e mai rapidă, cea din PHP funcționează oriunde.

## 2. Diacriticele

Pe server, MySQL găsea „Brioșă” și când căutați `briosa` ([Lab 12.2](Lab12.2-Filtrare)). În JavaScript, `'Brioșă'.includes('briosa')` e `false`. Trebuie să simplificați textul întâi. În `site.js`:

```js
// Lab 21: textul fără diacritice și cu litere mici: „Brioșă” -> „briosa”
function simplifica(text) {
    return text.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
}
```

| Cod | Ce face |
| --- | ------- |
| `normalize('NFD')` | desparte fiecare literă cu diacritic în două: litera simplă și semnul. `ș` devine `s` + virguliță dedesubt |
| `replace(/[̀-ͯ]/g, '')` | șterge semnele. `/g` înseamnă „toate”, nu doar primul |
| `toLowerCase()` | litere mici |

Încercați în consolă: `simplifica('Tartă cu LĂMÂIE')`.

## 3. Filtrarea

În `meniu.php`, deasupra mesajului „Niciun produs nu se potrivește” scris de PHP, adăugați unul pentru JavaScript:

```html
        <p id="niciun-rezultat" hidden>Niciun produs nu se potrivește.</p>
```

În `site.js`:

```js
// Lab 21: căutarea din meniu filtrează rândurile în timp ce scrieți
const campCautare = document.querySelector('#q');
const niciunRezultat = document.querySelector('#niciun-rezultat');
if (campCautare && niciunRezultat) {
    campCautare.addEventListener('input', function () {
        const cautat = simplifica(campCautare.value.trim());
        let gasite = 0;

        document.querySelectorAll('main table').forEach(function (tabel) {
            let gasiteInTabel = 0;
            tabel.querySelectorAll('tr[data-nume]').forEach(function (rand) {
                const sePotriveste = simplifica(rand.dataset.nume).includes(cautat);
                rand.hidden = !sePotriveste;
                if (sePotriveste) {
                    gasiteInTabel = gasiteInTabel + 1;
                }
            });
            tabel.hidden = gasiteInTabel === 0;
            gasite = gasite + gasiteInTabel;
        });

        niciunRezultat.hidden = gasite > 0;
    });
}
```

| Cod | Ce face |
| --- | ------- |
| `'input'` | la fiecare tastă ([Lab 20.1](Lab20.1-Contorul-de-caractere)) |
| `.includes(cautat)` | conține textul? Ca `LIKE '%...%'`. Textul gol e conținut în orice: câmpul golit arată tot |
| `rand.hidden = !sePotriveste` | ascunde rândurile care nu se potrivesc |
| `tabel.hidden = gasiteInTabel === 0` | o categorie fără niciun produs găsit dispare cu totul, cu titlu cu tot |
| `data-nume` | atributul din [pagina 1](Lab21.1-Elemente-noi): îl refolosiți |

Scrieți `cu`, apoi `lamaie`, apoi `xyz`, apoi ștergeți tot.

## 4. Experiment: ce caută fiecare

Scrieți `cu` în câmp, fără să apăsați **Caută**. Apoi apăsați **Caută**.

**Predicție:** apar aceleași produse? Ce se schimbă în bara de adrese?

<details>
<summary>Ce se întâmplă</summary>

Aceleași patru produse. Prima dată, JavaScript-ul a ascuns rândurile, iar adresa nu s-a schimbat. După **Caută**, pagina a venit de la server, cu `?q=cu`, și conține doar cele patru produse: celelalte nici nu au ajuns în browser.

Filtrarea din JavaScript lucrează doar cu ce e deja pe pagină. Pentru un catalog cu mii de produse, pe mai multe pagini, căutarea trebuie să rămână pe server. Sau JavaScript-ul trebuie să ceară serverului doar rezultatele, fără o pagină întreagă: asta faceți în [Lab 22](Lab22.1-JSON-din-PHP).

</details>

> [!TIP]
> Tema 2, cerința J3: „căutare care filtrează lista fără reîncărcarea paginii” e una dintre funcționalitățile la alegere. Modelul e cel de mai sus.

## Checkpoint

* Ce face `simplifica()`? De ce e nevoie de ea în JavaScript, dar nu și în SQL?
* Ce face `includes`? Ce întoarce pentru textul gol?
* Când dispare un tabel întreg?
* Care e diferența dintre căutarea din JavaScript și cea din PHP? Când e potrivită fiecare?

**Pasul următor:** [Provocări opționale](Lab21-Provocari)

**Laboratorul următor:** [Laborator 22: Pregătire](Lab22.0-Pregatire)
