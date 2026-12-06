# Laborator 21: Provocări opționale

## 1. Scoaterea unui produs din comandă

În „Comanda mea”, fiecare rând din listă primește un buton mic, **×**, care scoate produsul din comandă și scade prețul din total.

<details>
<summary>Indiciu</summary>

Când creați `li`, creați și butonul, cu `createElement`, și îl adăugați în `li`. Prețul produsului îl țineți minte pe `li`, de exemplu `element.dataset.pret = pret`. La clic: `total = total - Number(element.dataset.pret)`, apoi `element.remove()`. Dacă lista rămâne goală, ascundeți secțiunea.

</details>

## 2. Fără clipire

Tema închisă se vede abia după ce pagina a fost desenată ([Lab 21.3](Lab21.3-Tema-inchisa)). Faceți ca tema aleasă să fie aplicată înainte ca browserul să deseneze pagina.

<details>
<summary>Indiciu</summary>

Un `<script>` **fără** `defer`, pus în `<head>`, rulează înainte ca restul paginii să fie citit ([Lab 19.2](Lab19.2-Primul-fisier-JavaScript)). În acel moment există deja elementul `<html>`, deci îi puteți pune clasa. Un script mic, într-un fișier separat, de exemplu `js/tema.js`, inclus în `antet.php` înaintea lui `site.js`:

```js
try {
    if (localStorage.getItem('tema') === 'inchisa') {
        document.documentElement.classList.add('tema-inchisa');
    }
} catch (eroare) {}
```

**Întrebare:** de ce nu puteți face la fel și cu restul codului din `site.js`?

</details>

## 3. Tema sistemului

Telefoanele și calculatoarele au o setare pentru tema închisă. La prima vizită, când `localStorage` nu are încă nimic, alegeți tema după setarea sistemului.

<details>
<summary>Indiciu</summary>

```js
const sistemulPreferaInchis = window.matchMedia('(prefers-color-scheme: dark)').matches;
aplicaTema(temaSalvata === 'inchisa' || (temaSalvata === null && sistemulPreferaInchis));
```

În DevTools puteți simula setarea: **Ctrl+Shift+P** → `Emulate CSS prefers-color-scheme: dark`.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 22: Pregătire](Lab22.0-Pregatire)
