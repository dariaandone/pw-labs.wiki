# Laborator 8: Provocări opționale

## 1. Oferta zilei, diferită pe zile

Pe pagina principală, **Oferta zilei** e aceeași în fiecare zi. Faceți ca fiecare zi a săptămânii să aibă oferta ei: luni o ofertă, marți alta și așa mai departe. Testați fără să așteptați până mâine.

<details>
<summary>Soluție</summary>

Un tablou cu cheile 1-7, ca valorile întoarse de `date('N')`:

```php
<?php
$oferte = [
    1 => 'Espresso dublu',
    2 => 'Cafea proaspăt prăjită, la 250 g',
    3 => 'Cheesecake cu vișine',
    4 => 'Latte cu sirop de arțar',
    5 => 'Limonadă cu mentă',
    6 => 'Brioșă cu afine',
    7 => 'Tartă cu lămâie',
];
$azi = date('N');
?>
<p>Azi: <strong><?= $oferte[$azi] ?></strong></p>
```

Pentru test, înlocuiți temporar `date('N')` cu un număr.

</details>

## 2. Blocarea accesului la folderul `parti`

Deschideți direct `http://IP:PORT_SITE/parti/antet.php`. Ce vedeți? Ce apare în jurnalul de erori?

Faceți ca Nginx să răspundă cu `403` la orice adresă din `/parti/`, **fără** să se strice paginile care includ aceste fișiere.

**Întrebare:** de ce `require 'parti/antet.php'` funcționează în continuare?

<details>
<summary>Soluție</summary>

Accesată direct, `antet.php` rulează singură: `$titlu` și `$pagina` nu există, deci în jurnal apar avertismente `Undefined variable`, iar pagina e o bucată de HTML fără sfârșit.

Prima idee e, de obicei, aceasta:

```nginx
location /parti/ {
    deny all;
}
```

Încercați-o: `/parti/antet.php` răspunde tot cu `200`. Nginx alege întâi cel mai lung prefix potrivit (`/parti/`), dar apoi verifică și blocurile cu `~` (expresii regulate). Dacă unul se potrivește, cum e `\.php$`, câștigă acela.

Varianta corectă, în `/etc/nginx/sites-available/default`, în blocul `server`:

```nginx
location ^~ /parti/ {
    deny all;
}
```

`^~` îi spune lui Nginx: „dacă se potrivește acest prefix, nu mai verifica expresiile regulate”. Apoi `sudo nginx -t` și `sudo service nginx reload`.

`require` nu trece prin Nginx. PHP citește fișierul **direct de pe disc**. Regula din Nginx oprește doar cererile venite din browser.

</details>

## 3. Minutele rămase până la închidere

Când mai e mai puțin de o oră până la închidere, sub „Acum suntem deschiși” afișați: „Închidem în 25 de minute”.

<details>
<summary>Indiciu</summary>

`time()` întoarce momentul curent ca număr de secunde. `strtotime('20:00')` întoarce momentul de azi, ora 20:00, tot în secunde. Diferența, împărțită la 60 și rotunjită cu `floor()`, dă minutele rămase. Nu uitați că sâmbăta și duminica închideți la 18:00.

</details>

## 4. Pagină 404 proprie

Deschideți `http://IP:PORT_SITE/nu-exista`. Pagina `404` e cea simplă, a lui Nginx. Faceți o pagină `404.php` cu antetul și subsolul site-ului, cu un mesaj prietenos și un link spre meniu, și configurați Nginx să o folosească.

Verificați cu `curl -I` că răspunsul are în continuare codul `404`, nu `200`.

<details>
<summary>Soluție</summary>

`404.php`:

```php
<?php
require 'parti/functii.php';
$titlu = 'Pagina nu există | Boabe';
$pagina = '';
require 'parti/antet.php';
?>
    <main>
        <h1>Pagina nu există</h1>
        <p>Poate căutați <a href="/meniu.php">meniul</a>?</p>
    </main>

<?php require 'parti/subsol.php'; ?>
```

În Nginx, în blocul `server`:

```nginx
error_page 404 /404.php;
```

Nginx păstrează codul `404` și trimite conținutul paginii voastre.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 9: Pregătire](Lab9.0-Pregatire)
