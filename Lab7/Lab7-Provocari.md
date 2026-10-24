# Laborator 7: Provocări opționale

> [!TIP]
> Pentru fiecare provocare: formulați o predicție, faceți modificarea, verificați rezultatul în browser și în jurnalul Nginx. Puteți folosi un AI pentru explicații, dar codul îl scrieți voi.

## 1. Căutare în meniu

Adăugați în `meniu.html`, deasupra tabelelor, un formular de căutare cu un singur câmp și un buton **Caută**. Formularul trimite datele la `meniu.html`.

Alegeți metoda potrivită și justificați alegerea. Căutați `latte`, apoi copiați adresa rezultată și deschideți-o într-o filă nouă.

**Întrebare:** căutarea nu filtrează nimic, pentru că un server static nu poate face asta. Ce ar trebui să existe pe server ca să funcționeze?

<details>
<summary>Soluție</summary>

```html
<form action="meniu.html" method="get" role="search">
    <label for="q">Caută în meniu</label>
    <input type="search" id="q" name="q">
    <button type="submit">Caută</button>
</form>
```

GET e potrivit: căutarea nu schimbă nimic, iar adresa `meniu.html?q=latte` poate fi salvată sau trimisă cuiva. Pe server ar trebui un program care citește `q`, caută în lista de produse (dintr-o bază de date) și generează pagina cu rezultatele: PHP și MySQL.

</details>

## 2. Completare automată

Browserele pot completa automat numele, telefonul și e-mailul, dar doar dacă știu ce reprezintă fiecare câmp. Faceți ca browserul să propună datele salvate ale vizitatorului în formularul de rezervare.

<details>
<summary>Soluție</summary>

Atributul `autocomplete`, cu valori standard:

```html
<input type="text" id="nume" name="nume" required autocomplete="name">
<input type="tel" id="telefon" name="telefon" required autocomplete="tel">
<input type="email" id="email" name="email" autocomplete="email">
```

</details>

## 3. Sugestii, dar cu libertate

La câmpul **Ocazie**, vizitatorul poate alege doar din trei variante. Transformați-l într-un câmp text în care vizitatorul vede sugestii (aniversare, întâlnire de afaceri, cerere în căsătorie), dar poate scrie și altceva.

<details>
<summary>Soluție</summary>

```html
<label for="ocazie">Ocazie</label>
<input type="text" id="ocazie" name="ocazie" list="ocazii">
<datalist id="ocazii">
    <option value="Aniversare">
    <option value="Întâlnire de afaceri">
    <option value="Cerere în căsătorie">
</datalist>
```

`datalist` oferă sugestii, fără să limiteze valoarea. Atributul `list` al câmpului trebuie să fie egal cu `id`-ul listei.

</details>

**Înapoi la:** [Pagina principală](Home)
