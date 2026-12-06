# 3. Tema închisă

**Obiectiv:** adăugați un buton care comută site-ul între tema deschisă și cea închisă și faceți browserul să țină minte alegerea, de la o pagină la alta.

## 1. Butonul

În `parti/subsol.php`, sub rândul cu anul:

```html
        <p><button type="button" id="buton-tema" class="secundar" aria-pressed="false" hidden>Temă închisă</button></p>
```

`aria-pressed`: butonul e un comutator, apăsat sau nu. `hidden`: apare doar dacă JavaScript-ul rulează.

## 2. Culorile

Tema închisă e o clasă pe `<html>`, ca `js` din [Lab 19.4](Lab19.4-Meniul-pentru-telefon). În `css/stil.css`:

```css
/* Lab 21: tema închisă */
.tema-inchisa body {
    color: #efe3d6;
    background-color: #1f1712;
}

.tema-inchisa h1,
.tema-inchisa h2 {
    color: #e8c39e;
}

.tema-inchisa a {
    color: #f0a875;
}

.tema-inchisa input,
.tema-inchisa select,
.tema-inchisa textarea,
.tema-inchisa dialog {
    color: #efe3d6;
    background-color: #2d221b;
}
```

## 3. Comutarea

```js
// Lab 21: tema închisă, ținută minte de browser între vizite
const butonTema = document.querySelector('#buton-tema');
if (butonTema) {
    function aplicaTema(inchisa) {
        document.documentElement.classList.toggle('tema-inchisa', inchisa);
        butonTema.setAttribute('aria-pressed', inchisa);
        butonTema.textContent = inchisa ? 'Temă deschisă' : 'Temă închisă';
    }

    butonTema.hidden = false;

    butonTema.addEventListener('click', function () {
        const inchisa = !document.documentElement.classList.contains('tema-inchisa');
        aplicaTema(inchisa);
    });
}
```

Apăsați butonul: site-ul se întunecă. Mergeți apoi la **Meniu**.

**Predicție:** pe pagina nouă, ce temă e?

<details>
<summary>Ce se întâmplă</summary>

Tema deschisă. Fiecare pagină e o cerere nouă, iar browserul pornește JavaScript-ul de la zero. Clasa adăugată pe pagina principală nu mai există. Alegerea trebuie ținută minte undeva.

</details>

## 4. `localStorage`

Browserul are un spațiu în care un site își poate păstra mici valori, ca text, de la o vizită la alta: `localStorage`. Spre deosebire de un cookie ([Lab 10.2](Lab10.2-Cookie-uri)), nu e trimis la server: rămâne în browser.

Înlocuiți rândul `butonTema.hidden = false;` cu:

```js
    let temaSalvata = null;
    try {
        temaSalvata = localStorage.getItem('tema');
    } catch (eroare) {
        // Unele browsere, de exemplu în anumite ferestre private, nu dau voie
    }
    aplicaTema(temaSalvata === 'inchisa');
    butonTema.hidden = false;
```

Și în funcția de la `click`, după `aplicaTema(inchisa);`:

```js
        try {
            localStorage.setItem('tema', inchisa ? 'inchisa' : 'deschisa');
        } catch (eroare) {
            // Tema se schimbă, doar că nu va fi ținută minte
        }
```

| Cod | Ce face |
| --- | ------- |
| `localStorage.setItem('tema', 'inchisa')` | păstrează valoarea sub numele `tema` |
| `localStorage.getItem('tema')` | o citește. Dacă nu există, `null` |
| `try { ... } catch (eroare) { ... }` | ca în PHP ([Lab 15.4](Lab15.4-Erori-si-fisiere-ascunse)): unele browsere refuză `localStorage`, iar codul nu trebuie să se oprească din cauza asta |

Alegeți tema închisă și navigați prin site. Închideți browserul și deschideți-l din nou: tema rămâne.

În DevTools → **Application** → **Local Storage** → adresa site-ului vedeți `tema` cu valoarea ei. O puteți schimba sau șterge de acolo, la fel ca un cookie.

## 5. Experiment: clipirea

Alegeți tema închisă și apăsați **F5** de câteva ori, atent la ecran.

**Predicție:** apare tema închisă din prima clipă?

<details>
<summary>Ce se întâmplă</summary>

Pentru o fracțiune de secundă se vede tema deschisă. Cu `defer`, JavaScript-ul rulează **după** ce pagina a fost citită și, adesea, desenată ([Lab 19.2](Lab19.2-Primul-fisier-JavaScript)). Abia atunci pune clasa `tema-inchisa`.

Rezolvarea e provocarea 2 a acestui laborator.

</details>

> [!TIP]
> Tema 2, cerința J3: comutarea între temă deschisă și închisă e una dintre funcționalitățile la alegere.

## Checkpoint

* De ce tema se pierdea la trecerea pe altă pagină?
* Ce e `localStorage`? Cu ce diferă de un cookie?
* De ce sunt `getItem` și `setItem` în `try`/`catch`?
* De ce se vede tema deschisă pentru o clipă, la reîncărcare?

**Pasul următor:** [4. Filtrarea fără reîncărcare](Lab21.4-Filtrarea-fara-reincarcare)
