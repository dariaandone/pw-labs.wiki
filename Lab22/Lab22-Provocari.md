# Laborator 22: Provocări opționale

## 1. Zona plină

Când o zonă nu mai are locuri libere în ziua aleasă, dezactivați butonul radio al zonei în formularul de rezervare și scrieți lângă el „(complet)”.

<details>
<summary>Indiciu</summary>

Butoanele radio se găsesc cu `document.querySelector('input[name="zona"][value="terasa"]')`. Proprietatea `disabled` le dezactivează. Dacă zona dezactivată era cea aleasă, alegeți-o pe cealaltă: `.checked = true`.

**Întrebare:** e suficient? Ce face serverul dacă cineva trimite totuși o rezervare pe terasa plină? Ce ar trebui să facă `rezerva.php`?

</details>

## 2. Sugestii la căutare

Faceți un API `api/produse.php?q=...`, care întoarce, ca JSON, cel mult 5 produse disponibile al căror nume conține textul căutat: `id`, `nume`, `pret`. În meniu, sub câmpul de căutare, afișați sugestiile în timp ce vizitatorul scrie, fiecare cu link spre `produs.php?id=...`.

<details>
<summary>Indiciu</summary>

Pe server, interogarea din [Lab 16.2](Lab16.2-Cautarea-in-meniu), cu `LIMIT 5`. În browser, nu trimiteți o cerere la fiecare tastă: așteptați să se oprească vizitatorul din scris.

```js
let temporizator = null;
campCautare.addEventListener('input', function () {
    clearTimeout(temporizator);
    temporizator = setTimeout(cautaSugestii, 300);
});
```

`setTimeout(functie, 300)` rulează funcția peste 300 de milisecunde. `clearTimeout` anulează programarea anterioară. Funcția rulează doar când au trecut 300 ms fără nicio tastă nouă.

Sugestiile le construiți cu `createElement` și `textContent` ([Lab 21.1](Lab21.1-Elemente-noi)), nu cu `innerHTML`: numele vin din baza de date.

</details>

## 3. Rezervările zilei, în panou

În panou, filtrul pe zi reîncarcă pagina ([Lab 16.1](Lab16.1-SQL-injection)). Faceți un API `admin/api-rezervari.php?zi=...`, protejat ca `disponibil.php`, care întoarce rezervările zilei ca JSON. La schimbarea datei, înlocuiți rândurile tabelului fără reîncărcare.

**Întrebări:**

* Ce date trimite acest API, pe care `api/ocupare.php` nu le trimite? De ce aici e acceptabil?
* Ce se întâmplă cu adresa paginii? Cum ar putea angajatul să trimită unui coleg linkul spre ziua de mâine?

<details>
<summary>Indiciu</summary>

Pentru a doua întrebare: `history.replaceState(null, '', '?zi=' + zi)` schimbă adresa din bara browserului fără nicio cerere. La deschiderea linkului, PHP-ul citește `?zi=` ca până acum.

</details>

**Înapoi la:** [Pagina principală](Home)
