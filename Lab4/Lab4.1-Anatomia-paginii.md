# 1. Anatomia unei pagini

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul de pe această pagină cu mâna voastră, fără AI și fără copy-paste. Durează puțin mai mult, dar așa rețineți.

**Obiectiv:** scrieți de la zero scheletul unei pagini HTML, înțelegeți ce face fiecare linie și vedeți cum interpretează browserul codul vostru.

În laboratoarele anterioare, Nginx a trimis browserului fișiere. Acum ne ocupăm de **conținutul** lor. HTML (HyperText Markup Language) nu este un limbaj de programare: nu calculează și nu decide nimic. El **descrie** ce se află în pagină: un titlu, un paragraf, o listă, o imagine.

## 1. Scrieți scheletul

În VS Code, deschideți `index.html`, ștergeți tot conținutul și scrieți:

```html
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Boabe, cafenea de cartier</title>
</head>
<body>
    <h1>Boabe, cafenea de cartier</h1>
    <p>Deschisă din 2019. Cafea prăjită de noi, deserturi făcute în casă.</p>
</body>
</html>
```

Salvați și reîmprospătați browserul. Ar trebui să vedeți un titlu mare și, sub el, un paragraf.

> [!TIP]
> VS Code completează automat tagurile de închidere: când scrieți `<p>`, apare singur `</p>`. E util, dar fiți atenți să nu rămână dublate.

## 2. Elemente, taguri și atribute

Aproape tot ce scrieți în HTML are aceeași formă:

```text
<p class="nota">Deschisă din 2019.</p>
 │ └────┬─────┘ └───────┬────────┘└┬─┘
 │      │               │          └─── tag de închidere
 │      │               └────────────── conținutul
 │      └────────────────────────────── atribut: nume="valoare"
 └───────────────────────────────────── tag de deschidere
```

Tot ansamblul, de la `<p>` la `</p>`, se numește **element**. Elementele pot conține alte elemente, ca niște cutii puse una în alta:

```text
html
├── head
│   ├── meta
│   └── title
└── body
    ├── h1
    └── p
```

Această structură în formă de arbore se numește **DOM** (Document Object Model). Browserul o construiește din codul vostru și apoi o afișează.

## 3. Ce face fiecare linie

| Linia | Ce face |
| ----- | ------- |
| `<!DOCTYPE html>` | Spune browserului că pagina folosește HTML modern. Fără ea, browserul intră în „modul de compatibilitate” cu paginile din anii '90. |
| `<html lang="ro">` | Rădăcina paginii. `lang="ro"` spune că textul e în română: contează pentru cititoarele de ecran, traducere automată și despărțirea în silabe. |
| `<head>` | Informații **despre** pagină. Nimic de aici nu apare în corpul paginii. |
| `<meta charset="UTF-8">` | Cum sunt codificate literele din fișier. Fără ea, diacriticele se pot strica (vedeți experimentul de mai jos). |
| `<title>` | Titlul din fila browserului, din istoric, din favorite și din rezultatele motoarelor de căutare. |
| `<body>` | Tot ce se vede în pagină. |
| `<h1>` | Titlul principal al paginii (*heading* de nivel 1). |
| `<p>` | Un paragraf. |

> **Întrebare:** Unde apare textul din `<title>`? Căutați-l în browser înainte să citiți mai departe.

## 4. Experiment: codificarea greșită

În `<meta charset="UTF-8">`, înlocuiți `UTF-8` cu `ISO-8859-1`, o codificare veche, fără diacritice românești. Salvați.

**Predicție:** ce se va întâmpla cu literele ă, î, ș, ț?

Reîmprospătați browserul și observați.

<details>
<summary>Ce se întâmplă</summary>

În loc de `Deschisă` apare ceva de tipul `DeschisÄƒ`. Fișierul e salvat în UTF-8, unde `ă` ocupă **doi** octeți. Browserul i-a citit cu codificarea anunțată, ISO-8859-1, în care fiecare octet e o literă separată, deci un singur `ă` a devenit două caractere ciudate.

Uitați-vă și la ce trimite serverul:

```bash
curl -I localhost
```

Antetul `Content-Type: text/html` nu spune nimic despre codificare, deci browserul se bazează pe linia `meta` din pagină. Dacă ea lipsește sau e greșită, browserul ghicește, iar uneori ghicește greșit.

</details>

Puneți la loc `UTF-8` și verificați că diacriticele revin.

## 5. Experiment: un tag neînchis

Ștergeți `</h1>` de la finalul titlului. Salvați.

**Predicție:** browserul va afișa o eroare? Va ignora titlul? Ce se va întâmpla cu paragraful?

Reîmprospătați și observați.

Acum comparați două lucruri:

1. **Sursa paginii:** clic dreapta → **View Page Source** (sau **Ctrl+U**). Vedeți exact fișierul trimis de Nginx, cu tagul lipsă.
2. **Inspect:** clic dreapta pe paragraf → **Inspect**. Vedeți arborele DOM construit de browser.

<details>
<summary>Ce se întâmplă</summary>

Browserul nu afișează nicio eroare. El **repară** codul cum crede de cuviință: fiindcă `<h1>` nu a fost închis, paragraful ajunge **în interiorul** titlului și apare și el mare și îngroșat. În **Inspect** vedeți `<p>` în interiorul lui `<h1>`, iar browserul a adăugat singur `</h1>` mai jos.

Browserele sunt foarte tolerante, ca să nu se „strice” internetul la fiecare greșeală. Pentru voi asta înseamnă că o greșeală nu vă e semnalată: pagina doar arată ciudat.

</details>

Puneți la loc `</h1>`.

> [!TIP]
> Pentru a găsi greșelile pe care browserul le ascunde, folosiți validatorul: [validator.w3.org](https://validator.w3.org/#validate_by_input), opțiunea **Validate by Direct Input**. Lipiți codul paginii și apăsați **Check**.

## 6. Sursa paginii sau Inspect?

| | Sursa paginii (Ctrl+U) | Inspect (F12) |
| --- | --- | --- |
| Ce arată | fișierul trimis de server, exact cum e | ce a înțeles browserul din el |
| Se poate modifica? | nu | da, dar doar temporar, până la reîmprospătare |
| Când o folosiți | să vedeți ce a trimis serverul | să înțelegeți de ce pagina arată cum arată |

Sursa paginii este, de fapt, același lucru pe care îl vedeți cu `curl localhost`.

**Încercați:** modificarea din Inspect.

1. Deschideți pagina normală (`http://IP:PORT_SITE`), nu fereastra cu sursa.
2. Clic dreapta pe paragraf → **Inspect**.
3. Faceți dublu clic pe textul din paragraf, în arborele DOM, scrieți altceva și apăsați Enter. Textul se schimbă și în pagină.
4. Reîmprospătați cu **F5**. Modificarea dispare.
5. Rulați `curl localhost` în terminal. Fișierul nu s-a schimbat.

Ați modificat doar copia din browser, nu fișierul de pe server. Util ca să încercați repede o idee, fără să editați fișierul.

> [!NOTE]
> Faceți Inspect pe pagina normală. Dacă îl faceți pe fereastra cu sursa (`view-source:`), veți vedea arborele paginii de vizualizare, nu pe cel al paginii voastre.

## Checkpoint

* Ce diferență este între un tag și un element?
* Ce se află în `<head>` și ce în `<body>`?
* De ce o pagină cu greșeli în HTML se afișează totuși?
* Ce vedeți în Inspect și nu vedeți în sursa paginii?

**Pasul următor:** [2. Text și semantică](Lab4.2-Text-si-semantica)
