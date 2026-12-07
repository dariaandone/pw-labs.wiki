# 2. `fetch`

**Obiectiv:** cereți date de la server din JavaScript, cu `fetch`, întâi în consolă, apoi în formularul de rezervare, la alegerea datei.

## 1. În consolă

Deschideți pagina de rezervare, cu DevTools → **Console**. Scrieți, pe rând (puneți ziua de mâine):

```js
const raspuns = await fetch('/api/ocupare.php?zi=2026-12-24')
raspuns.status
raspuns.ok
const date = await raspuns.json()
date
date.terasa.libere
```

| Cod | Ce face |
| --- | ------- |
| `fetch(adresa)` | trimite o cerere GET la adresa dată, ca browserul când deschide o pagină, dar fără să schimbe pagina |
| `await` | **așteaptă** răspunsul. O cerere durează: câteva milisecunde sau câteva secunde |
| `raspuns.status`, `raspuns.ok` | codul HTTP și dacă e unul de succes (200–299) |
| `raspuns.json()` | citește corpul răspunsului și îl transformă din JSON în obiect. Durează și asta, deci tot cu `await` |
| `date.terasa.libere` | o valoare din obiect, cu `.`, ca o cale |

În DevTools → **Network**, filtrul **Fetch/XHR**: cererea apare acolo. Dați clic pe ea: la **Response** vedeți JSON-ul, la **Headers** antetul `Content-Type: application/json`.

## 2. De ce `await`?

> **Întrebare:** ce s-ar întâmpla dacă browserul ar sta pe loc până vine răspunsul, ca PHP-ul care așteaptă MySQL?

<details>
<summary>Răspuns</summary>

Pagina ar îngheța: nu ar mai răspunde la clicuri, la derulare, la taste, cât timp așteaptă. Pe o rețea lentă de telefon, câteva secunde.

`fetch` pornește cererea și lasă pagina să meargă mai departe. `await` oprește doar **funcția** în care se află, până vine răspunsul. Restul paginii rămâne viu. O funcție care folosește `await` se scrie cu `async` în față.

</details>

## 3. În formular

Sub câmpul de dată din `rezervare.php`, un loc pentru mesaj:

```html
                <span class="contor" id="locuri-libere" aria-live="polite"></span>
```

`aria-live="polite"`: cititoarea de ecran anunță textul când se schimbă, fără să întrerupă ce citea.

În `site.js`:

```js
// Lab 22: locurile libere din ziua aleasa, cerute serverului fara reincarcarea paginii
const campData = document.querySelector('#data');
const locuriLibere = document.querySelector('#locuri-libere');
if (campData && locuriLibere) {
    async function arataLocurileLibere() {
        if (campData.value === '') {
            locuriLibere.textContent = '';
            return;
        }

        locuriLibere.textContent = 'Verificăm locurile libere...';
        const raspuns = await fetch('/api/ocupare.php?zi=' + encodeURIComponent(campData.value));
        const date = await raspuns.json();
        locuriLibere.textContent =
            `Mai sunt ${date.interior.libere} locuri înăuntru și ${date.terasa.libere} pe terasă.`;
    }

    campData.addEventListener('change', arataLocurileLibere);
}
```

| Cod | Ce face |
| --- | ------- |
| `async function` | o funcție care poate folosi `await` |
| `'change'` | după ce data a fost aleasă, nu la fiecare cifră ([Lab 20.1](Lab20.1-Contorul-de-caractere)) |
| „Verificăm locurile libere...” | vizitatorul vede că se întâmplă ceva, cât așteaptă |
| `encodeURIComponent(...)` | codifică valoarea pentru adresă, ca `urlencode` în PHP |

Alegeți o dată: mesajul apare sub câmp, iar în **Network** apare o cerere nouă la fiecare dată aleasă. Pagina nu se reîncarcă.

## 4. Experiment: cine răspunde?

Alegeți ziua de mâine și notați locurile libere de pe terasă. Faceți, în altă filă, o rezervare pentru mâine, pe terasă, 4 persoane. Reveniți și alegeți din nou ziua de mâine.

**Predicție:** s-a schimbat numărul?

<details>
<summary>Ce se întâmplă</summary>

Da, cu 4 mai puțin. Fiecare `fetch` e o cerere nouă, iar serverul întreabă MySQL de fiecare dată. Datele sunt la zi, fără ca pagina să fi fost reîncărcată.

Diferența față de filtrarea din [Lab 21.4](Lab21.4-Filtrarea-fara-reincarcare): acolo, JavaScript-ul lucra doar cu ce venise odată cu pagina. Aici, aduce date noi.

</details>

## Checkpoint

* Ce face `fetch`? Ce face `await`?
* De ce o funcție cu `await` trebuie să fie `async`?
* De ce trebuie `await` și la `raspuns.json()`?
* Unde vedeți cererile făcute de JavaScript?
* De ce afișați „Verificăm locurile libere...” înainte de răspuns?

**Pasul următor:** [3. Când ceva nu merge](Lab22.3-Cand-ceva-nu-merge)
