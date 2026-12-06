# 1. Contorul de caractere

**Obiectiv:** afișați, sub câmpul pentru mesaj, câte caractere a scris vizitatorul din cele 500 permise, actualizat la fiecare tastă.

## 1. Unde se afișează

În `rezervare.php`, sub câmpul `mesaj`, adăugați un loc pentru contor și legați-l de câmp:

```html
                <textarea id="mesaj" name="mesaj" rows="4" maxlength="500" aria-describedby="contor-mesaj"></textarea>
                <span class="contor" id="contor-mesaj"></span>
```

Locul e gol. Fără JavaScript rămâne gol și nu deranjează pe nimeni.

`aria-describedby="contor-mesaj"`: o cititoare de ecran citește textul contorului atunci când vizitatorul ajunge în câmp.

## 2. Evenimentul `input`

În `js/site.js`:

```js
// Lab 20: contorul de caractere pentru mesaj
const campMesaj = document.querySelector('#mesaj');
const contorMesaj = document.querySelector('#contor-mesaj');
if (campMesaj && contorMesaj) {
    function actualizeazaContor() {
        const scrise = campMesaj.value.length;
        contorMesaj.textContent = `${scrise} / ${campMesaj.maxLength} caractere`;
        contorMesaj.classList.toggle('aproape-plin', campMesaj.maxLength - scrise < 50);
    }
    campMesaj.addEventListener('input', actualizeazaContor);
    actualizeazaContor();
}
```

| Cod | Ce face |
| --- | ------- |
| `campMesaj.value` | ce e scris acum în câmp, ca text |
| `campMesaj.maxLength` | valoarea atributului `maxlength` din HTML: 500. Limita stă într-un singur loc |
| `'input'` | evenimentul care apare la **orice** schimbare a câmpului: o tastă, lipirea unui text, ștergerea |
| `classList.toggle('aproape-plin', condiție)` | cu al doilea argument, `toggle` adaugă clasa dacă e adevărat și o scoate dacă e fals |
| `actualizeazaContor` fără paranteze | dați funcția lui `addEventListener`, ca s-o apeleze el, la fiecare eveniment. Cu paranteze, ați apela-o o singură dată, acum |
| `actualizeazaContor();` la final | contorul apare de la început, „0 / 500”, nu abia după prima tastă |

În `css/stil.css`:

```css
/* Lab 20: validarea în timp ce scrieți */
.contor {
    display: block;
    margin-top: 0.25rem;
    font-size: 0.9rem;
    color: #6b5a4e;
}

.contor.aproape-plin {
    color: #b00020;
    font-weight: bold;
}
```

Scrieți în câmpul pentru mesaj. Lipiți un text lung: contorul se face roșu când mai sunt mai puțin de 50 de caractere.

## 3. Experiment: `input` sau `change`?

Înlocuiți, pentru o clipă, `'input'` cu `'change'`. Scrieți în câmp.

**Predicție:** când se actualizează contorul?

<details>
<summary>Ce se întâmplă</summary>

Doar când ieșiți din câmp. `change` apare o singură dată, când vizitatorul a terminat de modificat câmpul și l-a părăsit. `input` apare la fiecare modificare. Pentru un contor care urmărește ce scrieți, `input` e cel potrivit. Puneți-l la loc.

</details>

> [!TIP]
> Tema 2, cerința J3: contorul de caractere e una dintre funcționalitățile la alegere.

## Checkpoint

* Ce conține `campMesaj.value`?
* De ce citiți limita din `maxLength` în loc să scrieți 500 în JavaScript?
* Când apare evenimentul `input`? Dar `change`?
* De ce `addEventListener('input', actualizeazaContor)` și nu `actualizeazaContor()`?

**Pasul următor:** [2. Mesajul de lângă câmp](Lab20.2-Mesajul-de-langa-camp)
