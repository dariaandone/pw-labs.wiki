# 4. Cu AI: de la descriere la layout

> [!NOTE]
> **Cu AI.** Pe această pagină **voi** descrieți ce vreți, AI-ul scrie codul, iar voi verificați dacă rezultatul seamănă cu modelul.

**Obiectiv:** descrieți precis în cuvinte o așezare în pagină, evaluați codul primit pe ecrane de lățimi diferite și reparați singuri ce nu se potrivește.

Când lucrați cu un AI, partea grea nu mai e să scrieți CSS, ci să spuneți **exact** ce vreți și să vă dați seama dacă ați primit asta.

## Contextul pentru AI

Când întrebați un asistent AI ceva despre acest laborator, lipiți întâi textul de mai jos. Fără el, AI-ul nu știe în ce mediu lucrați și vă poate da comenzi care nu merg la voi, de exemplu `systemctl`.

```text
Lucrez la un laborator de tehnologii web. Mediul meu:
- un container Docker cu Ubuntu 24.04, la care mă conectez prin SSH;
- containerul nu rulează systemd: serviciile se gestionează cu
  "sudo service nginx start|reload|restart", nu cu systemctl;
- serverul web este Nginx și servește folderul ~/site
  (index.html, meniu.html, contact.html, css/stil.css, imagini/);
- deschid site-ul din browserul de pe laptop, la http://IP:PORT_SITE;
- folosesc doar HTML și CSS simplu: fără Bootstrap, Tailwind sau JavaScript.
Azi așez elementele în pagină cu Flexbox și Grid și fac site-ul să arate bine pe telefon.
Sunt începător: explică-mi de ce, nu doar ce să scriu,
și nu-mi rescrie fișierele întregi.
```

## 1. Modelul

Cafeneaua organizează evenimente și vrea o secțiune nouă pe pagina principală, înainte de galerie. Iată cum trebuie să arate.

**Pe desktop (peste 600 de pixeli):**

```text
Evenimente
┌──────────────────────┐ ┌──────────────────────┐ ┌──────────────────────┐
│ ┌──────┐             │ │ ┌──────┐             │ │ ┌──────┐             │
│ │ 7 NOV│             │ │ │14 NOV│             │ │ │21 NOV│             │
│ └──────┘             │ │ └──────┘             │ │ └──────┘             │
│ Seară de jocuri      │ │ Degustare de cafea   │ │ Concert acustic      │
│ Jocuri de societate, │ │ Trei cafele din      │ │ Chitară și voce, pe  │
│ de la ora 18.        │ │ Etiopia, Kenya și    │ │ terasă acoperită.    │
│                      │ │ Columbia.            │ │                      │
└──────────────────────┘ └──────────────────────┘ └──────────────────────┘
```

**Pe telefon (până la 600 de pixeli):**

```text
Evenimente
┌──────────────────────┐
│ ┌──────┐             │
│ │ 7 NOV│             │
│ └──────┘             │
│ Seară de jocuri      │
│ Jocuri de societate, │
│ de la ora 18.        │
└──────────────────────┘
┌──────────────────────┐
│ ┌──────┐             │
│ │14 NOV│  ...        │
```

Detalii: data e într-o etichetă cu fundal maro închis și text deschis; cardurile au aceleași chenare și colțuri rotunjite ca oferta zilei; toate cele trei carduri au aceeași înălțime pe desktop.

## 2. Scrieți voi cererea

Nu trimiteți desenul de mai sus. Scrieți **în cuvinte** ce vreți: ce elemente are secțiunea, cum se așază pe desktop, cum pe telefon, ce stil are data. Includeți:

* **Contextul pentru AI** de mai sus;
* conținutul actual al lui `stil.css`, ca AI-ul să refolosească aceleași culori și să nu strice regulile existente;
* cererea explicită: doar HTML-ul secțiunii și regulile CSS noi, fără să modifice altceva.

Păstrați textul cererii: vă trebuie la pasul 5.

## 3. Integrați și testați

Adăugați HTML-ul primit în `index.html`, înainte de secțiunea galeriei, și regulile CSS noi în `stil.css`. Verificați apoi la trei lățimi, în modul telefon din DevTools:

| Lățime | Ce ar trebui să vedeți | Ce vedeți |
| ------ | ---------------------- | --------- |
| 1200 px | trei carduri pe un rând, de aceeași înălțime | |
| 700 px | trei carduri pe un rând (sau o variantă rezonabilă) | |
| 375 px | un card pe rând | |

Verificați și HTML-ul:

* secțiunea are un `id` și un titlu `h2`?
* datele sunt marcate cu un element potrivit? (căutați pe MDN elementul `time`)
* evenimentele sunt o listă sau `article`-uri, ori doar `div`-uri?

## 4. Alte părți ale paginii au rămas neatinse?

AI-ul adaugă des reguli generale care modifică tot site-ul. Căutați în codul primit:

* selectori fără clasă sau `id`, ca `section`, `h2`, `p`, `*`;
* reguli pentru `body` sau `main`;
* `!important`.

Parcurgeți toate cele trei pagini și verificați că arată ca înainte.

## 5. Reparați și reflectați

Reparați **singuri**, fără AI, ce nu se potrivește cu modelul. Apoi completați:

| Diferență față de model | Din vina cui? Cererea mea era neclară / AI-ul a greșit |
| ----------------------- | ------------------------------------------------------ |
| | |
| | |

Rescrieți cererea de la pasul 2 astfel încât să evite diferențele cauzate de neclarități. Nu trebuie să o mai trimiteți. Scopul e să vedeți ce informații lipseau.

## Checkpoint

* Ce informații ați uitat să-i dați AI-ului prima dată?
* Ce reguli CSS primite de la AI ar fi putut strica alte părți ale site-ului?
* La ce lățimi ați testat? De ce nu e suficientă una singură?

**Pasul următor:** [Provocări opționale](Lab6-Provocari)

**Laboratorul următor:** [Laborator 7: Pregătire](Lab7.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
