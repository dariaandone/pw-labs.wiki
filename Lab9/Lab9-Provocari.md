# Laborator 9: Provocări opționale

## 1. Mesaj pentru căutarea fără rezultate

Căutați în meniu `pizza`. Apar două tabele goale, doar cu capul de tabel. Faceți ca, atunci când căutarea nu găsește nimic, să apară în locul tabelelor mesajul „Nu avem nimic care să se potrivească. Vedeți tot meniul.”, cu link spre meniul complet. Când doar unul dintre tabele e gol, ascundeți doar tabelul acela.

<details>
<summary>Indiciu</summary>

`count($cafea) === 0` vă spune că tabloul e gol. Puneți fiecare `table` într-un `<?php if (count($cafea) > 0): ?> ... <?php endif; ?>`.

</details>

## 2. Ora, după programul zilei

Formularul acceptă ore între 07:30 și 19:30 în fiecare zi. Dar în weekend cafeneaua e deschisă doar între 9:00 și 18:00. Faceți ca serverul să refuze o rezervare de sâmbătă la 08:00 sau de duminică la 18:30, cu un mesaj clar. Ultima rezervare: cu 30 de minute înainte de închidere.

<details>
<summary>Indiciu</summary>

`date('N', strtotime($data))` întoarce ziua săptămânii pentru data aleasă, nu pentru azi. `strtotime('2026-11-28')` transformă data în momentul respectiv, în secunde, iar al doilea parametru al lui `date` spune pentru ce moment să afișeze.

</details>

## 3. Câmp-capcană pentru roboți

Pe internet, programe automate completează orice formular găsesc, ca să lase reclame. O tehnică simplă împotriva lor e un câmp-capcană (*honeypot*): un câmp pe care oamenii nu îl văd, deci îl lasă gol, dar pe care un robot îl completează, pentru că el completează tot.

Adăugați în formular un câmp `site_web`, ascuns cu CSS. Dacă `rezerva.php` îl primește completat, nu salvează nimic, dar trimite totuși la `multumim.php`, ca robotul să nu-și dea seama.

**Întrebare:** de ce îl ascundeți cu CSS și nu cu `type="hidden"`? Ce trebuie să faceți ca nici cititoarele de ecran să nu-l anunțe?

<details>
<summary>Soluție</summary>

În formular:

```html
<p class="capcana" aria-hidden="true">
    <label for="site_web">Nu completați acest câmp</label>
    <input type="text" id="site_web" name="site_web" tabindex="-1" autocomplete="off">
</p>
```

```css
.capcana {
    position: absolute;
    left: -9999px;
}
```

În `rezerva.php`, după verificarea metodei:

```php
if (($_POST['site_web'] ?? '') !== '') {
    header('Location: multumim.php');
    exit;
}
```

Un robot recunoaște `type="hidden"` și știe să nu-l completeze. Un câmp text obișnuit, mutat în afara ecranului, arată pentru el ca oricare altul. `aria-hidden="true"` îl ascunde de cititoarele de ecran, iar `tabindex="-1"` îl scoate din parcurgerea cu Tab.

</details>

## 4. Păstrarea valorilor în formular

Când datele sunt greșite, vizitatorul trebuie să apese **Înapoi** și să caute singur câmpul greșit. Faceți ca, la erori, să reapară **formularul**, cu valorile deja completate și cu lista de erori deasupra.

**Întrebare:** de ce e obligatoriu `e()` în `value="..."`? Ce s-ar întâmpla cu un nume ca `Ana" autofocus onfocus="alert(1)`?

<details>
<summary>Indiciu</summary>

Mutați formularul din `rezervare.php` într-un fișier `parti/formular-rezervare.php`, pe care îl includeți și din `rezervare.php`, și din `rezerva.php` (la erori). În formular, fiecare câmp primește valoarea anterioară, dacă există:

```php
<input type="text" id="nume" name="nume" required value="<?= e($nume ?? '') ?>">
```

Pentru butoanele radio și listă: `checked` și `selected` doar pe opțiunea aleasă înainte. Pentru căsuță: `checked` dacă `$newsletter === 'da'`.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 10: Pregătire](Lab10.0-Pregatire)
