# 2. Primele instrucțiuni

**Obiectiv:** scrieți primele instrucțiuni PHP (variabile, `echo`, `if`), citiți erorile din jurnal și faceți ca pagina principală să arate dacă cafeneaua e deschisă **chiar acum**.

> [!TIP]
> Deschideți un al doilea terminal și lăsați în el, tot laboratorul:
>
> ```bash
> sudo tail -f /var/log/nginx/error.log
> ```
>
> `-f` (*follow*) afișează liniile noi pe măsură ce apar. Erorile PHP ajung aici, nu în browser.

## 1. Ora curentă

Creați `~/site/ora.php`:

```php
<?php
$ora = date('H:i');
echo "Este ora $ora.";
```

| Cod | Ce înseamnă |
| --- | ----------- |
| `<?php` | de aici începe codul PHP |
| `$ora` | o **variabilă**: un nume pentru o valoare. În PHP, variabilele încep mereu cu `$` |
| `=` | atribuire: „pune în `$ora` valoarea din dreapta” |
| `date('H:i')` | o **funcție** care întoarce data sau ora în formatul cerut: `H` ora, `i` minutele |
| `echo` | trimite text în pagină, către browser |
| `;` | sfârșitul unei instrucțiuni |

Deschideți `http://IP:PORT_SITE/ora.php` și comparați cu ceasul laptopului.

**Predicție:** de ce ar putea fi diferită ora?

<details>
<summary>Ce se întâmplă</summary>

Ora e cu **2 ore în urmă** (vara, cu 3). Serverul lucrează în **UTC**, ora universală, nu în ora României. Aproape toate serverele din lume fac așa, ca jurnalele de pe servere din țări diferite să poată fi comparate.

Spuneți-i lui PHP în ce fus orar e cafeneaua. Adăugați, imediat după `<?php`:

```php
date_default_timezone_set('Europe/Bucharest');
```

</details>

## 2. Ghilimele duble și simple

Înlocuiți ghilimelele duble cu simple:

```php
echo 'Este ora $ora.';
```

**Predicție:** ce apare acum?

<details>
<summary>Ce se întâmplă</summary>

Apare chiar textul `Este ora $ora.`. În ghilimele **simple**, PHP nu caută variabile. În ghilimele **duble**, înlocuiește `$ora` cu valoarea ei.

</details>

Cu ghilimele simple, textul se lipește de variabilă cu operatorul `.` (punct):

```php
echo 'Este ora ' . $ora . '.';
```

| Scriere | Rezultat |
| ------- | -------- |
| `"Este ora $ora."` | `Este ora 14:05.` |
| `'Este ora $ora.'` | `Este ora $ora.` |
| `'Este ora ' . $ora . '.'` | `Este ora 14:05.` |

## 3. PHP scrie HTML

`echo` poate trimite și HTML:

```php
echo "<p>Este ora <strong>$ora</strong>.</p>";
```

Mai e o variantă: tot ce e în fișier **în afara** marcajelor `<?php ... ?>` se trimite neschimbat. Înlocuiți tot conținutul fișierului cu:

```php
<?php
date_default_timezone_set('Europe/Bucharest');
$ora = date('H:i');
?>
<!DOCTYPE html>
<html lang="ro">
<head>
    <meta charset="UTF-8">
    <title>Ora</title>
</head>
<body>
    <p>Este ora <strong><?php echo $ora; ?></strong>.</p>
    <p>Tot ora: <?= $ora ?></p>
</body>
</html>
```

`?>` încheie codul PHP. `<?= $ora ?>` e prescurtarea pentru `<?php echo $ora; ?>`.

Apăsați **Ctrl+U**. Ce vede browserul? Poate ști că pagina a fost construită de un program?

## 4. Experiment: o eroare de sintaxă

Ștergeți `;` de la sfârșitul liniei `date_default_timezone_set('Europe/Bucharest');`. Salvați și reîncărcați.

**Predicție:** ce afișează browserul?

<details>
<summary>Ce se întâmplă</summary>

O pagină goală sau o pagină de eroare a browserului, cu codul **`500 Internal Server Error`**. Explicația e în terminalul cu jurnalul:

```text
PHP Parse error:  syntax error, unexpected variable "$ora" in /home/student/site/ora.php on line 3
```

Două lucruri de reținut:

* PHP raportează eroarea pe linia **unde a observat-o**, adică de obicei pe linia de **după** greșeală. Dacă linia indicată pare corectă, uitați-vă la cea de deasupra.
* Eroarea nu apare în browser intenționat: pe un server real, vizitatorii nu trebuie să vadă căi de fișiere și bucăți de cod. Pe serverul vostru, jurnalul e locul unde căutați.

</details>

Puneți `;` la loc.

## 5. Programul de funcționare

Programul cafenelei: luni - vineri 7:30 - 20:00, sâmbătă - duminică 9:00 - 18:00. Faceți pagina principală să spună dacă e deschis acum.

Mai întâi, pagina principală devine program PHP. În terminal:

```bash
cd ~/site
mv index.html index.php
```

Adăugați la **începutul** fișierului `index.php`, înainte de `<!DOCTYPE html>`:

```php
<?php
date_default_timezone_set('Europe/Bucharest');
$zi = date('N');     // ziua săptămânii: 1 = luni ... 7 = duminică
$ora = date('H:i');  // ora, de exemplu 14:05
?>
```

Textul de după `//` e un **comentariu**: PHP îl ignoră.

Apoi, în `main`, după paragraful „Deschisă din 2019...”:

```php
<?php
if ($zi <= 5) {
    $deschis = $ora >= '07:30' && $ora < '20:00';
} else {
    $deschis = $ora >= '09:00' && $ora < '18:00';
}

if ($deschis) {
    echo '<p class="stare deschis">Acum suntem deschiși</p>';
} else {
    echo '<p class="stare inchis">Acum suntem închiși</p>';
}
?>
```

| Cod | Ce înseamnă |
| --- | ----------- |
| `if (condiție) { ... } else { ... }` | dacă condiția e adevărată, rulează primul bloc; altfel, al doilea |
| `<=`, `>=`, `<`, `>` | mai mic sau egal, mai mare sau egal, mai mic, mai mare |
| `&&` | „și”: ambele condiții trebuie să fie adevărate |
| `\|\|` | „sau”: ajunge una dintre condiții |
| `==` | egal (un singur `=` înseamnă atribuire!) |

Adăugați la sfârșitul lui `css/stil.css`:

```css
/* Lab 8: deschis sau închis */
.stare {
    display: inline-block;
    padding: 4px 12px;
    border-radius: 16px;
    font-weight: bold;
}

.deschis {
    background-color: #d4edda;
    color: #1e5631;
}

.inchis {
    background-color: #f3e3e6;
    color: #8b1e3f;
}
```

Deschideți `http://IP:PORT_SITE/`. Fără `index.php` în adresă, Nginx îl găsește singur, datorită liniei `index index.php index.html;` din pagina 1.

> **Întrebare:** comparăm ore scrise ca **text**: `'14:05' < '20:00'`. Textele se compară literă cu literă, ca în dicționar. De ce merge corect? Ce s-ar întâmpla dacă ora ar fi scrisă `'9:05'` în loc de `'09:05'`?

<details>
<summary>Răspuns</summary>

Merge pentru că ambele ore au mereu același format, cu zero în față: prima cifră se compară cu prima cifră, a doua cu a doua. `'9:05'` ar fi comparat cu `'20:00'` începând cu `'9'` față de `'2'`, iar `'9' > '2'`, deci `'9:05'` ar ieși **după** `'20:00'`. De aceea `date('H')` dă mereu două cifre.

</details>

**Testați și cazul „închis”** fără să așteptați seara: adăugați temporar, sub linia cu `date('H:i')`, linia `$ora = '22:00';`. Reîncărcați, apoi ștergeți linia.

> [!NOTE]
> Linkurile **Acasă** din celelalte pagini duc încă la `index.html`, care nu mai există, deci primiți `404`. Le reparați în pagina 4, când toate paginile devin PHP.

Ștergeți fișierul de test:

```bash
rm ~/site/ora.php
```

## Checkpoint

* Cu ce caracter încep variabilele în PHP?
* Ce diferență este între `"Ora: $ora"` și `'Ora: $ora'`?
* Ce înseamnă `<?= $ora ?>`?
* Unde căutați cauza unei pagini cu `500`? Pe ce linie e, de obicei, greșeala?
* De ce ora serverului era diferită de ora laptopului?

**Pasul următor:** [3. Tablouri și bucle](Lab8.3-Tablouri-si-bucle)
