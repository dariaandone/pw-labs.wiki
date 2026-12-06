# Laborator 10: Provocări opționale

## 1. Ordonarea după dată și oră

Rezervările apar în panou în ordinea în care au fost făcute, nu în ordinea în care vin clienții. Ordonați-le după dată, apoi după oră.

<details>
<summary>Soluție</summary>

`usort` ordonează un tablou după o funcție care compară două elemente. `strcmp` compară două texte și întoarce un număr negativ, zero sau pozitiv:

```php
usort($rezervari, function ($a, $b) {
    return strcmp($a[1] . ' ' . $a[2], $b[1] . ' ' . $b[2]);
});
```

`'2026-11-28 09:00'` se compară corect ca text, din același motiv ca orele și datele de până acum.

</details>

## 2. Limitarea încercărilor de autentificare

Pe pagina de autentificare, oricine poate încerca mii de parole. Limitați încercările: după 5 parole greșite, afișați „Prea multe încercări. Reveniți mai târziu.” și nu mai verificați parola.

Faceți întâi varianta cu un contor în `$_SESSION`. Apoi testați-o cu `curl`, care nu trimite cookie-ul de sesiune dacă nu îi cereți.

**Întrebare:** de ce un contor în sesiune nu oprește un atacator? Ce ați folosit în [Lab 3.4](Lab3.4-Limitarea-cererilor) care ar funcționa mai bine?

<details>
<summary>Răspuns</summary>

Sesiunea e legată de cookie. Un atacator care nu trimite cookie-ul primește la fiecare încercare o sesiune nouă, cu contorul la zero. Limitarea trebuie făcută după ceva ce atacatorul nu controlează la fel de ușor, de exemplu adresa IP. Exact asta face `limit_req` din Nginx, aplicat doar pe `/admin/login.php`.

</details>

## 3. Anularea unei rezervări

Adăugați în panou, pe fiecare rând, un buton **Anulează**. Butonul trimite cu POST la `admin/anuleaza.php` poziția rândului în fișier. Programul citește toate rezervările, le scrie la loc fără cea anulată și se întoarce la panou.

**Întrebări:**

* De ce POST și nu un link simplu (GET)?
* `anuleaza.php` trebuie să includă `doar-admin.php`? Ce s-ar întâmpla fără el?
* Ce se întâmplă dacă, între momentul în care ați deschis panoul și momentul în care apăsați **Anulează**, un client a făcut o rezervare nouă? Dar dacă rezervările sunt ordonate (provocarea 1)?

<details>
<summary>Indiciu</summary>

Scrieți rezervările rămase într-un fișier temporar, apoi înlocuiți fișierul vechi cu `rename($temporar, FISIER_REZERVARI)`. `rename` e instantaneu: nimeni nu poate citi un fișier scris pe jumătate. Pentru ultima întrebare: poziția unui rând se schimbă dacă se schimbă ordinea. Ce ar identifica o rezervare mai sigur decât poziția ei?

</details>

## 4. Descărcarea rezervărilor

Adăugați în panou un link **Descarcă CSV**, care descarcă fișierul cu rezervări, dar **doar** pentru administratorul autentificat.

**Întrebare:** fișierul e în `~/date`, unde Nginx nu poate ajunge. Cum ajunge totuși în browser?

<details>
<summary>Soluție</summary>

`admin/descarca.php`:

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

header('Content-Type: text/csv; charset=UTF-8');
header('Content-Disposition: attachment; filename="rezervari.csv"');
readfile(FISIER_REZERVARI);
```

Nu Nginx trimite fișierul, ci programul PHP, după ce a verificat sesiunea. `Content-Disposition: attachment` îi cere browserului să-l salveze, nu să-l afișeze.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 11: Pregătire](Lab11.0-Pregatire)
