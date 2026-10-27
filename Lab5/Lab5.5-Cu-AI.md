# 5. Cu AI: regula care nu se aplică

> [!NOTE]
> **Cu AI.** Pe această pagină folosiți un asistent AI. Rolul vostru este să verificați dacă explicația lui este și cea adevărată.

**Obiectiv:** vedeți cum depinde calitatea unui răspuns de contextul pe care îl dați AI-ului și verificați orice explicație cu DevTools.

## Contextul pentru AI

Când întrebați un asistent AI ceva despre acest laborator, lipiți întâi textul de mai jos. Fără el, AI-ul nu știe în ce mediu lucrați și vă poate da comenzi care nu merg la voi, de exemplu `systemctl`.

```text
Lucrez la un laborator de tehnologii web. Mediul meu:
- un container Docker cu Ubuntu 24.04, la care mă conectez prin SSH;
- containerul nu rulează systemd: serviciile se gestionează cu
  "sudo service nginx start|reload|restart", nu cu systemctl;
- serverul web este Nginx și servește folderul ~/site
  (index.html, meniu.html, contact.html, imagini/ (CSS-ul îl creez în css/stil.css));
- deschid site-ul din browserul de pe laptop, la http://IP:PORT_SITE;
- folosesc doar HTML și CSS simplu: fără Bootstrap, Tailwind sau JavaScript.
Azi adaug CSS site-ului: culori, fonturi, selectori, box model.
Sunt începător: explică-mi de ce, nu doar ce să scriu,
și nu-mi rescrie fișierele întregi.
```

## 1. Două reguli care nu funcționează

Proprietarul cafenelei vrea două lucruri:

* fundal crem pentru secțiunea ofertei zilei;
* textul despre internet și prize, din „Despre noi”, scris cu roșu, ca să-l observe cei care vin să lucreze.

Un coleg a scris deja codul. Adăugați-l **la finalul** lui `stil.css`:

```css
/* Cererile proprietarului */

.oferta {
    background-color: #fff3e0;
}

#despre p {
    color: #555555;
}

.important {
    color: red;
}
```

Și, în `index.html`, al doilea paragraf din secțiunea `despre` primește clasa:

```html
<p class="important">La noi puteți lucra liniștiți: ...</p>
```

Salvați și reîmprospătați (cu Ctrl+F5, dacă ați păstrat cache-ul de la pagina anterioară). Niciuna dintre cele două cereri nu se vede în pagină.

**Predicție, fără AI:** de ce nu se aplică fiecare dintre cele două reguli? Scrieți răspunsul înainte să mergeți mai departe.

## 2. Prima întrebare: fără context

Întrebați AI-ul, **exact** așa, fără nimic altceva:

```text
De ce nu funcționează regula mea CSS .important { color: red; }?
```

Notați ce cauze propune. Câte sunt? Este printre ele cauza adevărată?

## 3. A doua întrebare: cu context

Începeți o conversație nouă. Trimiteți:

1. **Contextul pentru AI** de mai sus;
2. tot conținutul lui `stil.css`;
3. secțiunea `<section id="despre">` din `index.html`;
4. întrebarea, scrisă în care spuneți: ce ați vrut, ce vedeți, ce ați verificat deja.

Puneți aceeași întrebare și pentru fundalul ofertei.

Comparați răspunsurile cu cele de la pasul 2.

## 4. Verificați cu DevTools

Explicația AI-ului e doar o ipoteză. Verificați-o:

1. Inspect pe paragraful care trebuia să fie roșu. În **Styles**, găsiți regula `.important`. Apare? Este tăiată? Ce regulă o bate?
2. Inspect pe secțiunea ofertei. Apare regula `.oferta` în **Styles**? Dacă nu apare deloc, ce înseamnă asta?

| Regula | Ce a spus AI-ul fără context | Ce a spus cu context | Ce arată DevTools |
| ------ | ---------------------------- | -------------------- | ----------------- |
| `.important` | | | |
| `.oferta` | | | |

<details>
<summary>Cauzele adevărate</summary>

* **`.important`** se potrivește paragrafului, dar pierde: `#despre p` are un `id`, deci e mai specifică decât o clasă. În **Styles**, `color: red` apare tăiată.
* **`.oferta`** nu se potrivește niciunui element: secțiunea are `id="oferta"`, nu `class="oferta"`. Regula nici nu apare în **Styles** pentru acel element. Selectorul corect este `#oferta`.

Observați diferența: o regulă **tăiată** se potrivește, dar pierde. O regulă **care lipsește** nu se potrivește deloc.

</details>

## 5. Reparați, fără `!important`

Dacă AI-ul v-a propus `color: red !important;`, nu-l folosiți. Reparați corect:

* pentru `.important`, scrieți un selector cel puțin la fel de specific ca `#despre p`, de exemplu `#despre .important`;
* pentru fundal, folosiți selectorul cu `id`.

Verificați rezultatul în browser și în **Styles**.

## 6. Faceți curat

Ștergeți din `stil.css` regulile de pe această pagină și clasa `important` din HTML. Cererile proprietarului au fost doar un exercițiu.

## Checkpoint

* Cât de util a fost primul răspuns, fără context? De ce?
* Care e diferența, în DevTools, între o regulă tăiată și o regulă care lipsește?
* De ce `!important` nu e o reparație bună?

**Pasul următor:** [Provocări opționale](Lab5-Provocari)

**Laboratorul următor:** [Laborator 6: Pregătire](Lab6.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
