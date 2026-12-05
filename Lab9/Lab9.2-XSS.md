# 2. Afișarea sigură a datelor (XSS)

**Obiectiv:** demonstrați că un text venit de la vizitator, afișat neschimbat, poate rescrie pagina și poate rula cod în browserul altcuiva. Apoi închideți problema cu `htmlspecialchars`.

## 1. Experiment: căutați HTML

În caseta de căutare din meniu, scrieți:

```text
<b>latte</b>
```

**Predicție:** ce apare după „Rezultate pentru:”?

<details>
<summary>Ce se întâmplă</summary>

Apare **latte**, îngroșat, fără `<b>` și `</b>`. Apăsați **Ctrl+U**:

```html
<p>Rezultate pentru: <strong><b>latte</b></strong>. ...
```

Linia `<?= $q ?>` a pus textul vizitatorului în pagină exact cum era. Browserul nu are cum să știe că `<b>` a fost scris de un vizitator și nu de voi: pentru el, totul e HTML.

</details>

## 2. Experiment: căutați un script

Căutați acum:

```text
<script>document.querySelector('h1').textContent='Titlu modificat'</script>
```

**Predicție:** ce se întâmplă cu pagina?

<details>
<summary>Ce se întâmplă</summary>

Titlul paginii devine „Titlu modificat”. Browserul a rulat codul JavaScript primit în pagina voastră, ca și cum l-ați fi scris voi.

</details>

Copiați adresa din bara browserului. E un link obișnuit spre site-ul cafenelei. Deschideți-l într-o fereastră privată sau trimiteți-l colegului de alături: oricine îl deschide vede pe **site-ul vostru** un mesaj pe care nu l-ați scris.

Aceasta este o vulnerabilitate **XSS** (*Cross-Site Scripting*), una dintre cele mai frecvente în aplicațiile web. Aici, scriptul doar schimbă un titlu. Dar un script care rulează în pagina voastră poate face orice poate face pagina: poate citi ce scrie vizitatorul în formular, poate trimite date în altă parte sau poate citi cookie-urile site-ului. În [Laboratorul 10](Lab10.2-Cookie-uri) veți vedea de ce cookie-urile contează.

## 3. `htmlspecialchars`

Soluția: înainte de a pune un text în HTML, transformați caracterele care au sens în HTML în **entități**, coduri care se afișează ca acele caractere, dar nu mai sunt interpretate:

| Caracter | Devine |
| -------- | ------ |
| `<` | `&lt;` |
| `>` | `&gt;` |
| `&` | `&amp;` |
| `"` | `&quot;` |
| `'` | `&#039;` |

PHP are o funcție care face asta: `htmlspecialchars`. Numele e lung și se folosește peste tot, așa că adăugați în `parti/functii.php` o funcție cu nume scurt:

```php
// Lab 9: textul venit de la vizitator, făcut sigur pentru HTML
function e($text)
{
    return htmlspecialchars($text);
}
```

`e` vine de la *escape*: „a scăpa”, adică a face caracterele speciale inofensive.

În `meniu.php`:

```php
        <p>Rezultate pentru: <strong><?= e($q) ?></strong>. <a href="meniu.php">Tot meniul</a></p>
```

Repetați căutările de la pașii 1 și 2.

**Predicție:** ce apare acum? Ce vedeți în **Ctrl+U**?

<details>
<summary>Ce se întâmplă</summary>

Pe ecran apare exact textul căutat, cu `<b>` și `<script>` cu tot. În sursă:

```html
<p>Rezultate pentru: <strong>&lt;b&gt;latte&lt;/b&gt;</strong>.
```

Browserul afișează `&lt;` ca `<`, dar nu îl mai tratează ca început de element.

</details>

## 4. În interiorul unui atribut

Ar fi util ca, după căutare, textul să rămână în casetă. Adăugați atributul `value` câmpului de căutare:

```html
<input type="search" id="q" name="q" value="<?= e($q) ?>">
```

**Întrebare:** de ce aici e important ca și ghilimelele `"` să fie transformate? Ce ar putea face cineva care caută `"><h1>Salut</h1>` dacă `value` ar folosi `$q` simplu?

<details>
<summary>Răspuns</summary>

Fără `e()`, `"` din textul căutat ar închide atributul `value`, iar `>` ar închide elementul `input`. Restul textului ar deveni HTML nou în pagină. Cu `e()`, `"` devine `&quot;` și rămâne în interiorul atributului.

</details>

## 5. Regula de afișare

> **Tot ce vine din afara programului vostru se transformă cu `e()` în momentul în care îl puneți în HTML.**

„Din afară” înseamnă `$_GET`, `$_POST` și, cum veți vedea în laboratorul următor, cookie-urile și datele salvate în fișiere sau în baza de date, pentru că și ele au fost scrise, la un moment dat, de un vizitator.

> **Întrebare:** de ce nu ștergem pur și simplu `<` și `>` din tot ce trimite vizitatorul, imediat ce îl primim?

<details>
<summary>Răspuns</summary>

Pentru că uneori sunt date legitime: un mesaj ca „suntem 3 adulți și 2 copii < 5 ani” ar fi stricat. Datele se păstrează așa cum au fost trimise. Se transformă doar în momentul afișării, după locul unde sunt afișate: în HTML cu `e()`, într-o adresă cu `urlencode()`, într-o bază de date altfel (veți vedea la MySQL).

</details>

## Checkpoint

* Ce înseamnă XSS? De ce un link spre site-ul vostru poate fi periculos?
* Ce face `htmlspecialchars`? Ce devine `<`?
* În ce moment aplicați `e()`: când primiți datele sau când le afișați?
* Numiți trei surse de date „din afară”.

**Pasul următor:** [3. Validare pe server](Lab9.3-Validare-pe-server)
