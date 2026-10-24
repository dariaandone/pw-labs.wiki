# Lucrul cu AI

Asistenții AI (ChatGPT, Claude, Gemini, Copilot și alții) scriu foarte bine HTML și CSS. Îi veți folosi oricum, la laborator, acasă și mai târziu la muncă. Scopul acestei pagini nu e să vă interzică AI-ul, ci să vă arate cum să-l folosiți astfel încât **să învățați voi**, nu doar el.

## De ce avem reguli

Gândiți-vă la calculatorul de buzunar. E util la matematică doar după ce știți să faceți singuri o înmulțire, altfel nu vă dați seama când ați apăsat greșit o tastă și rezultatul e absurd.

La fel cu AI-ul. Dacă nu știți să scrieți și să citiți singuri o pagină simplă, nu vă dați seama când AI-ul greșește. Și greșește des, cu foarte multă siguranță.

Mai e un motiv practic: la verificarea din laborator și la teme veți modifica **pe loc** codul vostru. Codul pe care nu-l înțelegeți nu îl puteți modifica.

## Regulile, pe scurt

| Situația                                         | AI?  | Ce înseamnă                                                                                   |
| ------------------------------------------------ | ---- | --------------------------------------------------------------------------------------------- |
| Paginile marcate **Lucru manual**                | Nu   | Scrieți codul de mână. Aveți voie să citiți wiki-ul și documentația [MDN](https://developer.mozilla.org/), să întrebați colegii și profesorul. |
| Paginile **Cu AI** (ultima pagină a fiecărui laborator) | Da   | AI-ul face parte din exercițiu. Voi îi verificați munca.                                     |
| Provocările opționale                            | Da   | Pentru explicații și indicii. Codul îl scrieți voi.                                           |
| Temele                                           | Da   | Cu declarare, în secțiunea „Cum am folosit AI” din raport.                                     |
| Verificarea din laborator și testul grilă        | Nu   | Lucrați singuri.                                                                              |

> [!IMPORTANT]
> **De ce primele pagini sunt manuale.** Când scrieți `<h1>` de zece ori cu mâna voastră, vă rămâne în minte. Când îl citiți o dată într-un răspuns generat, nu. Partea manuală e scurtă și de bază; după ea, AI-ul devine un instrument, nu o cârjă.

## Regula predicției

Înainte să întrebați AI-ul, scrieți ce credeți voi: pe hârtie, într-un comentariu sau măcar în minte.

```html
<!-- Predicția mea: titlul nu se colorează pentru că... -->
```

Apoi comparați cu răspunsul primit. Când aveați dreptate, ați câștigat încredere. Când nu, ați aflat exact ce nu înțelegeați. În ambele cazuri ați învățat mai mult decât dacă ați fi copiat direct răspunsul.

## Cum întrebați bine

AI-ul nu vede ecranul vostru și nu știe în ce mediu lucrați. Un răspuns bun cere o întrebare completă:

```text
[Lipiți aici „Contextul pentru AI” din pagina de Pregătire a laboratorului]

Ce încerc să fac: ...
Codul meu: (doar fișierul sau fragmentul relevant)
Ce mă așteptam să văd: ...
Ce văd de fapt: ...
Ce am încercat deja: ...

Explică-mi de ce se întâmplă, nu-mi da doar codul corectat.
```

**Întrebare slabă:**

```text
de ce nu merge css-ul
```

**Întrebare bună:**

```text
Am în stil.css regula `.important { color: red; }`, iar în index.html
paragraful `<p class="important">` din secțiunea `<section id="despre">`.
Mă așteptam ca textul să fie roșu, dar e gri. Am verificat că fișierul
CSS se încarcă: celelalte reguli se aplică. Ce ar putea câștiga în fața
regulii mele? Explică-mi, nu rescrie fișierul.
```

## Verificați orice răspuns

| AI-ul spune                                  | Cum verificați                                                                                     |
| -------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| „Adaugă regula CSS...”                       | DevTools → **Styles**: regula apare? E tăiată cu o linie? De cine?                                 |
| „Codul HTML e corect”                        | DevTools → **Elements**, comparat cu sursa paginii (Ctrl+U); validatorul [validator.w3.org](https://validator.w3.org/#validate_by_input) |
| „Serverul răspunde cu...”                    | `curl -I http://localhost/CALE`                                                                    |
| „Rulează comanda...”                         | Citiți ce face comanda **înainte** să o rulați. În container nu există `systemctl`.                |
| „Pagina arată bine pe telefon”               | DevTools → modul telefon (Ctrl+Shift+M), la 375 px lățime                                           |

## Semnale de alarmă

Opriți-vă și gândiți-vă de două ori când răspunsul conține:

* `systemctl`: în container serviciile se gestionează cu `service`;
* Bootstrap, Tailwind, React sau alte biblioteci, când voi lucrați cu HTML și CSS simplu;
* JavaScript, când exercițiul e de HTML sau CSS;
* `!important` peste tot: ascunde problema, nu o rezolvă;
* `style="..."` pe fiecare element, în loc de reguli în `stil.css`;
* `<div>` pentru tot, acolo unde există elemente cu sens (`header`, `nav`, `main`, `section`, `footer`);
* conținut pe care nu i l-ați dat: prețuri, adrese, recenzii sau date inventate;
* toate fișierele rescrise de la zero, când ați cerut o mică modificare.

## Ce nu trimiteți unui AI

Nu lipiți niciodată parole, chei, date personale ale voastre sau ale colegilor. Ce scrieți într-un chat cu un AI poate fi păstrat de firma care îl operează.

## La teme: secțiunea „Cum am folosit AI”

Raportul fiecărei teme are o secțiune scurtă, obligatorie:

| Ce am întrebat (pe scurt) | Ce am păstrat din răspuns | Ce am schimbat și de ce |
| ------------------------- | ------------------------- | ----------------------- |
|                           |                           |                         |

Dacă nu ați folosit AI, scrieți asta. Folosirea AI-ului nu scade nota. Codul pe care nu îl puteți explica la verificare, da.

## Verificarea din laborator

Pentru fiecare temă, la laborator, deschideți proiectul vostru și faceți pe loc o mică modificare cerută de profesor, de exemplu „adăugați o pagină în meniu” sau „afișați galeria pe două coloane”. Durează câteva minute. Dacă ați înțeles codul vostru, e ușor.

**Înapoi la:** [Pagina principală](Home)
