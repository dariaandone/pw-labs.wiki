# 4. Ștergerea

**Obiectiv:** faceți ștergerea unui produs, doar prin POST, și verificați în DevTools tot drumul Post/Redirect/Get.

## 1. Pagina `admin/produs-sterge.php`

Pagina nu afișează nimic. Șterge și trimite browserul înapoi la listă:

```php
<?php
require '../parti/functii.php';
require '../parti/doar-admin.php';

// Lab 17: ștergerea se face doar cu POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    exit('Folosiți butonul Șterge din lista de produse.');
}

$id = $_POST['id'] ?? '';
if (ctype_digit($id)) {
    $cerere = db()->prepare('DELETE FROM produse WHERE id = :id');
    $cerere->execute(['id' => $id]);

    if ($cerere->rowCount() === 1) {
        seteazaMesaj('Produsul a fost șters.');
    } else {
        seteazaMesaj('Produsul nu mai există.');
    }
}

header('Location: produse.php');
exit;
```

| Cod | Ce face |
| --- | ------- |
| `405` | *Method Not Allowed*: pagina primește doar POST. Ați mai văzut codul la Nginx, în [Lab 7.3](Lab7.3-GET-si-POST) |
| `$cerere->rowCount()` | câte rânduri a schimbat comanda. E `Rows matched` din terminal ([Lab 13.1](Lab13.1-Modificare-si-stergere)) |
| 0 rânduri | produsul fusese deja șters, de exemplu de un coleg, din altă fereastră |

Ștergeți Ciocolata caldă din pagina 2.

## 2. De ce POST și nu un link?

Un link simplu ar fi fost mai ușor: `<a href="produs-sterge.php?id=3">Șterge</a>`.

> **Întrebare:** ce probleme ar avea un link?

<details>
<summary>Răspuns</summary>

Un link e o cerere GET, iar GET trebuie să **citească**, nu să schimbe ceva ([Lab 7.3](Lab7.3-GET-si-POST)). Programele care urmează linkuri presupun asta:

* unele browsere încarcă dinainte paginile spre care duc linkurile, ca să se deschidă mai repede. Ar șterge produsele fără să apese nimeni;
* un link `produs-sterge.php?id=3` poate fi pus pe orice alt site, chiar ca imagine: `<img src="https://cafenea/admin/produs-sterge.php?id=3">`. Dacă administratorul autentificat deschide acea pagină, browserul lui trimite cererea, cu tot cu cookie-ul de sesiune. Produsul e șters.

Cu POST, al doilea atac e oprit de `samesite => Lax` din [Lab 10.3](Lab10.3-Sesiuni-si-autentificare): browserul nu trimite cookie-ul de sesiune la cererile POST pornite de alt site.

</details>

Verificați: deschideți în browser `http://IP:PORT_SITE/admin/produs-sterge.php?id=1`. Primiți `405`, iar Espressoul rămâne.

## 3. Experiment: drumul în DevTools

DevTools → **Network**, bifați **Preserve log**. Adăugați un produs oarecare, apoi ștergeți-l.

**Predicție:** câte cereri apar pentru fiecare operație? Cu ce coduri?

<details>
<summary>Ce se întâmplă</summary>

Câte două:

| Cererea | Codul | Ce face |
| ------- | ----- | ------- |
| `POST produs-nou.php` | `302` | salvează produsul, trimite browserul la listă |
| `GET produse.php` | `200` | afișează lista, cu mesajul |
| `POST produs-sterge.php` | `302` | șterge, trimite browserul la listă |
| `GET produse.php` | `200` | lista, cu mesajul |

După fiecare operație, ultima cerere e un GET. Apăsați **F5**: se repetă doar GET-ul, deci nimic nu se adaugă și nimic nu se șterge de două ori.

</details>

> [!IMPORTANT]
> Tema 2, cerința F6: captura e exact aceasta, din **Network**, cu **Preserve log**: cererea `POST` cu `302`, urmată de `GET` cu `200`.

## 4. Experiment: o categorie cu produse

În Laboratorul 13 ați ales `RESTRICT` pentru ștergerea categoriilor ([Lab 13.4](Lab13.4-Stergerea-unei-categorii)). Panoul nu are încă o pagină de categorii, dar vă puteți imagina una, cu aceeași pagină de ștergere.

**Întrebare:** ce ar primi angajatul care încearcă să șteargă categoria Deserturi?

<details>
<summary>Răspuns</summary>

`500` și o pagină goală. `DELETE` ar da eroarea `1451`, iar cu `ERRMODE_EXCEPTION` programul se oprește. Pagina ar trebui să prindă eroarea cu `try`/`catch`, ca în [Lab 15.4](Lab15.4-Erori-si-fisiere-ascunse), și să afișeze un mesaj: „Categoria mai are produse. Mutați-le sau ștergeți-le întâi.” E provocarea 2 a acestui laborator.

</details>

Ștergerea se face acum dintr-un singur clic, fără nicio întrebare. Un clic greșit înseamnă un produs pierdut. Confirmarea, cu un mesaj în pagină, o faceți în JavaScript, în [Lab 21](Lab21.2-Confirmarea-stergerii).

## Checkpoint

* De ce `produs-sterge.php` primește doar POST?
* Ce face `rowCount()`? Când dă 0?
* Ce atac ar fi posibil dacă ștergerea s-ar face printr-un link?
* Câte cereri face browserul la o ștergere? Cu ce coduri?
* Ce s-ar întâmpla la ștergerea unei categorii care are produse?

**Pasul următor:** [Provocări opționale](Lab17-Provocari)

**Laboratorul următor:** [Laborator 18: Pregătire](Lab18.0-Pregatire)
