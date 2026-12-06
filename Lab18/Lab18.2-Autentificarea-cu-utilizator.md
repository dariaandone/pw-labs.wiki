# 2. Autentificarea cu utilizator

**Obiectiv:** rescrieți pagina de autentificare, ca fiecare angajat să intre cu numele și parola lui, verificate în tabelul `utilizatori`.

## 1. Pagina nouă

Înlocuiți tot conținutul fișierului `admin/login.php` cu:

```php
<?php
require '../parti/functii.php';
pornesteSesiunea();

$eroare = '';
$numeUtilizator = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $numeUtilizator = trim($_POST['utilizator'] ?? '');
    $parola = $_POST['parola'] ?? '';

    // Lab 18: căutăm utilizatorul în baza de date
    $cerere = db()->prepare(
        'SELECT id, nume_utilizator, parola_hash FROM utilizatori WHERE nume_utilizator = :nume'
    );
    $cerere->execute(['nume' => $numeUtilizator]);
    $utilizator = $cerere->fetch();

    if ($utilizator !== false && password_verify($parola, $utilizator['parola_hash'])) {
        session_regenerate_id(true);
        $_SESSION['utilizator_id'] = $utilizator['id'];
        $_SESSION['utilizator'] = $utilizator['nume_utilizator'];
        header('Location: rezervari.php');
        exit;
    }
    $eroare = 'Utilizator sau parolă greșită.';
}

$titlu = 'Autentificare | Boabe';
$pagina = '';
require '../parti/antet.php';
?>
    <main>
        <h1>Panoul de administrare</h1>

<?php if ($eroare !== ''): ?>
        <p class="erori"><?= e($eroare) ?></p>
<?php endif; ?>

        <form action="login.php" method="post">
            <p>
                <label for="utilizator">Utilizator</label>
                <input type="text" id="utilizator" name="utilizator" required autocomplete="username"
                       value="<?= e($numeUtilizator) ?>">
            </p>
            <p>
                <label for="parola">Parolă</label>
                <input type="password" id="parola" name="parola" required autocomplete="current-password">
            </p>
            <button type="submit">Intră</button>
        </form>
    </main>

<?php require '../parti/subsol.php'; ?>
```

Față de varianta din [Lab 10.3](Lab10.3-Sesiuni-si-autentificare):

| Înainte | Acum |
| ------- | ---- |
| `require '../parti/config.php'` și `PAROLA_ADMIN` | `SELECT` pregătit în tabelul `utilizatori` |
| `password_verify($parola, PAROLA_ADMIN)` | `password_verify($parola, $utilizator['parola_hash'])`, doar dacă utilizatorul există |
| `$_SESSION['admin'] = true` | `$_SESSION['utilizator_id']` și `$_SESSION['utilizator']`: sesiunea știe **cine** e autentificat |
| doar parola | numele rămâne în formular după o greșeală. Parola, niciodată |

`autocomplete="username"` și `"current-password"` îi spun browserului ce sunt câmpurile, ca să poată propune parola salvată.

Ștergeți din `parti/config.php` comentariul și rândul cu `PAROLA_ADMIN`: nu mai sunt folosite.

## 2. Cine e autentificat

În `parti/meniu-admin.php`, la început:

```php
        <p class="meniu-admin">
            Conectat ca <strong><?= e($_SESSION['utilizator']) ?></strong> ·
            <a href="rezervari.php">Rezervări</a> ·
            ...
```

## 3. Încercați

Ieșiți din panou și autentificați-vă ca `ioana`, cu `Cafea-Ioana-2026`. Sus apare „Conectat ca ioana”.

Ieșiți și încercați, pe rând:

1. utilizatorul `ioana`, cu o parolă greșită;
2. utilizatorul `ionut`, care nu există, cu orice parolă.

**Predicție:** ce mesaj primiți în fiecare caz?

<details>
<summary>Ce se întâmplă</summary>

Același: „Utilizator sau parolă greșită.” Intenționat.

Dacă mesajele ar fi diferite, „Utilizatorul nu există” față de „Parolă greșită”, un atacator ar afla întâi ce nume de utilizator există, încercând o listă de nume. Apoi ar ști pe ce conturi să încerce parole. Pagina nu trebuie să spună nimic în plus față de „nu ai intrat”.

</details>

## 4. Experiment: o sesiune veche

Dacă ați rămas autentificați dinainte, cu `cafea-buna`, sesiunea voastră are încă `$_SESSION['admin'] = true`. Deschideți o pagină din panou.

**Predicție:** mai merge?

<details>
<summary>Ce se întâmplă</summary>

Da, încă. `doar-admin.php` verifică tot `$_SESSION['admin']`. Login-ul nou scrie altă cheie, `utilizator_id`, dar paza de la intrarea în panou e încă cea veche. Lângă „Conectat ca” nu apare niciun nume, iar în jurnal apare `Undefined array key "utilizator"`: sesiunea veche nu are această cheie. Reparați paza în pagina următoare.

</details>

## Checkpoint

* Ce se schimbă în `login.php` față de Laboratorul 10?
* De ce `password_verify` se apelează doar dacă utilizatorul există?
* De ce mesajul de eroare e același pentru un utilizator inexistent și pentru o parolă greșită?
* Ce se păstrează în sesiune după autentificare?
* De ce mai merge sesiunea veche?

**Pasul următor:** [3. Paza panoului](Lab18.3-Paza-panoului)
