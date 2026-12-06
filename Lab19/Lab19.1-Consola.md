# 1. Consola

**Obiectiv:** scrieți primele instrucțiuni JavaScript în consola browserului și vedeți unde rulează JavaScript, comparativ cu PHP.

## 1. Cine rulează codul?

```text
                  server                          browser
PHP:     rulează aici, construiește HTML ──▶ primește HTML gata făcut
JS:      trimite fișierul .js, ca pe CSS ──▶ rulează aici, schimbă pagina
```

PHP rulează **înainte** ca pagina să plece de pe server. Vizitatorul nu vede niciodată codul PHP, doar rezultatul ([Lab 8.1](Lab8.1-PHP-pe-server)).

JavaScript rulează **după** ce pagina a ajuns în browser. Serverul îl trimite ca pe orice fișier, iar browserul îl rulează. Oricine îl poate citi și modifica.

## 2. Consola

Deschideți pagina principală a site-ului, apoi DevTools (**F12**) → **Console**. Scrieți, pe rând, apăsând **Enter** după fiecare:

```js
2 + 3
let nume = 'Ana'
`Bună, ${nume}!`
nume.length
nume.toUpperCase()
```

| Cod | Ce face | În PHP |
| --- | ------- | ------ |
| `let nume = 'Ana'` | creează o variabilă | `$nume = 'Ana';` |
| `` `Bună, ${nume}!` `` | text cu o variabilă în el, între ghilimele **întoarse** | `"Bună, $nume!"` |
| `nume.length` | lungimea textului | `mb_strlen($nume)` |
| `nume.toUpperCase()` | textul cu majuscule | `mb_strtoupper($nume)` |

`;` de la sfârșit e opțional în JavaScript, dar în fișiere îl veți pune mereu.

`let` creează o variabilă care se poate schimba. `const` creează una care nu se mai schimbă după prima valoare. În fișiere veți folosi `const` de câte ori puteți.

## 3. Experiment: `+` cu text

**Predicție:** ce dau cele două rânduri?

```js
'5' + 3
'5' - 3
```

<details>
<summary>Ce se întâmplă</summary>

`'53'` și `2`.

În JavaScript, `+` înseamnă și adunare, și lipirea textelor. Dacă unul dintre termeni e text, `+` lipește. `-` nu are alt sens decât scăderea, deci JavaScript transformă `'5'` în număr.

În PHP, lipirea se face cu `.` ([Lab 8.2](Lab8.2-Primele-instructiuni)), deci `'5' + 3` dă 8. În JavaScript, valorile dintr-un formular vin mereu ca **text**, ca în PHP: dacă vreți să le adunați, le transformați întâi în număr, cu `Number('5')`.

</details>

```js
typeof '5'
typeof 5
0.1 + 0.2
```

Ultimul rând dă `0.30000000000000004`. E problema lui `FLOAT` din [Lab 11.3](Lab11.3-Tipuri-de-date): JavaScript păstrează numerele cu zecimale la fel. Pentru prețuri afișate, veți rotunji.

## 4. Pagina, din JavaScript

Pagina pe care o vedeți e accesibilă din JavaScript prin `document`. Încercați:

```js
document.title
document.querySelector('h1')
document.querySelector('h1').textContent
document.querySelector('h1').textContent = 'Cafeneaua mea'
```

| Cod | Ce face |
| --- | ------- |
| `document.querySelector('h1')` | primul element care se potrivește cu selectorul, același ca în CSS ([Lab 5.2](Lab5.2-Selectori)) |
| `.textContent` | textul elementului. Se poate citi și schimba |

Titlul din pagină s-a schimbat.

**Predicție:** ce arată **Ctrl+U**, sursa paginii? Ce se întâmplă la **F5**?

<details>
<summary>Ce se întâmplă</summary>

**Ctrl+U** arată titlul vechi: e HTML-ul trimis de server, iar serverul nu știe nimic. **Inspect** (tabul **Elements**) arată titlul nou: e pagina așa cum e acum în browser, după JavaScript ([Lab 4.1](Lab4.1-Anatomia-paginii)).

La **F5**, titlul vechi revine. Browserul cere pagina din nou de la server și uită tot ce a făcut JavaScript.

</details>

Încercați și:

```js
document.querySelectorAll('nav a')
document.querySelectorAll('nav a').length
document.querySelector('body').style.backgroundColor = 'lightblue'
```

`querySelectorAll` dă **toate** elementele potrivite, nu doar primul.

## 5. Experiment: cine controlează JavaScript-ul?

Intrați pe pagina de rezervare. În consolă:

```js
document.querySelector('#persoane').max = 100
```

Alegeți 50 de persoane și trimiteți formularul.

**Predicție:** trece rezervarea?

<details>
<summary>Ce se întâmplă</summary>

Browserul o lasă să plece: ați schimbat chiar regula câmpului. Serverul o refuză cu `422`: `rezerva.php` verifică singur ([Lab 9.3](Lab9.3-Validare-pe-server)).

Tot ce rulează în browser e sub controlul vizitatorului, ca atributele HTML și cookie-urile ([Lab 10.2](Lab10.2-Cookie-uri)). JavaScript face pagina mai plăcută, dar nu apără nimic. Validarea pe server rămâne.

</details>

## Checkpoint

* Unde rulează PHP? Unde rulează JavaScript?
* Ce dă `'5' + 3` în JavaScript? De ce?
* Ce face `document.querySelector`?
* De ce nu se vede în **Ctrl+U** o schimbare făcută cu JavaScript?
* De ce nu poate înlocui JavaScript-ul validarea pe server?

**Pasul următor:** [2. Primul fișier JavaScript](Lab19.2-Primul-fisier-JavaScript)
