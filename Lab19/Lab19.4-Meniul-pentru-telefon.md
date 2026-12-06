# 4. Meniul pentru telefon

**Obiectiv:** pe ecranele mici, ascundeți meniul de navigare în spatele unui buton, cu JavaScript pentru clic și CSS pentru aspect.

## 1. Problema

DevTools → modul telefon (**Ctrl+Shift+M**), lățime 375 px ([Lab 6.3](Lab6.3-Responsive)). Antetul ocupă o bună parte din ecran: logo, apoi patru linkuri unul sub altul, înainte de orice conținut.

Soluția obișnuită: pe telefon, meniul e închis, iar un buton îl deschide.

## 2. Butonul

În `parti/antet.php`, înaintea lui `<nav>`, adăugați butonul. Elementul `nav` primește un `id`:

```html
        <button type="button" class="buton-meniu" aria-expanded="false" aria-controls="meniu-principal">Meniu ☰</button>
        <nav id="meniu-principal">
```

## 3. CSS-ul

În `css/stil.css`, după regulile din pagina 2:

```css
.buton-meniu {
    display: none;
}

@media (max-width: 600px) {
    .js .buton-meniu {
        display: block;
        justify-self: auto;
        background-color: #6b3e26;
    }

    .js #meniu-principal {
        display: none;
    }

    .js #meniu-principal.afisat {
        display: block;
    }

    nav ul {
        flex-direction: column;
        align-items: center;
        gap: 8px;
    }
}
```

| Regulă | Ce face |
| ------- | ------- |
| `.buton-meniu { display: none; }` | pe ecran mare, butonul nu apare |
| `.js .buton-meniu` | pe telefon, butonul apare doar dacă elementul `<html>` are clasa `js` |
| `.js #meniu-principal` | pe telefon, meniul e ascuns, tot doar cu clasa `js` |
| `.afisat` | meniul deschis |

Clasa `js` o pune JavaScript-ul. Dacă nu rulează, nu există clasa: butonul nu apare, iar meniul rămâne vizibil, ca până acum. E aceeași regulă ca la pagina 3.

## 4. JavaScript-ul

În `site.js`:

```js
// Lab 19: meniul de navigare pe telefon
document.documentElement.classList.add('js');
const butonMeniu = document.querySelector('.buton-meniu');
const navigare = document.querySelector('#meniu-principal');
if (butonMeniu && navigare) {
    butonMeniu.addEventListener('click', function () {
        const deschis = navigare.classList.toggle('afisat');
        butonMeniu.setAttribute('aria-expanded', deschis);
    });
}
```

| Cod | Ce face |
| --- | ------- |
| `document.documentElement` | elementul `<html>` |
| `classList.toggle('afisat')` | adaugă clasa dacă lipsește, o scoate dacă există. Întoarce `true` dacă acum clasa e prezentă |

Butonul nu știe nimic despre aspect. Schimbă doar o clasă, iar CSS-ul decide ce înseamnă ea. Așa puteți schimba aspectul fără să atingeți JavaScript-ul.

În modul telefon, dați clic pe **Meniu ☰**. Lărgiți apoi ecranul peste 600 px: butonul dispare și meniul apare pe un rând.

## 5. Experiment: numele clasei

Schimbați, în JavaScript și în CSS, `afisat` în `deschis`. Deschideți meniul pe telefon.

**Predicție:** arată la fel?

<details>
<summary>Ce se întâmplă</summary>

Meniul se deschide, dar are fundal verde deschis, pe care linkurile, deschise la culoare, aproape nu se văd. Clasa `.deschis` exista deja: e eticheta „Acum suntem deschiși” din [Lab 8](Lab8.2-Primele-instructiuni), cu `background-color` verde. Regula ei se aplică oricărui element cu clasa `deschis`, deci și meniului.

Numele claselor sunt comune pentru toată pagina. Alegeți nume care spun **ce** e elementul sau **în ce stare** e, și verificați în CSS dacă nu cumva sunt deja folosite. Puneți la loc `afisat`.

</details>

> [!TIP]
> Tema 2, cerința J3: meniul pentru telefon e una dintre funcționalitățile la alegere. Dacă îl alegeți, explicați în raport și de ce meniul rămâne folosibil fără JavaScript.

## Checkpoint

* De ce butonul și meniul ascuns depind de clasa `js`?
* Ce face `classList.toggle`? Ce întoarce?
* De ce JavaScript-ul schimbă o clasă, iar CSS-ul decide aspectul?
* De ce s-a făcut meniul verde cu clasa `deschis`?

**Pasul următor:** [Provocări opționale](Lab19-Provocari)

**Laboratorul următor:** [Laborator 20: Pregătire](Lab20.0-Pregatire)
