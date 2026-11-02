# 4. Structura semantică și tabele

**Obiectiv:** împărțiți paginile în zone cu sens (antet, navigare, conținut, subsol) și afișați meniul cafenelei într-un tabel.

## 1. Zonele unei pagini

Aproape orice site are aceleași zone: un antet cu logo și meniu, conținutul principal și un subsol. HTML are câte un element pentru fiecare:

| Element | Ce conține |
| ------- | ---------- |
| `<header>` | antetul: logo, numele site-ului, de obicei navigarea |
| `<nav>` | linkurile principale de navigare |
| `<main>` | conținutul principal al paginii; unul singur pe pagină |
| `<section>` | o secțiune tematică, de obicei cu propriul titlu |
| `<article>` | un conținut care are sens și singur: o știre, o recenzie |
| `<aside>` | informații alăturate, secundare |
| `<footer>` | subsolul: adresă, program, drepturi de autor |
| `<div>` | o cutie **fără niciun sens**, folosită doar pentru aranjare |

Iată aceeași pagină scrisă în două feluri:

```html
<!-- Varianta A -->
<div class="sus">
    <div class="meniu">...</div>
</div>
<div class="continut">...</div>
<div class="jos">...</div>

<!-- Varianta B -->
<header>
    <nav>...</nav>
</header>
<main>...</main>
<footer>...</footer>
```

> **Întrebare:** în care dintre variante își dă seama un program (un cititor de ecran, un motor de căutare, un AI) unde e meniul? Ce trebuie să ghicească în cealaltă?

## 2. Aplicați pe pagina principală

Modificați `index.html` astfel:

1. Puneți logo-ul și lista de navigare într-un `header`, iar lista, în plus, într-un `nav`.
2. Puneți tot conținutul principal, de la `h1` până la galerie, într-un `main`.
3. Puneți fiecare secțiune (cu `h2`-ul ei) într-un `section`, cu un atribut `id`: `despre`, `oferta`, `preparare`, `galerie`.
4. Adăugați la final un `footer` cu adresa și programul, pe un singur rând.

Structura trebuie să arate așa:

```text
body
├── header
│   ├── img (logo)
│   └── nav
│       └── ul
├── main
│   ├── h1
│   ├── p
│   ├── section#despre
│   ├── section#oferta
│   ├── section#preparare
│   └── section#galerie
└── footer
```

`#despre` înseamnă „elementul cu `id="despre"`”. Un `id` trebuie să fie **unic** în pagină. Îl veți folosi în CSS și în linkuri: `index.html#oferta` duce direct la secțiunea ofertei.

**Predicție:** ce se schimbă în browser după toate aceste modificări?

Salvați și reîmprospătați.

<details>
<summary>Ce se întâmplă</summary>

Aproape nimic. Elementele semantice nu au aspect special. Ele spun **ce este** fiecare zonă, nu cum arată. Diferența o simt cititoarele de ecran (care pot sări direct la `main` sau la `nav`), modul de citire din browser, motoarele de căutare și, din laboratorul următor, voi, când veți scrie CSS.

</details>

Faceți la fel în `contact.html` și `meniu.html`: același `header`, același `footer`, iar conținutul paginii în `main`.

> **Întrebare:** antetul și subsolul sunt identice pe toate paginile, iar voi le-ați copiat de trei ori. Ce se întâmplă când cafeneaua își schimbă programul?

Vom rezolva această problemă în laboratorul de PHP, unde antetul și subsolul vor fi scrise o singură dată.

## 3. Tabele

Deschideți `meniu.txt`. Prețurile sunt organizate pe rânduri (produse) și coloane (mărimi). Pentru date de acest fel se folosește un tabel:

```html
<table>
    <caption>Cafea</caption>
    <thead>
        <tr>
            <th>Produs</th>
            <th>Mic</th>
            <th>Mare</th>
        </tr>
    </thead>
    <tbody>
        <tr>
            <td>Espresso</td>
            <td>9 lei</td>
            <td>12 lei</td>
        </tr>
    </tbody>
</table>
```

| Element | Rol |
| ------- | --- |
| `<table>` | tabelul |
| `<caption>` | titlul tabelului |
| `<thead>`, `<tbody>` | capul de tabel și corpul lui |
| `<tr>` | un rând (*table row*) |
| `<th>` | o celulă de antet: spune ce conține coloana |
| `<td>` | o celulă cu date (*table data*) |

În `meniu.html`, sub `h1`:

1. Scrieți tabelul **Cafea**, cu toate cele patru produse. Flat white nu are mărimea mare: puneți `-` în celulă.
2. Scrieți singuri tabelul **Deserturi**, cu două coloane: Produs și Porție.
3. Adăugați sub tabele paragraful cu TVA-ul.

**Predicție:** tabelul va avea linii între celule?

<details>
<summary>Ce se întâmplă</summary>

Nu. Implicit, tabelul nu are chenare: datele sunt doar aliniate pe rânduri și coloane. Liniile, culorile și spațierea le adăugați cu CSS, în Laboratorul 5.

</details>

## 4. Când nu folosiți un tabel

Pe vremuri, site-urile întregi erau așezate în pagină cu tabele: logo-ul într-o celulă, meniul în alta. Nu faceți asta. Un tabel înseamnă **date tabelare**: rânduri și coloane care au sens împreună, ca un orar sau o listă de prețuri. Pentru așezarea în pagină există CSS, în Laboratorul 6.

## Checkpoint

* Ce diferență este între `section` și `div`?
* De ce un `id` trebuie să fie unic?
* Ce se schimbă vizual când adăugați `header`, `main`, `footer`? Pentru cine contează?
* Când folosiți `th` și când `td`?

Acum aveți un site cu trei pagini legate între ele, corect structurat, dar fără stil. Laboratorul 5 pornește exact de aici.

**Pasul următor:** [Provocări opționale](Lab4-Provocari)

**Laboratorul următor:** [Laborator 5: Pregătire](Lab5.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
