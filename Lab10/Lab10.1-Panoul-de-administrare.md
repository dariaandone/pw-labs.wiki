# 1. Panoul de administrare

**Obiectiv:** construiți pagina în care proprietarul vede rezervările, filtrate pe zile, și descoperiți că datele salvate pot fi la fel de periculoase ca cele din adresă.

## 1. Pagina și citirea fișierului

Panoul stă într-un folder separat, `admin`:

```bash
mkdir ~/site/admin
```

Creați `admin/rezervari.php`:

```php
<?php
require '../parti/functii.php';

// 1. Citim toate rezervările din fișier
$rezervari = [];
if (file_exists(FISIER_REZERVARI)) {
    $fisier = fopen(FISIER_REZERVARI, 'r');
    while (($rand = fgetcsv($fisier)) !== false) {
        $rezervari[] = $rand;
    }
    fclose($fisier);
}

echo '<pre>';
print_r($rezervari[0]);
echo '</pre>';
```

| Cod | Ce face |
| --- | ------- |
| `'../parti/functii.php'` | `..` înseamnă „folderul de deasupra”: din `admin/` urcăm în `site/`, apoi intrăm în `parti/` |
| `file_exists(...)` | `true` dacă fișierul există |
| `fopen(..., 'r')` | deschide fișierul pentru citire (*read*) |
| `while (condiție) { ... }` | repetă blocul cât timp condiția e adevărată |
| `fgetcsv($fisier)` | citește **următoarea** linie și o transformă în tablou; la sfârșitul fișierului întoarce `false` |

Bucla citește linie cu linie până la sfârșitul fișierului și adaugă fiecare rând în `$rezervari`.

Deschideți `http://IP:PORT_SITE/admin/rezervari.php`. Comparați pozițiile `[0]`...`[10]` cu tabelul coloanelor din [Pregătire](Lab10.0-Pregatire).

## 2. Tabelul

Ștergeți `print_r`-ul și adăugați la sfârșitul blocului PHP de sus:

```php
$titlu = 'Rezervări | Boabe';
$pagina = '';
require '../parti/antet.php';
?>
    <main>
        <h1>Rezervări</h1>

        <table>
            <thead>
                <tr>
                    <th>Data</th>
                    <th>Ora</th>
                    <th>Pers.</th>
                    <th>Zona</th>
                    <th>Nume</th>
                    <th>Telefon</th>
                    <th>Mesaj</th>
                </tr>
            </thead>
            <tbody>
<?php foreach ($rezervari as $r): ?>
                <tr>
                    <td><?= $r[1] ?></td>
                    <td><?= $r[2] ?></td>
                    <td><?= $r[3] ?></td>
                    <td><?= $r[4] ?></td>
                    <td><?= $r[5] ?></td>
                    <td><?= $r[6] ?></td>
                    <td><?= $r[9] ?></td>
                </tr>
<?php endforeach; ?>
            </tbody>
        </table>
    </main>

<?php require '../parti/subsol.php'; ?>
```

Antetul folosește căi care încep cu `/` ([Lab 8.4](Lab8.4-Include-si-functii)), așa că stilul și meniul funcționează și din folderul `admin`.

Deschideți pagina și citiți-o cu atenție, de sus în jos. E ceva în neregulă?

<details>
<summary>Ce se întâmplă</summary>

Titlul paginii nu mai e „Rezervări”, ci **„Titlu modificat”**. Uitați-vă în tabel: o rezervare are un nume ciudat, iar **Ctrl+U** arată în acea celulă un `<script>`.

Cineva a făcut o rezervare cu numele:

```text
<script>document.querySelector('h1').textContent='Titlu modificat'</script>
```

Validarea din `rezerva.php` a acceptat-o: un nume trebuie să fie completat și să aibă cel mult 100 de caractere, iar acesta le respectă pe amândouă.

</details>

E tot XSS, ca în [Lab 9.2](Lab9.2-XSS), dar mai grav:

| XSS prin adresă (Lab 9) | XSS salvat (acum) |
| ----------------------- | ----------------- |
| atacatorul trebuie să vă convingă să deschideți un link | scriptul stă în fișier și așteaptă |
| rulează la cine deschide linkul | rulează la **fiecare** deschidere a panoului |
| | rulează în browserul **administratorului**, adică al celui cu cele mai multe drepturi |

Reparați: fiecare celulă primește `e()`:

```php
                    <td><?= e($r[1]) ?></td>
```

și la fel pentru toate celelalte. Reîncărcați: numele apare ca text, cu `<script>` cu tot.

> **Întrebare:** datele din fișier le-a scris propriul vostru program. De ce trebuie totuși transformate cu `e()`?

<details>
<summary>Răspuns</summary>

Pentru că programul doar le-a copiat din `$_POST`. Ele au fost scrise de un vizitator, deci sunt tot date „din afară”. Regula din [Lab 9.2](Lab9.2-XSS) nu ține cont de drumul pe care l-au parcurs datele, ci de cine le-a scris la început.

</details>

## 3. Filtrul pe zi

Proprietarul vrea să vadă doar rezervările dintr-o anumită zi. Adăugați, înainte de `$titlu = ...`:

```php
// 2. Păstrăm doar ziua aleasă, dacă s-a ales una
$zi = $_GET['zi'] ?? '';
if ($zi !== '') {
    $dinZiua = [];
    foreach ($rezervari as $r) {
        if ($r[1] === $zi) {
            $dinZiua[] = $r;
        }
    }
    $rezervari = $dinZiua;
}
```

Iar sub `<h1>`:

```php
        <form action="rezervari.php" method="get">
            <p>
                <label for="zi">Ziua</label>
                <input type="date" id="zi" name="zi" value="<?= e($zi) ?>">
            </p>
            <button type="submit">Arată</button>
        </form>
```

Alegeți ziua de mâine. Ce adresă apare?

> **Întrebare:** de ce GET și nu POST, pentru filtru?

## 4. Exercițiu: totalul

Sub formular, afișați câte rezervări sunt și câte persoane vin în total. De exemplu: „3 rezervări, 12 persoane.”

<details>
<summary>Soluție</summary>

Înainte de `$titlu = ...`:

```php
// 3. Câte persoane vin în total
$totalPersoane = 0;
foreach ($rezervari as $r) {
    $totalPersoane += $r[3];
}
```

`+=` adaugă la valoarea existentă: `$totalPersoane = $totalPersoane + $r[3]`.

Sub formular:

```php
        <p><?= count($rezervari) ?> rezervări, <?= $totalPersoane ?> persoane.</p>
```

</details>

## 5. Accesul la panou

Deschideți `http://IP:PORT_SITE/admin/rezervari.php` într-o fereastră de navigare privată (Incognito).

Observați că puteți vedea numele și telefoanele clienților fără să vă autentificați. Oricine știe adresa poate face același lucru, deci panoul trebuie protejat.

**Întrebare:** cum știe serverul **cine** cere pagina, dacă fiecare cerere HTTP este independentă de cele anterioare?

Răspunsul îl aflați în paginile următoare, unde vorbim despre cookie-uri și sesiuni.

## Checkpoint

* Ce face `fgetcsv`? Când se oprește bucla `while`?
* Ce înseamnă `..` într-o cale?
* De ce un XSS salvat e mai periculos decât unul prin adresă?
* De ce datele scrise chiar de programul vostru trebuie transformate cu `e()`?

**Pasul următor:** [2. Cookie-uri](Lab10.2-Cookie-uri)
