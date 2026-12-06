# Laborator 19: Provocări opționale

## 1. Închiderea meniului cu Escape

Pe telefon, meniul deschis trebuie să se închidă și la apăsarea tastei **Escape**.

<details>
<summary>Indiciu</summary>

Evenimentul se numește `keydown` și se ascultă pe tot documentul: `document.addEventListener('keydown', function (eveniment) { ... })`. Tasta apăsată e în `eveniment.key`.

</details>

<details>
<summary>Soluție</summary>

În interiorul lui `if (butonMeniu && navigare) { ... }`:

```js
    document.addEventListener('keydown', function (eveniment) {
        if (eveniment.key === 'Escape' && navigare.classList.contains('afisat')) {
            navigare.classList.remove('afisat');
            butonMeniu.setAttribute('aria-expanded', false);
            butonMeniu.focus();
        }
    });
```

`eveniment` e un obiect pe care browserul îl dă funcției, cu detalii despre ce s-a întâmplat. `focus()` mută focusul înapoi pe buton, ca un utilizator care navighează cu tastatura să știe unde a rămas.

</details>

## 2. Cât timp mai e deschis?

Pe pagina principală, sub „Acum suntem deschiși”, afișați cu JavaScript câte minute mai sunt până la închidere, calculate după ora vizitatorului.

**Întrebare:** ce problemă are calculul pentru un vizitator din alt fus orar? Gândiți-vă la [pagina 2](Lab19.2-Primul-fisier-JavaScript).

<details>
<summary>Indiciu</summary>

Ora de închidere o poate trimite PHP-ul, într-un atribut: `<p class="stare deschis" data-inchide="20:00">`. În JavaScript, o citiți cu `element.dataset.inchide`. Minutele de acum: `new Date().getHours() * 60 + new Date().getMinutes()`.

</details>

## 3. Anul din subsol

Subsolul afișează anul cu PHP: `<?= date('Y') ?>`. Faceți același lucru cu JavaScript.

**Întrebare:** care variantă e mai bună? Pentru cine ar conta diferența?

<details>
<summary>Răspuns</summary>

PHP-ul e mai bun: anul e deja în HTML, deci îl văd și motoarele de căutare, și vizitatorii fără JavaScript, iar pagina nu se schimbă după încărcare. JavaScript e potrivit doar pentru ce serverul nu poate ști: ce face vizitatorul pe pagină, cât de lat e ecranul lui, ce a ales.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 20: Pregătire](Lab20.0-Pregatire)
