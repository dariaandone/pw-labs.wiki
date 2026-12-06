# 3. Paza panoului

**Obiectiv:** actualizați verificarea de la intrarea în fiecare pagină de administrare, verificați-o cu `curl` și vedeți ce se întâmplă când lipsește dintr-o singură pagină.

## 1. `doar-admin.php`, varianta nouă

Înlocuiți conținutul fișierului `parti/doar-admin.php`:

```php
<?php
// Se include la începutul fiecărei pagini de administrare.
// Cine nu s-a autentificat e trimis la login.php.
pornesteSesiunea();

// Lab 18: în sesiune stă id-ul utilizatorului autentificat
if (empty($_SESSION['utilizator_id'])) {
    header('Location: login.php');
    exit;
}
```

Reîncărcați panoul. Dacă erați în sesiunea veche, ajungeți la autentificare: `$_SESSION['admin']` nu mai deschide nimic.

## 2. Verificarea cu `curl`

Browserul urmează redirecționarea și nu afișează conținutul răspunsului. `curl` arată tot ([Lab 10.3](Lab10.3-Sesiuni-si-autentificare)):

```bash
curl -i localhost/admin/produs-nou.php
```

```text
HTTP/1.1 302 Found
...
Location: login.php

```

Doar antetele: `302`, `Location: login.php` și nimic după. Nicio bucată din pagina de administrare.

Încercați la fel `rezervari.php`, `produse.php`, `produs-modifica.php?id=1`.

> [!IMPORTANT]
> Tema 2, cerința P4: captura e exact `curl -i` pe o pagină de administrare, fără autentificare. Trebuie să se vadă `302`, `Location:` și **niciun** conținut din pagină.

## 3. Experiment: o pagină uitată

Pe o aplicație adevărată, paginile de administrare se adaugă una câte una, în luni diferite. E ușor să uitați paza într-una.

În `admin/produs-sterge.php`, ștergeți rândul `require '../parti/doar-admin.php';`. Ieșiți din panou. Apoi, din terminal, fără nicio autentificare:

```bash
curl -i -d "id=9" localhost/admin/produs-sterge.php
```

**Predicție:** ce se întâmplă cu produsul 9, Apa plată?

<details>
<summary>Ce se întâmplă</summary>

```text
HTTP/1.1 302 Found
Location: produse.php
```

Pare o redirecționare spre panou, dar uitați-vă în meniu: **apa a dispărut**. Pagina a șters produsul, apoi a trimis la listă. Abia lista, care are paza, v-ar fi cerut autentificarea.

Paza nu se moștenește: un fișier din `admin/` nu e protejat pentru că stă în `admin/`, ci pentru că începe cu `require '../parti/doar-admin.php'`. Fiecare pagină se verifică singură.

</details>

Puneți rândul la loc și adăugați apa din nou, din panou (Băuturi reci, 7 lei).

Verificați toate paginile dintr-o singură comandă:

```bash
grep -L "doar-admin" ~/site/admin/*.php
```

`grep -L` afișează fișierele care **nu** conțin textul. Trebuie să rămână doar `login.php` și `iesire.php`: singurele pagini care trebuie să meargă și fără autentificare.

> **Întrebare:** și `iesire.php` fără autentificare: e o problemă?

<details>
<summary>Răspuns</summary>

Nu. Pagina doar golește sesiunea. Cine nu e autentificat nu are ce pierde.

</details>

## 4. Experiment: contul șters

Autentificați-vă ca `mihai` într-o fereastră privată. Apoi, în terminalul MySQL:

```sql
DELETE FROM utilizatori WHERE nume_utilizator = 'mihai';
```

Mihai a plecat. Reîncărcați panoul în fereastra privată.

**Predicție:** Mihai mai are acces?

<details>
<summary>Ce se întâmplă</summary>

Da, până iese din panou sau până expiră sesiunea. `doar-admin.php` verifică doar că sesiunea are un `utilizator_id`, nu și că utilizatorul mai există. Verificarea completă e provocarea 2 a acestui laborator.

</details>

Refaceți contul: `php ~/adauga-utilizator.php`, `mihai`, `Cafea-Mihai-2026`.

## Checkpoint

* Ce verifică acum `doar-admin.php`?
* Ce trebuie să arate `curl -i` pe o pagină de administrare, fără autentificare?
* De ce n-a protejat-o pe `produs-sterge.php` faptul că stă în folderul `admin/`?
* Ce face `grep -L`? Ce fișiere trebuie să afișeze?
* De ce mai are acces un utilizator șters?

**Pasul următor:** [4. De la cafenea la Tema 2](Lab18.4-De-la-cafenea-la-Tema-2)
