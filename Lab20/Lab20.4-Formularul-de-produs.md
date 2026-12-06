# 4. Formularul de produs

**Obiectiv:** folosiți aceeași funcție de validare pentru formularul de produs din panou, astfel încât mesajele din JavaScript și cele de la server să apară în același loc.

## 1. Un singur loc pentru fiecare eroare

În [Lab 17.2](Lab17.2-Adaugarea), mesajele serverului apăreau sub câmpuri doar dacă existau:

```php
<?php if (isset($erori['nume'])): ?>
                <span class="eroare-camp"><?= e($erori['nume']) ?></span>
<?php endif; ?>
```

JavaScript-ul are nevoie ca locul să existe mereu, cu un `id`. În `parti/formular-produs.php`, înlocuiți fiecare astfel de bloc cu un singur rând:

```php
                <span class="eroare-camp" id="eroare-nume"><?= e($erori['nume'] ?? '') ?></span>
```

La fel pentru `descriere`, `pret`, `pret_mare` și `categorie_id`. Fără eroare, locul e gol și nu se vede (`.eroare-camp:empty`, din pagina 2).

Adăugați și:

* `id="formular-produs"` la `<form method="post">`;
* `aria-describedby="eroare-..."` la fiecare câmp, ca la rezervare. De exemplu:

```html
                <input type="text" id="pret" name="pret" required inputmode="decimal" aria-describedby="eroare-pret"
                       value="<?= e($produs['pret']) ?>">
```

## 2. Regulile produsului

În `site.js`, regulile din `verificaProdus()`, scrise în JavaScript:

```js
// Lab 20: regulile formularului de produs din panou, aceleași ca în verificaProdus()
const formularProdus = document.querySelector('#formular-produs');
if (formularProdus) {
    const regulaPret = /^[0-9]{1,4}([.,][0-9]{1,2})?$/;

    activeazaValidarea(formularProdus, {
        nume: function (valoare) {
            const nume = valoare.trim();
            return nume === '' || nume.length > 100 ? 'Scrieți numele (cel mult 100 de caractere).' : '';
        },
        pret: function (valoare) {
            const pret = valoare.trim();
            if (!regulaPret.test(pret) || Number(pret.replace(',', '.')) <= 0) {
                return 'Scrieți un preț mai mare decât 0, de exemplu 12 sau 12,50.';
            }
            return '';
        },
        pret_mare: function (valoare) {
            const pret = valoare.trim();
            return pret === '' || regulaPret.test(pret) ? '' : 'Prețul porției mari trebuie să fie un număr, de exemplu 15 sau 15,50. Lăsați gol dacă nu există.';
        },
        categorie_id: function (valoare) {
            return valoare === '' ? 'Alegeți o categorie din listă.' : '';
        },
    });
}
```

`[.,]`: prețul poate avea punct sau virgulă. În PHP, virgula era înlocuită întâi cu punct. Aici, expresia le acceptă direct pe amândouă, iar `replace(',', '.')` o schimbă doar pentru `Number`.

Funcția `activeazaValidarea` nu s-a schimbat deloc: o scrieți o dată și o folosiți pentru orice formular. La fel ați făcut cu `verificaProdus()` în PHP.

Deschideți **Produse → Adaugă un produs**. Încercați un preț `abc`, apoi **Tab**. Trimiteți formularul gol.

## 3. Experiment: validarea serverului

Validarea din JavaScript nu înlocuiește validarea pe server. Verificați că aceasta din urmă funcționează încă, exact cum cere Tema 2 la cerința P1:

1. Deschideți pagina **Adaugă un produs**.
2. DevTools → **Ctrl+Shift+P** → `Disable JavaScript` → **Enter**.
3. În **Elements**, adăugați atributul `novalidate` la `<form>`: dublu-clic pe etichetă, apoi scrieți ` novalidate` înainte de `>`.
4. Completați un preț `abc` și trimiteți.

**Predicție:** ce mesaje vedeți? Cine le-a scris?

<details>
<summary>Ce se întâmplă</summary>

Pagina se reîncarcă, cu `422`, cu mesajul roșu de sus „Produsul nu a fost salvat” și cu mesajele sub câmpuri. Le-a scris PHP-ul, în aceleași locuri `#eroare-...` pe care le folosește JavaScript-ul. Vizitatorul vede mesajele în același loc, indiferent cine le-a scris.

Fără pașii 2 și 3, ar fi oprit trimiterea JavaScript-ul sau browserul, iar captura nu ar dovedi nimic despre server.

</details>

Reporniți JavaScript-ul: **Ctrl+Shift+P** → `Enable JavaScript`.

> [!IMPORTANT]
> Tema 2, cerința J1: validarea formularului de adăugare în timp ce utilizatorul scrie, cu mesaje afișate de codul vostru lângă câmp, iar validarea pe server rămâne. Aveți modelul complet: locurile `#eroare-...`, `activeazaValidarea` și regulile.

## Checkpoint

* De ce trebuie să existe mereu locul pentru eroare, chiar și gol?
* Ce a trebuit să schimbați în `activeazaValidarea` pentru formularul de produs?
* De ce acceptă expresia regulată și punct, și virgulă?
* Cum dovediți că validarea pe server funcționează, chiar dacă JavaScript-ul ar opri formularul?

**Pasul următor:** [Provocări opționale](Lab20-Provocari)

**Laboratorul următor:** [Laborator 21: Pregătire](Lab21.0-Pregatire)
