# 4. Stil pentru formulare

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** faceți formularul ușor de citit și de completat, inclusiv de pe telefon și doar din tastatură, și arătați vizitatorului ce câmpuri sunt greșite.

## 1. Câmpurile unul sub altul

Acum, etichetele și câmpurile stau pe același rând, inegal. Adăugați în `stil.css`:

```css
/* Lab 7: formularul de rezervare */

form {
    display: grid;
    gap: 16px;
    max-width: 480px;
}

form p {
    margin: 0;
}

label {
    display: block;
    margin-bottom: 4px;
    font-weight: bold;
}

input,
select,
textarea {
    width: 100%;
    padding: 8px;
    border: 1px solid #c9b6a3;
    border-radius: 6px;
}
```

Reîmprospătați. Formularul arată mai ordonat, dar două lucruri nu sunt în regulă: butoanele radio și căsuța sunt întinse pe toată lățimea, iar textul din câmpuri arată altfel decât restul paginii.

## 2. Selectori după atribut

Butoanele radio și căsuța sunt tot `input`, deci au primit `width: 100%`. Le puteți selecta după valoarea atributului `type`:

```css
input[type="radio"],
input[type="checkbox"] {
    width: auto;
}

fieldset {
    border: 1px solid #e0d2c3;
    border-radius: 8px;
}

fieldset label {
    display: inline-block;
    margin-right: 16px;
    font-weight: normal;
}
```

`input[type="radio"]` înseamnă „elementele `input` cu atributul `type` egal cu `radio`”.

## 3. Experiment: fontul câmpurilor

Scrieți ceva în câmpul **Nume** și comparați cu textul unui paragraf.

**Predicție:** de ce textul din câmp are alt font și altă mărime, deși `body` are `font-family` setat?

<details>
<summary>Ce se întâmplă</summary>

Câmpurile de formular **nu moștenesc** fontul de la părinte: browserul le dă un font propriu, de sistem, de obicei mai mic. E o excepție de la moștenirea din [Laboratorul 5](Lab5/Lab5.1-Primul-CSS).

</details>

Adăugați în regula pentru `input, select, textarea`:

```css
    font: inherit;
```

`inherit` cere explicit valoarea părintelui.

## 4. Butonul

```css
button {
    justify-self: start;
    padding: 12px 24px;
    border: none;
    border-radius: 6px;
    background-color: #6b3e26;
    color: #fdf8f2;
    font: inherit;
    font-weight: bold;
    cursor: pointer;
    transition: background-color 0.2s;
}

button:hover {
    background-color: #3b2a20;
}
```

* `justify-self: start` oprește butonul să se întindă pe toată lățimea grid-ului;
* `cursor: pointer` arată mânuța, ca la un link;
* `transition` face schimbarea culorii treptată, în 0,2 secunde, în loc de bruscă.

## 5. Completat doar din tastatură

Dați clic în bara de adrese, apoi apăsați **Tab** de mai multe ori. Completați tot formularul **fără mouse**: Tab pentru câmpul următor, săgețile pentru butoanele radio și listă, Spațiu pentru căsuță, Enter pentru trimitere.

**Întrebare:** vedeți mereu în ce câmp vă aflați? Pentru cine contează asta?

Faceți câmpul curent ușor de observat:

```css
input:focus,
select:focus,
textarea:focus,
button:focus {
    outline: 3px solid #e8c39e;
    outline-offset: 2px;
}
```

> [!WARNING]
> Veți găsi pe internet sfatul `outline: none`, „ca să dispară chenarul urât”. Nu-l urmați fără să puneți altceva în loc. Fără el, cine folosește tastatura nu mai știe unde se află în pagină.

## 6. Câmpurile greșite

Browserul știe deja ce câmpuri sunt invalide (pagina 2). Le puteți colora.

**Experimentul A.** Adăugați:

```css
input:invalid {
    border-color: #b00020;
}
```

**Predicție:** cum arată formularul imediat ce deschideți pagina, înainte să scrieți ceva?

<details>
<summary>Ce se întâmplă</summary>

Toate câmpurile obligatorii apar cu roșu de la început, pentru că sunt goale, deci invalide. Vizitatorul e certat înainte să fi greșit ceva.

</details>

**Experimentul B.** Înlocuiți `:invalid` cu `:user-invalid`. Reîncărcați pagina, apoi scrieți `12345` la telefon și treceți la câmpul următor.

`:user-invalid` se aplică doar după ce vizitatorul a interacționat cu câmpul. Păstrați varianta B, extinsă la toate câmpurile:

```css
input:user-invalid,
select:user-invalid,
textarea:user-invalid {
    border-color: #b00020;
}
```

## 7. Culoarea controalelor

Butoanele radio și căsuța sunt albastre, în culoarea implicită a browserului. Schimbați-le culoarea cu o singură proprietate:

```css
form {
    accent-color: #6b3e26;
}
```

Puteți adăuga linia în regula `form` existentă.

## 8. Verificați pe telefon

În modul telefon din DevTools, la 375 de pixeli, completați formularul. Toate câmpurile încap? Butonul e suficient de mare pentru un deget?

## Checkpoint

* Ce selectează `input[type="checkbox"]`?
* De ce câmpurile au nevoie de `font: inherit`?
* De ce nu ștergeți `outline` fără să puneți altceva în loc?
* Ce diferență este între `:invalid` și `:user-invalid`?

**Pasul următor:** [5. Cu AI: formularul generat](Lab7/Lab7.5-Cu-AI)
