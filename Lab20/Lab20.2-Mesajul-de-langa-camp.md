# 2. Mesajul de lângă câmp

**Obiectiv:** verificați telefonul în timp ce vizitatorul îl scrie și afișați un mesaj clar sub câmp, dar abia după ce vizitatorul a avut ocazia să termine.

## 1. Locurile pentru mesaje

În `rezervare.php`, formularul primește un `id`, iar câmpurile pe care le veți verifica primesc fiecare un loc gol pentru eroare, legat de câmp prin `aria-describedby`. Primul câmp:

```html
        <form action="rezerva.php" method="post" id="formular-rezervare">
            <p>
                <label for="nume">Nume</label>
                <input type="text" id="nume" name="nume" required aria-describedby="eroare-nume">
                <span class="eroare-camp" id="eroare-nume"></span>
            </p>
```

Faceți la fel pentru `telefon`, `email`, `data`, `ora` și `persoane`: `aria-describedby="eroare-..."` la sfârșitul etichetei `<input>` și un `<span class="eroare-camp" id="eroare-...">` sub ea. Regula numelor: `eroare-` + `id`-ul câmpului.

Clasa `eroare-camp` o aveți din [Lab 17.1](Lab17.1-Lista-produselor). Adăugați în `css/stil.css`:

```css
.eroare-camp:empty {
    display: none;
}

input[aria-invalid="true"] {
    border-color: #b00020;
}
```

| Selector | Ce selectează |
| -------- | ------------- |
| `.eroare-camp:empty` | locurile de eroare goale: nu ocupă spațiu |
| `input[aria-invalid="true"]` | câmpurile marcate greșite: chenar roșu |

## 2. Funcția care afișează eroarea

În `js/site.js`:

```js
// Lab 20: afișează sau șterge mesajul de eroare de lângă un câmp
function arataEroare(camp, text) {
    const loc = document.querySelector('#eroare-' + camp.id);
    if (loc) {
        loc.textContent = text;
    }
    camp.setAttribute('aria-invalid', text !== '' ? 'true' : 'false');
}
```

Cu text gol, mesajul dispare și câmpul nu mai e marcat. `aria-invalid` îi spune și cititoarei de ecran că valoarea e greșită.

## 3. Telefonul

Adăugați, tot în `site.js`:

```js
// Lab 20: telefonul, verificat în timp ce scrieți
const campTelefon = document.querySelector('#telefon');
if (campTelefon) {
    function verificaTelefon() {
        if (/^0[0-9]{9}$/.test(campTelefon.value)) {
            arataEroare(campTelefon, '');
        } else {
            arataEroare(campTelefon, 'Telefonul are 10 cifre și începe cu 0, de exemplu 0722123456.');
        }
    }
    campTelefon.addEventListener('input', verificaTelefon);
}
```

`/^0[0-9]{9}$/` e aceeași expresie regulată ca în `rezerva.php` ([Lab 9.3](Lab9.3-Validare-pe-server)). În JavaScript se scrie între `/.../`, fără ghilimele, iar `.test(text)` dă `true` sau `false`.

## 4. Experiment: prea devreme

Începeți să scrieți un telefon: `0`, `07`, `072`...

**Predicție:** ce vede vizitatorul?

<details>
<summary>Ce se întâmplă</summary>

Mesajul roșu apare de la prima cifră și stă acolo până la a zecea. Vizitatorul nu a greșit nimic, doar nu a terminat. E ca un profesor care corectează lucrarea în timp ce o scrieți.

</details>

Regula bună:

1. cât timp vizitatorul scrie prima dată în câmp, nu-l deranjați;
2. când **iese** din câmp (evenimentul `blur`), verificați;
3. din acel moment, verificați la fiecare tastă, ca mesajul să dispară imediat ce a corectat.

Înlocuiți ultimul rând, `campTelefon.addEventListener('input', verificaTelefon);`, cu:

```js
    campTelefon.addEventListener('blur', function () {
        campTelefon.dataset.atins = 'da';
        verificaTelefon();
    });
    campTelefon.addEventListener('input', function () {
        if (campTelefon.dataset.atins === 'da') {
            verificaTelefon();
        }
    });
```

| Cod | Ce face |
| --- | ------- |
| `'blur'` | evenimentul care apare când câmpul pierde focusul: clic în altă parte, **Tab** |
| `campTelefon.dataset.atins = 'da'` | pune pe câmp atributul `data-atins="da"`. Un loc în care să țineți minte ceva despre un element |

Încercați din nou: scrieți `072`, apăsați **Tab** (apare mesajul), reveniți și completați numărul (mesajul dispare la ultima cifră). În **Elements**, câmpul are acum `data-atins="da"` și `aria-invalid="false"`.

## Checkpoint

* Cum se leagă mesajul de eroare de câmpul lui?
* Ce face `/^0[0-9]{9}$/.test(...)`?
* De ce nu se verifică telefonul de la prima tastă?
* Când apare evenimentul `blur`?
* La ce folosește `dataset`?

**Pasul următor:** [3. Validarea la trimitere](Lab20.3-Validarea-la-trimitere)
