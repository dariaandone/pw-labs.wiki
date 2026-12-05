# 3. Tablouri și bucle

**Obiectiv:** păstrați produsele meniului într-o listă și lăsați PHP să genereze rândurile tabelului. Un produs nou înseamnă o singură linie de cod.

## 1. Punctul de plecare

Deschideți `meniu.html`. Tabelul cu cafea are patru rânduri aproape identice: `tr`, trei `td`, nume, preț, preț. Dacă proprietarul adaugă zece produse, scrieți de zece ori aceeași structură. Dacă vrea să afișați prețurile altfel, de exemplu `12,00 lei`, modificați fiecare celulă.

Datele (numele și prețurile) și forma (rândurile tabelului) sunt amestecate. PHP vă lasă să le separați: datele într-o listă, forma o singură dată.

## 2. Tablouri

Un **tablou** (*array*) ține mai multe valori sub un singur nume. Creați `~/site/tablou.php`:

```php
<?php
$produse = ['Espresso', 'Cappuccino', 'Latte'];

echo $produse[0];
echo '<br>';
echo count($produse);
echo '<br>';

$produse[] = 'Flat white';

echo '<pre>';
print_r($produse);
echo '</pre>';
```

**Predicție:** ce afișează `$produse[0]`? Dar `count($produse)`?

<details>
<summary>Ce se întâmplă</summary>

`Espresso` și `3`. Pozițiile se numără **de la 0**: `$produse[0]` e primul element, `$produse[2]` al treilea.

`$produse[] = ...` adaugă un element la sfârșit. `print_r` afișează tot tabloul, cu pozițiile lui; `<pre>` păstrează rândurile și spațiile, ca să se poată citi:

```text
Array
(
    [0] => Espresso
    [1] => Cappuccino
    [2] => Latte
    [3] => Flat white
)
```

`print_r` e un instrument pentru voi, ca să vedeți ce conține o variabilă. Nu îl lăsați în paginile pentru vizitatori.

</details>

## 3. Tablouri cu nume

Un produs are mai multe informații: nume, preț mic, preț mare. În loc de poziții, le puteți da nume, numite **chei**. Adăugați în `tablou.php`:

```php
$produs = ['nume' => 'Espresso', 'mic' => 9, 'mare' => 12];

echo $produs['nume'] . ': ' . $produs['mic'] . ' lei';
```

Un astfel de tablou se numește **asociativ**: fiecare valoare e asociată unei chei. Meniul întreg e un tablou de produse, adică un tablou de tablouri:

```php
$cafea = [
    ['nume' => 'Espresso',   'mic' => 9,  'mare' => 12],
    ['nume' => 'Cappuccino', 'mic' => 12, 'mare' => 15],
];

echo $cafea[1]['nume'];
```

**Predicție:** ce afișează ultima linie?

<details>
<summary>Ce se întâmplă</summary>

`Cappuccino`: `$cafea[1]` e al doilea produs, iar din el luăm cheia `'nume'`.

</details>

## 4. Bucla `foreach`

`foreach` trece pe rând prin fiecare element al unui tablou:

```php
echo '<ul>';
foreach ($cafea as $produs) {
    echo '<li>' . $produs['nume'] . '</li>';
}
echo '</ul>';
```

Citiți așa: „pentru fiecare element din `$cafea`, pe care îl numesc `$produs`, rulează blocul dintre acolade”. Blocul rulează de atâtea ori câte produse sunt.

Ștergeți fișierul de test:

```bash
rm ~/site/tablou.php
```

## 5. Meniul generat din tablou

Transformați meniul în program PHP:

```bash
cd ~/site
mv meniu.html meniu.php
```

La începutul lui `meniu.php`, înainte de `<!DOCTYPE html>`, scrieți datele:

```php
<?php
$cafea = [
    ['nume' => 'Espresso',   'mic' => 9,  'mare' => 12],
    ['nume' => 'Cappuccino', 'mic' => 12, 'mare' => 15],
    ['nume' => 'Latte',      'mic' => 13, 'mare' => 16],
    ['nume' => 'Flat white', 'mic' => 14, 'mare' => null],
];
?>
```

`null` înseamnă „nicio valoare”: flat white nu se face în varianta mare.

Apoi, în tabelul **Cafea**, ștergeți cele patru rânduri `tr` din `tbody` și puneți în locul lor:

```php
<?php foreach ($cafea as $produs): ?>
                <tr>
                    <td><?= $produs['nume'] ?></td>
                    <td><?= $produs['mic'] ?> lei</td>
                    <td><?= $produs['mare'] ?> lei</td>
                </tr>
<?php endforeach; ?>
```

Aceasta e a doua formă a lui `foreach`: în loc de acolade, `:` la început și `endforeach;` la sfârșit. Între ele scrieți **HTML obișnuit**, nu `echo` cu ghilimele. E forma folosită când bucla produce mult HTML: codul rămâne ușor de citit, iar VS Code colorează HTML-ul ca HTML.

Deschideți `http://IP:PORT_SITE/meniu.php`. Tabelul arată ca înainte. Apăsați **Ctrl+U**: vedeți patru rânduri `tr`, deși ați scris doar unul.

**Predicție:** ce apare în coloana **Mare** pentru flat white?

<details>
<summary>Ce se întâmplă</summary>

Apare ` lei`, fără număr: `null` afișat cu `echo` e un text gol, iar ` lei` se scrie oricum.

</details>

Rezolvați cu un `if`, scris tot în a doua formă:

```php
                    <td>
<?php if ($produs['mare'] === null): ?>
                        -
<?php else: ?>
                        <?= $produs['mare'] ?> lei
<?php endif; ?>
                    </td>
```

`===` verifică dacă valorile sunt **identice**, inclusiv ca tip. Pentru `null`, folosiți mereu `===`.

Merge, dar sunt șapte linii pentru o singură celulă. Și vor fi la fel de multe la fiecare preț din site. În pagina 4 le înlocuiți cu o **funcție**.

## 6. Exercițiu: deserturile

Faceți la fel pentru tabelul **Deserturi**: un tablou `$deserturi`, în blocul PHP de la începutul fișierului, și un `foreach` în `tbody`. Un desert are doar nume și preț.

<details>
<summary>Soluție</summary>

În blocul de la început, după `$cafea`:

```php
$deserturi = [
    ['nume' => 'Cheesecake cu vișine', 'pret' => 18],
    ['nume' => 'Brioșă cu afine',      'pret' => 11],
    ['nume' => 'Tartă cu lămâie',      'pret' => 16],
];
```

În `tbody`-ul tabelului **Deserturi**:

```php
<?php foreach ($deserturi as $produs): ?>
                <tr>
                    <td><?= $produs['nume'] ?></td>
                    <td><?= $produs['pret'] ?> lei</td>
                </tr>
<?php endforeach; ?>
```

</details>

## 7. Adăugarea unui produs

Proprietarul introduce **cortado**: 13 lei, doar mic. Adăugați-l **doar în tablou**, cu o singură linie.

Apoi: espresso se scumpește la 10 lei. Câte locuri modificați?

## Checkpoint

* De la ce număr încep pozițiile într-un tablou?
* Ce diferență este între `$produse[0]` și `$produs['nume']`?
* Ce face `foreach`? Când folosiți forma cu `:` și `endforeach`?
* Ce adăugați ca să apară un produs nou în meniu?

**Pasul următor:** [4. Include și funcții](Lab8.4-Include-si-functii)
