# 1. Tabelul utilizatorilor

**Obiectiv:** creați tabelul cu angajații care au acces la panou și adăugați-le conturile, cu parolele păstrate ca hash.

## 1. De ce nu o singură parolă?

Panoul se deschide acum cu parola `cafea-buna`, al cărei hash stă în `parti/config.php` ([Lab 10.3](Lab10.3-Sesiuni-si-autentificare)).

> **Întrebare:** Mihai pleacă de la cafenea. Ce trebuie să facă proprietarul, ca Mihai să nu mai poată intra în panou?

<details>
<summary>Răspuns</summary>

Să schimbe parola, adică să genereze un hash nou, să-l pună în cod și să le spună tuturor celorlalți angajați parola nouă. Și nu poate afla niciodată **cine** a șters un produs: toți intră cu aceeași parolă.

Cu un cont pentru fiecare angajat: îi ștergeți contul lui Mihai, iar ceilalți nu observă nimic. Iar site-ul știe cine e autentificat.

</details>

## 2. Tabelul

Structura tabelelor o schimbați voi, ca administrator. În terminalul MySQL (`sudo mysql cafenea`):

```sql
CREATE TABLE utilizatori (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nume_utilizator VARCHAR(50) NOT NULL UNIQUE,
    parola_hash VARCHAR(255) NOT NULL,
    creat_la DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
```

| Coloana | De ce |
| ------- | ----- |
| `nume_utilizator` cu `UNIQUE` | doi angajați nu pot avea același nume de utilizator |
| `parola_hash` | **nu** parola, ci hash-ul ei, făcut cu `password_hash` |
| `VARCHAR(255)` | un hash bcrypt are 60 de caractere. Algoritmii mai noi, ca Argon2, dau hash-uri mai lungi. `password_hash` poate trece singur la ei într-o versiune viitoare de PHP, iar coloana trebuie să încapă |

Utilizatorul `boabe_app` are drepturi pe toate tabelele din `cafenea` (`cafenea.*`, [Lab 14.3](Lab14.3-Utilizatorul-aplicatiei)), deci și pe acesta, fără alt `GRANT`.

## 3. Un program pentru conturi noi

Contul unui angajat îl creează administratorul, nu un vizitator. Nu are de ce să fie o pagină pe site. Scrieți un program care se rulează din terminal, în folderul personal, **nu** în `~/site`.

Creați `~/adauga-utilizator.php`:

```php
<?php
// Lab 18: adaugă un utilizator pentru panoul de administrare.
// Rulare, din terminal: php ~/adauga-utilizator.php
require '/home/student/site/parti/functii.php';

echo 'Numele de utilizator: ';
$nume = trim(fgets(STDIN));
echo 'Parola (cel puțin 10 caractere): ';
$parola = trim(fgets(STDIN));

if (!preg_match('/^[a-z0-9_.-]{3,50}$/', $nume)) {
    exit("Numele poate conține doar litere mici fără diacritice, cifre, _ . - (3-50 de caractere).\n");
}
if (mb_strlen($parola) < 10) {
    exit("Parola e prea scurtă.\n");
}

$cerere = db()->prepare('INSERT INTO utilizatori (nume_utilizator, parola_hash) VALUES (:nume, :hash)');
$cerere->execute(['nume' => $nume, 'hash' => password_hash($parola, PASSWORD_DEFAULT)]);

echo "Utilizatorul $nume a fost creat.\n";
```

| Cod | Ce face |
| --- | ------- |
| `require '/home/student/site/parti/functii.php'` | folosește aceeași funcție `db()` ca site-ul, deci același utilizator MySQL |
| `fgets(STDIN)` | citește un rând scris de voi în terminal, până la **Enter** |
| `password_hash(...)` | hash-ul parolei, ca în [Lab 10.3](Lab10.3-Sesiuni-si-autentificare). Parola în clar nu ajunge în baza de date |

Creați două conturi:

```bash
php ~/adauga-utilizator.php
```

| Utilizator | Parolă |
| ---------- | ------ |
| `ioana` | `Cafea-Ioana-2026` |
| `mihai` | `Cafea-Mihai-2026` |

Parola apare pe ecran în timp ce o scrieți. E acceptabil pentru un program pe care îl rulați singuri, în containerul vostru.

Verificați, în terminalul MySQL:

```sql
SELECT * FROM utilizatori;
```

```text
+----+-----------------+--------------------------------------------------------------+---------------------+
| id | nume_utilizator | parola_hash                                                  | creat_la            |
+----+-----------------+--------------------------------------------------------------+---------------------+
|  1 | ioana           | $2y$10$H9RnTM.PZv19FlfkU1GKD.kTWhwEHCJFr7bAvAeO3sXQlrA5K1bym | 2026-12-07 10:46:12 |
|  2 | mihai           | $2y$10$JTMeS20.C18sZ2eGhBnpFeHxR2ZbiJj3vPVMI8AyQf9R8OidHMGIu | 2026-12-07 10:46:12 |
+----+-----------------+--------------------------------------------------------------+---------------------+
```

> [!IMPORTANT]
> Tema 2, cerința F5: captura e exact `SELECT * FROM` tabelul vostru de utilizatori, cu parolele ca hash.

## 4. Experiment: același nume, încă o dată

Rulați din nou programul, cu numele `ioana` și altă parolă.

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

```text
PHP Fatal error:  Uncaught PDOException: SQLSTATE[23000]: Integrity constraint violation: 1062 Duplicate entry 'ioana' for key 'utilizatori.nume_utilizator'
```

`UNIQUE` din tabel oprește al doilea cont cu același nume, chiar dacă programul nu verifică. E eroarea `1062` din [Lab 13.2](Lab13.2-Categorii-si-cheia-straina). Pentru un program de administrator, un mesaj ca acesta e suficient. Pe un site, ați prinde eroarea cu `try`/`catch` și ați afișa „Numele e deja folosit”.

</details>

## 5. Experiment: hash-ul, într-o copie de siguranță

În [Lab 14.4](Lab14.4-Copia-de-siguranta), copia de siguranță uitată în `~/site` putea fi descărcată de oricine.

**Întrebare:** cineva v-a furat `cafenea.sql`, cu tot cu tabelul `utilizatori`. Ce poate face cu hash-urile?

<details>
<summary>Răspuns</summary>

Nu le poate folosi direct: pagina de autentificare vrea parola, nu hash-ul. Poate doar să încerce parole, una câte una, calculând hash-ul fiecăreia cu sarea din hash. bcrypt e lent intenționat: câteva zeci de încercări pe secundă pe un calculator obișnuit. O parolă lungă și neobișnuită rezistă ani. Una ca `parola123` cade în câteva secunde, pentru că e printre primele încercate.

Hash-ul nu face parola de nespart. Face ca spargerea să coste mult. De aceea programul cere cel puțin 10 caractere.

</details>

## Checkpoint

* De ce e mai bun un cont pentru fiecare angajat decât o parolă comună?
* Ce se păstrează în coloana `parola_hash`? De ce `VARCHAR(255)`?
* De ce conturile se creează dintr-un program rulat în terminal, nu dintr-o pagină a site-ului?
* Ce oprește crearea a două conturi cu același nume?
* Ce poate face cineva care a furat hash-urile parolelor?

**Pasul următor:** [2. Autentificarea cu utilizator](Lab18.2-Autentificarea-cu-utilizator)
