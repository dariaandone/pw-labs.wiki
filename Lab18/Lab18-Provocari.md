# Laborator 18: Provocări opționale

## 1. Cine a făcut modificarea?

Acum, sesiunea știe cine e autentificat. Adăugați în `produse` o coloană `modificat_de`, legată de `utilizatori.id`, și completați-o la adăugare și la modificare. În lista din panou, afișați numele utilizatorului.

<details>
<summary>Indiciu</summary>

```sql
ALTER TABLE produse ADD modificat_de INT NULL;
ALTER TABLE produse ADD CONSTRAINT fk_produse_utilizator
    FOREIGN KEY (modificat_de) REFERENCES utilizatori (id) ON DELETE SET NULL;
```

`SET NULL`: dacă un angajat pleacă și contul lui e șters, produsele rămân ([Lab 13.4](Lab13.4-Stergerea-unei-categorii)). În `INSERT` și `UPDATE`, valoarea vine din `$_SESSION['utilizator_id']`, **nu** din formular. Altfel, oricine ar putea scrie numele altcuiva.

</details>

## 2. Contul șters

În [Lab 18.3](Lab18.3-Paza-panoului), un utilizator șters își păstra accesul până la ieșirea din panou. Faceți ca `doar-admin.php` să verifice, la fiecare cerere, că utilizatorul din sesiune există încă.

<details>
<summary>Soluție</summary>

```php
<?php
pornesteSesiunea();

$utilizatorExista = false;
if (!empty($_SESSION['utilizator_id'])) {
    $cerere = db()->prepare('SELECT COUNT(*) FROM utilizatori WHERE id = :id');
    $cerere->execute(['id' => $_SESSION['utilizator_id']]);
    $utilizatorExista = $cerere->fetchColumn() == 1;
}

if (!$utilizatorExista) {
    $_SESSION = [];
    header('Location: login.php');
    exit;
}
```

`fetchColumn()` întoarce prima coloană a primului rând: aici, numărul.

**Întrebare:** ce costă această verificare? O interogare în plus la fiecare pagină din panou. Pentru un panou cu câțiva angajați, nu contează. Pentru un site cu milioane de utilizatori, s-ar căuta altă soluție.

</details>

## 3. Schimbarea parolei

Adăugați în panou o pagină unde utilizatorul autentificat își schimbă parola: parola veche, parola nouă de două ori.

**Întrebări:**

* De ce trebuie cerută parola veche, deși utilizatorul e deja autentificat?
* Ce verificați la parola nouă?

<details>
<summary>Indiciu</summary>

Verificați parola veche cu `password_verify`, ca la login. Dacă e corectă și cele două parole noi sunt identice și au cel puțin 10 caractere: `UPDATE utilizatori SET parola_hash = :hash WHERE id = :id`, cu `id`-ul din sesiune.

Parola veche e cerută pentru cazul în care cineva găsește calculatorul deschis, cu panoul autentificat: fără ea, ar putea schimba parola și ar rămâne singurul cu acces.

</details>

**Înapoi la:** [Pagina principală](Home)

**Laboratorul următor:** [Laborator 19: Pregătire](Lab19.0-Pregatire)
