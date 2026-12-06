# 3. Evenimente

**Obiectiv:** faceți codul să reacționeze la un clic, cu un buton „Citește mai mult”, scris astfel încât textul să rămână accesibil și fără JavaScript.

## 1. Ideea

Pe pagina principală, „Despre noi” are două paragrafe. Proprietarul vrea doar primul vizibil, cu un buton care îl arată pe al doilea.

Cea mai simplă soluție ar fi să ascundeți paragraful direct în HTML. Dar atunci, un vizitator al cărui browser nu rulează JavaScript (sau unul la care fișierul `.js` nu s-a încărcat) nu l-ar putea citi niciodată.

Regula: HTML-ul arată tot, iar JavaScript-ul ascunde și adaugă butonul. Fără JavaScript, pagina rămâne completă.

## 2. HTML-ul

În `index.php`, al doilea paragraf din `#despre` primește un `id`, iar sub el vine butonul, ascuns cu atributul `hidden`:

```html
            <p id="despre-mai-mult">La noi puteți lucra liniștiți: avem internet rapid, prize la fiecare masă și o terasă deschisă din aprilie până în octombrie.</p>
            <button type="button" id="buton-despre" aria-expanded="false" aria-controls="despre-mai-mult" hidden>Citește mai mult</button>
```

| Atribut | Ce face |
| ------- | ------- |
| `type="button"` | un buton care nu trimite niciun formular |
| `hidden` | elementul nu se afișează. Butonul apare doar dacă JavaScript-ul rulează |
| `aria-expanded="false"` | spune cititoarelor de ecran că butonul ascunde ceva, iar acum e închis |
| `aria-controls` | ce element controlează butonul |

## 3. Codul

În `site.js`:

```js
// Lab 19: „Citește mai mult” pe pagina principală
const butonDespre = document.querySelector('#buton-despre');
const despreMaiMult = document.querySelector('#despre-mai-mult');
if (butonDespre && despreMaiMult) {
    despreMaiMult.hidden = true;
    butonDespre.hidden = false;

    butonDespre.addEventListener('click', function () {
        despreMaiMult.hidden = !despreMaiMult.hidden;
        const deschis = !despreMaiMult.hidden;
        butonDespre.textContent = deschis ? 'Citește mai puțin' : 'Citește mai mult';
        butonDespre.setAttribute('aria-expanded', deschis);
    });
}
```

| Cod | Ce face |
| --- | ------- |
| `if (butonDespre && despreMaiMult)` | doar pe pagina principală. Pe celelalte, `querySelector` dă `null`, adică fals |
| `.hidden = true` | ascunde elementul, la fel ca atributul din HTML |
| `addEventListener('click', function () { ... })` | „când se dă clic pe buton, rulează funcția aceasta”. Funcția nu rulează acum, ci la fiecare clic |
| `!despreMaiMult.hidden` | `!` întoarce valoarea: ascuns devine vizibil, vizibil devine ascuns |
| `condiție ? a : b` | ca în PHP |
| `setAttribute('aria-expanded', deschis)` | ține la zi informația pentru cititoarele de ecran |

Un **eveniment** e ceva ce se întâmplă pe pagină: un clic, o tastă, trimiterea unui formular, derularea paginii. Codul nu rulează de sus în jos și gata, ca PHP-ul, ci **așteaptă** evenimente.

Reîncărcați pagina principală și dați clic de câteva ori pe buton.

## 4. Experiment: fără JavaScript

DevTools → **Ctrl+Shift+P** (în Firefox, din setările DevTools) → scrieți `Disable JavaScript` → **Enter**. Reîncărcați pagina.

**Predicție:** ce vedeți la „Despre noi”?

<details>
<summary>Ce se întâmplă</summary>

Ambele paragrafe, fără buton. Pagina e completă. Fără JavaScript, butonul nu ar fi avut ce face, deci e mai bine să nu apară deloc.

Reporniți JavaScript-ul: **Ctrl+Shift+P** → `Enable JavaScript`.

</details>

Veți folosi aceeași comandă pentru captura P1 din Tema 2: validarea pe server se verifică cu JavaScript-ul oprit.

## 5. Experiment: o greșeală

Scrieți greșit numele unei variabile: `butonDespre.addEventListener` devine `butonDespr.addEventListener`. Reîncărcați.

**Predicție:** mai merge restul fișierului, de exemplu ziua de azi pe pagina de contact?

<details>
<summary>Ce se întâmplă</summary>

În **Console**, cu roșu:

```text
Uncaught ReferenceError: butonDespr is not defined
    at site.js:25
```

Butonul nu mai face nimic. O eroare oprește fișierul în locul unde a apărut: ce e **după** ea nu mai rulează. Pe pagina de contact merge în continuare, pentru că acolo `if (butonDespre && despreMaiMult)` e fals și linia greșită nu se execută.

Erorile JavaScript nu ajung niciodată în jurnalul serverului. Le găsiți doar în consolă, în browserul vizitatorului. De aceea consola rămâne deschisă tot laboratorul.

</details>

Reparați numele.

## Checkpoint

* Ce este un eveniment? Ce face `addEventListener`?
* Când rulează funcția dată lui `addEventListener`?
* De ce paragraful e ascuns de JavaScript, nu direct în HTML?
* Ce înseamnă `aria-expanded`?
* Unde găsiți erorile JavaScript? Ce se întâmplă cu restul codului după o eroare?

**Pasul următor:** [4. Meniul pentru telefon](Lab19.4-Meniul-pentru-telefon)
