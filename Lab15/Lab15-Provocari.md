# Laborator 15: Provocări opționale

## 1. Numărul de produse

În meniu, afișați lângă numele fiecărei categorii câte produse are: „Cafea (4)”.

<details>
<summary>Soluție</summary>

Nu e nevoie de altă interogare. Lista categoriei e deja un tablou:

```php
            <caption><?= e($categorie) ?> (<?= count($produseDinCategorie) ?>)</caption>
```

</details>

## 2. Oferta zilei

Pe pagina principală, „Oferta zilei” are trei produse scrise de mână. Alegeți-le din baza de date: trei produse disponibile, la întâmplare, cu prețul lor.

<details>
<summary>Indiciu</summary>

`ORDER BY RAND()` amestecă rândurile. Pe un tabel mare e lent, pentru că amestecă tot tabelul. Pentru un meniu de câteva produse, nu contează.

</details>

<details>
<summary>Soluție</summary>

La începutul fișierului `index.php`, după `require`:

```php
$oferta = db()->query(
    'SELECT nume, pret FROM produse WHERE disponibil = TRUE ORDER BY RAND() LIMIT 3'
)->fetchAll();
```

În secțiunea `oferta`:

```php
            <ul>
<?php foreach ($oferta as $produs): ?>
                <li><?= e($produs['nume']) ?> <span class="pret"><?= pret($produs['pret']) ?></span></li>
<?php endforeach; ?>
            </ul>
```

**Întrebare:** ce se întâmplă acum cu pagina principală când MySQL e oprit?

</details>

## 3. Rezervările de azi, evidențiate

În panou, rândurile cu rezervările de azi trebuie să se vadă diferit de restul, de exemplu cu fundal galben.

<details>
<summary>Soluție</summary>

Comparați data rezervării cu data de azi și adăugați o clasă:

```php
                <tr<?= $r['data'] === date('Y-m-d') ? ' class="azi"' : '' ?>>
```

Și în `css/stil.css`:

```css
tr.azi {
    background-color: #fff3c4;
}
```

`condiție ? a : b` e o formă scurtă pentru `if`: dacă condiția e adevărată, `a`, altfel `b`.

**Întrebare:** între miezul nopții și ora 2, iarna, panoul afișează și rezervările de ieri. De ce? Gândiți-vă la [Lab 11.1](Lab11.1-Serverul-MySQL): PHP lucrează în ora României, MySQL în UTC.

<details>
<summary>Răspuns</summary>

Între 00:00 și 02:00, în România e deja ziua următoare, dar în UTC e încă ziua de ieri. Pentru MySQL, `CURDATE()` e ieri.

Soluția: imediat după crearea conexiunii, în `db()`, spuneți-i lui MySQL ce fus orar folosește PHP:

```php
            $pdo->exec("SET time_zone = '" . date('P') . "'");
```

`date('P')` dă diferența față de UTC a orei din PHP: `+02:00` iarna, `+03:00` vara. `exec` trimite o comandă care nu întoarce rânduri.

</details>

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 16: Pregătire](Lab16.0-Pregatire)
