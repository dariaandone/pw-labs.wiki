# 2. Confirmarea ștergerii

**Obiectiv:** înainte de ștergerea unui produs din panou, afișați un mesaj în pagină, cu butoanele **Șterge** și **Renunță**, fără `alert` sau `confirm`.

## 1. De ce nu `confirm`?

Cea mai scurtă soluție ar fi:

```js
if (!confirm('Sigur ștergeți?')) {
    eveniment.preventDefault();
}
```

Funcționează, dar fereastra o desenează browserul: nu o puteți stiliza, butoanele se numesc „OK” și „Cancel”, iar unele browsere permit vizitatorului să le oprească pe toate. Tema 2 cere, la J2, un mesaj **în pagină**.

## 2. Elementul `<dialog>`

HTML are un element pentru ferestre peste pagină. În `admin/produse.php`, după `</table>`:

```html
        <dialog id="confirmare-stergere" aria-labelledby="titlu-confirmare">
            <h2 id="titlu-confirmare">Ștergeți produsul?</h2>
            <p><strong id="produs-de-sters"></strong> va dispărea din meniu și din panou. Ștergerea nu poate fi anulată.</p>
            <button type="button" id="sterge-confirmat">Șterge</button>
            <button type="button" id="renunta-stergere" class="secundar" autofocus>Renunță</button>
        </dialog>
```

Fiecare formular de ștergere primește numele produsului, ca mesajul să spună **ce** se șterge:

```php
                        <form action="produs-sterge.php" method="post" class="sterge" data-nume="<?= e($p['nume']) ?>">
```

| Cod | Ce face |
| --- | ------- |
| `<dialog>` | ascuns până îl deschide JavaScript-ul |
| `aria-labelledby` | cititoarea de ecran anunță titlul când se deschide |
| `autofocus` la **Renunță** | focusul ajunge pe varianta sigură. Un **Enter** apăsat din reflex nu șterge nimic |

În `css/stil.css`:

```css
/* Lab 21: confirmarea ștergerii */
dialog {
    max-width: 420px;
    padding: 24px;
    border: none;
    border-radius: 8px;
}

dialog::backdrop {
    background-color: rgba(59, 42, 32, 0.6);
}

button.secundar {
    background-color: #e0d2c3;
    color: #3b2a20;
}
```

`::backdrop` e stratul dintre fereastră și pagină: pagina se întunecă.

## 3. Codul

În `site.js`:

```js
// Lab 21: confirmarea ștergerii unui produs, cu un mesaj în pagină
const dialogStergere = document.querySelector('#confirmare-stergere');
if (dialogStergere) {
    let formularDeTrimis = null;

    document.querySelectorAll('form.sterge').forEach(function (formular) {
        formular.addEventListener('submit', function (eveniment) {
            eveniment.preventDefault();
            formularDeTrimis = formular;
            document.querySelector('#produs-de-sters').textContent = formular.dataset.nume;
            dialogStergere.showModal();
        });
    });

    document.querySelector('#sterge-confirmat').addEventListener('click', function () {
        dialogStergere.close();
        formularDeTrimis.submit();
    });

    document.querySelector('#renunta-stergere').addEventListener('click', function () {
        dialogStergere.close();
    });
}
```

Drumul unui clic pe **Șterge** din tabel:

1. formularul pornește trimiterea, iar evenimentul `submit` apare;
2. `preventDefault()` o oprește ([Lab 20.3](Lab20.3-Validarea-la-trimitere));
3. codul ține minte **care** formular era, în `formularDeTrimis`, și scrie numele produsului în fereastră;
4. `showModal()` deschide fereastra. Restul paginii nu mai poate fi folosit până la închidere;
5. **Renunță**: `close()`. Formularul nu pleacă;
6. **Șterge**: `close()`, apoi `formularDeTrimis.submit()`, care trimite formularul **fără** să mai declanșeze evenimentul `submit`. Altfel, fereastra s-ar deschide la nesfârșit.

Tasta **Escape** închide fereastra singură: e comportamentul elementului `<dialog>`.

## 4. Încercați

Adăugați un produs de test, apoi:

1. **Șterge** → **Renunță**: produsul rămâne.
2. **Șterge** → **Escape**: produsul rămâne.
3. **Șterge** → **Șterge**: produsul dispare, cu mesajul verde.

În **Network**, cu **Preserve log**: la pașii 1 și 2, nicio cerere. La pasul 3, `POST` cu `302`, apoi `GET` cu `200` ([Lab 17.4](Lab17.4-Stergerea)).

## 5. Experiment: fără JavaScript

Opriți JavaScript-ul (**Ctrl+Shift+P** → `Disable JavaScript`) și apăsați **Șterge** la un produs de test.

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

Produsul se șterge direct, fără întrebare: formularul funcționează ca în Laboratorul 17. Confirmarea e o plasă de siguranță adăugată de JavaScript, nu o condiție a ștergerii.

Nici nu e o măsură de securitate: un atacator nu trece prin butoanele voastre, ci trimite direct cererea POST ([Lab 18.3](Lab18.3-Paza-panoului)). Pe server, `doar-admin.php` și POST sunt cele care protejează.

</details>

Reporniți JavaScript-ul.

> [!IMPORTANT]
> Tema 2, cerința J2: exact acest comportament. Captura: fereastra deschisă, cu butoanele **Șterge** și **Renunță**.

## Checkpoint

* De ce nu se folosește `confirm`?
* De ce trebuie ținut minte `formularDeTrimis`?
* De ce nu redeschide `formularDeTrimis.submit()` fereastra?
* De ce are **Renunță** atributul `autofocus`?
* De ce confirmarea nu e o măsură de securitate?

**Pasul următor:** [3. Tema închisă](Lab21.3-Tema-inchisa)
