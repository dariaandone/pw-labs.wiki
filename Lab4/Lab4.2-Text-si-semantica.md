# 2. Text și semantică

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI. Exercițiul de la pasul 3 se face **înainte** de a scrie cod.

**Obiectiv:** transformați un text brut într-o pagină HTML, alegând fiecare element după **rolul** textului, nu după cum arată.

## 1. Textul brut

Deschideți în VS Code fișierul `continut.txt`. Conține tot textul paginii principale a cafenelei, fără nicio formatare.

**Predicție:** ce se întâmplă dacă lipiți tot textul în `<body>`, fără niciun tag?

Încercați: copiați conținutul lui `continut.txt` în `index.html`, sub paragraful existent, salvați și reîmprospătați.

<details>
<summary>Ce se întâmplă</summary>

Tot textul apare ca un singur bloc lung. Rândurile goale și trecerile la rând dispar.

HTML ignoră spațiile multiple și trecerile la rând: pentru browser, zece spații și un Enter sunt tot un singur spațiu. Structura textului (ce e titlu, ce e paragraf, ce e listă) trebuie spusă **explicit**, prin elemente.

</details>

Ștergeți textul lipit. Îl veți adăuga corect la pasul 4.

## 2. Elementele pentru text

| Element | Rol | Exemplu |
| ------- | --- | ------- |
| `<h1>` ... `<h6>` | titluri, de la cel principal la subtitluri tot mai mici | `<h2>Despre noi</h2>` |
| `<p>` | paragraf | `<p>Prăjim cafeaua...</p>` |
| `<ul>` + `<li>` | listă în care ordinea **nu** contează (*unordered list*) | produse, avantaje |
| `<ol>` + `<li>` | listă în care ordinea **contează** (*ordered list*) | pașii unei rețete |
| `<strong>` | text important | `<strong>10% reducere</strong>` |
| `<em>` | accent, ca atunci când apăsați pe un cuvânt când vorbiți | `nu e <em>niciodată</em> prea târziu` |
| `<br>` | trecere la rând în interiorul aceluiași paragraf (rar: adrese, versuri) | |
| `<!-- ... -->` | comentariu, nu apare în pagină | `<!-- de completat -->` |

Listele se scriu așa:

```html
<ul>
    <li>Primul element</li>
    <li>Al doilea element</li>
</ul>
```

## 3. Exercițiu: decideți întâi

Pe o foaie sau într-un comentariu, completați tabelul. **Nu scrieți încă cod.**

| Fragment din `continut.txt` | Element | De ce |
| --------------------------- | ------- | ----- |
| Boabe, cafenea de cartier | | |
| Deschisă din 2019. Cafea prăjită de noi... | | |
| Despre noi | | |
| Prăjim cafeaua în fiecare marți... | | |
| Espresso dublu, 12 lei / Cheesecake... / Limonadă... | | |
| 10% reducere | | |
| Alegem boabele... / Le prăjim... / Le măcinăm... | | |

<details>
<summary>Comparați cu propunerea noastră</summary>

| Fragment | Element | De ce |
| -------- | ------- | ----- |
| Boabe, cafenea de cartier | `h1` | titlul principal al paginii; există unul singur |
| Deschisă din 2019... | `p` | o propoziție de prezentare |
| Despre noi | `h2` | titlul unei secțiuni, subordonat lui `h1` |
| Prăjim cafeaua... | `p` | două paragrafe separate, fiecare cu ideea lui |
| Produsele din oferta zilei | `ul` + `li` | o enumerare; ordinea produselor nu contează |
| 10% reducere | `strong` | informația pe care nu vreți să o rateze cititorul |
| Cei trei pași de preparare | `ol` + `li` | pașii au o ordine: nu puteți măcina înainte să prăjiți |

Dacă ați ales altceva și puteți justifica, e în regulă. Semantica nu e matematică: contează să alegeți **gândindu-vă la rol**.

</details>

## 4. Scrieți pagina

Completați `index.html` cu secțiunile **Despre noi**, **Oferta zilei** și **Cum ne pregătim cafeaua**, folosind alegerile de la pasul 3. Programul și adresa nu intră aici: le veți pune în pagina de contact, în pasul următor.

Salvați și reîmprospătați. Pagina arată simplu, cu aspectul implicit al browserului: fonturi cu serife, titluri negre, liste cu buline. Este intenționat. În Laboratorul 5 ne ocupăm de aspect.

<details>
<summary>Comparați cu varianta noastră, după ce ați terminat</summary>

```html
<body>
    <h1>Boabe, cafenea de cartier</h1>
    <p>Deschisă din 2019. Cafea prăjită de noi, deserturi făcute în casă.</p>

    <h2>Despre noi</h2>
    <p>Prăjim cafeaua <strong>în fiecare marți</strong>, în cantități mici, ca să ajungă la voi proaspătă. Deserturile le face Ioana, în bucătăria din spate, după rețetele bunicii ei.</p>
    <p>La noi puteți lucra liniștiți: avem internet rapid, prize la fiecare masă și o terasă deschisă din aprilie până în octombrie.</p>

    <h2>Oferta zilei</h2>
    <ul>
        <li>Espresso dublu, 12 lei</li>
        <li>Cheesecake cu vișine, 18 lei</li>
        <li>Limonadă cu mentă, 14 lei</li>
    </ul>
    <p>Comandați oricare două și primiți <strong>10% reducere</strong>.</p>

    <h2>Cum ne pregătim cafeaua</h2>
    <ol>
        <li>Alegem boabele de la ferme mici.</li>
        <li>Le prăjim marțea.</li>
        <li>Le măcinăm chiar înainte de preparare.</li>
    </ol>
</body>
```

</details>

## 5. De ce `h2`, și nu un paragraf îngroșat?

Înlocuiți temporar `<h2>Despre noi</h2>` cu:

```html
<p><strong>Despre noi</strong></p>
```

**Predicție:** pentru cine se schimbă ceva?

Pe ecran, diferența e mică: textul e puțin mai mic. Dar pentru:

* **cititoarele de ecran**, folosite de persoanele nevăzătoare, care sar de la un titlu la altul ca să găsească rapid secțiunea dorită: „Despre noi” nu mai e un titlu, deci dispare din această listă;
* **motoarele de căutare și asistenții AI**, care citesc titlurile ca să înțeleagă despre ce e pagina: un paragraf îngroșat nu spune nimic despre structură;
* **voi**, în Laboratorul 5: CSS poate face orice element să arate oricum. Mărimea unui `h2` e doar un stil implicit al browserului.

Alegeți elementul după **ce este** textul, nu după cum vreți să arate. Puneți la loc `<h2>`.

## 6. Ierarhia titlurilor

Titlurile formează un cuprins al paginii:

```text
h1  Boabe, cafenea de cartier
    h2  Despre noi
    h2  Oferta zilei
    h2  Cum ne pregătim cafeaua
```

Două reguli:

* un singur `h1` pe pagină;
* nu săriți niveluri: după `h2` urmează `h3`, nu `h4`.

## 7. Experiment: un `strong` neînchis

În primul paragraf de la „Despre noi”, ștergeți `</strong>`. Salvați.

**Predicție:** unde se termină textul îngroșat?

<details>
<summary>Ce se întâmplă</summary>

Textul îngroșat nu se oprește la sfârșitul paragrafului: tot restul paginii devine îngroșat, inclusiv titlurile și listele. În Inspect vedeți că browserul a închis `strong` la finalul primului paragraf, apoi a deschis câte un `strong` nou în fiecare element care urmează, ca să „continue” ce credea el că ați vrut. Ca în pagina anterioară: browserul repară, nu raportează.

</details>

Puneți la loc `</strong>`.

## Checkpoint

* De ce dispar trecerile la rând din textul lipit direct în `<body>`?
* Când folosiți `ol` și când `ul`?
* De ce nu alegeți `h2` „pentru că e mai mare”?
* Câte `h1` are o pagină?

**Pasul următor:** [3. Mai multe pagini: linkuri și imagini](Lab4/Lab4.3-Linkuri-si-imagini)
