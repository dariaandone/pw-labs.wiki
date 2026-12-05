# 2. Cookie-uri

**Obiectiv:** înțelegeți cum un site „își amintește” de un vizitator, salutați clientul pe nume și demonstrați de ce un cookie nu poate dovedi cine este cineva.

## 1. Cereri independente

Rulați de două ori:

```bash
curl -s localhost/ | grep -i "suntem"
curl -s localhost/ | grep -i "suntem"
```

Pentru server, cele două cereri sunt **complet independente**: a doua nu are nicio legătură cu prima. La fel și cererile din browser: serverul nu are de unde să știe că pagina principală și meniul au fost cerute de aceeași persoană.

Totuși, site-urile vă țin minte coșul de cumpărături, limba aleasă, contul. Cum?

## 2. Cookie-ul

Serverul îi cere browserului să țină minte o valoare și să i-o trimită înapoi la fiecare cerere:

```mermaid
sequenceDiagram
    participant B as Browser
    participant S as Server
    B->>S: POST /rezerva.php
    S->>B: 302 + Set-Cookie: nume=Ana
    Note over B: păstrează nume=Ana
    B->>S: GET /index.php + Cookie: nume=Ana
    S->>B: „Bună, Ana!”
```

Valoarea se numește **cookie**. Serverul o trimite în antetul `Set-Cookie`, browserul o trimite înapoi în antetul `Cookie`, la fiecare cerere către același site.

## 3. Salvarea numelui într-un cookie

În `rezerva.php`, chiar înainte de `header('Location: multumim.php');`:

```php
// Lab 10: ținem minte numele vizitatorului 30 de zile, ca să-l salutăm
setcookie('nume', $nume, time() + 30 * 24 * 3600);
```

| Parametru | Ce înseamnă |
| --------- | ----------- |
| `'nume'` | numele cookie-ului |
| `$nume` | valoarea |
| `time() + 30 * 24 * 3600` | până când e valabil: acum plus 30 de zile, în secunde. Fără el, cookie-ul dispare când închideți browserul |

`setcookie`, ca și `header`, adaugă un **antet** la răspuns. Antetele pleacă înaintea conținutului, deci trebuie apelată înainte să afișați ceva.

În pagina principală, `index.php`, sub `<h1>`:

```php
<?php if (isset($_COOKIE['nume'])): ?>
        <p>Bună, <?= e($_COOKIE['nume']) ?>! Ne bucurăm să vă vedem din nou.</p>
<?php endif; ?>
```

`$_COOKIE` e încă un tablou ca `$_GET` și `$_POST`, cu cookie-urile primite de la browser.

Faceți o rezervare, apoi mergeți la **Acasă**.

## 4. Unde e cookie-ul?

Deschideți DevTools:

1. **Network**, bifați **Preserve log**, apoi faceți încă o rezervare. Dați clic pe cererea `rezerva.php` (cea cu `302`): în **Response Headers**, căutați `Set-Cookie`.
2. Dați clic pe orice cerere de după: în **Request Headers**, căutați `Cookie`.
3. **Application** (în Firefox: **Storage**) → **Cookies** → adresa site-ului: vedeți `nume`, valoarea și data expirării.

Valoarea arată ca `Ana%20Popescu`: spațiul a fost codificat, ca în adresele din [Lab 7.1](Lab7.1-Elementele-formularului). PHP o decodifică singur.

## 5. Experiment: cine controlează cookie-ul?

În **Application → Cookies**, faceți dublu-clic pe valoarea cookie-ului `nume` și schimbați-o în `Director`. Reîncărcați pagina principală.

Apoi, din terminal, fără browser:

```bash
curl -s -b "nume=Primarul" localhost/ | grep "Bună"
```

`-b` trimite un cookie, oricare ar fi el.

**Predicție:** ce salut primiți în fiecare caz?

<details>
<summary>Ce se întâmplă</summary>

„Bună, Director!” și „Bună, Primarul!”. Serverul crede orice valoare primește. Un cookie e păstrat de browser, adică pe calculatorul vizitatorului, iar vizitatorul îl poate schimba oricând, la fel ca adresa sau câmpurile unui formular.

Încercați și un cookie cu HTML: `curl -s -b "nume=<b>X</b>" localhost/ | grep "Bună"`. De aceea salutul folosește `e()`.

</details>

Pentru un salut, nu contează: cine se dă drept altcineva se păcălește singur. Dar pentru panoul de administrare?

## 6. Experiment: protecție cu un cookie

O idee care pare bună: administratorul primește un cookie `admin=da`, iar panoul se deschide doar cu el. Adăugați la începutul lui `admin/rezervari.php`, după `require`:

```php
if (($_COOKIE['admin'] ?? '') !== 'da') {
    http_response_code(403);
    exit('Acces interzis.');
}
```

`exit('...')` afișează textul și oprește programul.

Deschideți panoul: `403`, „Acces interzis.”. Pare protejat.

**Întrebare:** cum ajungeți totuși la lista rezervărilor, fără să modificați codul?

<details>
<summary>Răspuns</summary>

Creați voi cookie-ul. Din terminal:

```bash
curl -s -b "admin=da" localhost/admin/rezervari.php | grep "rezervări,"
```

Sau în DevTools → **Application → Cookies**: dublu-clic pe un rând gol, numele `admin`, valoarea `da`. Reîncărcați: panoul se deschide.

Orice informație pe care o ține browserul o poate scrie și vizitatorul. Ce are nevoie serverul e o dovadă pe care vizitatorul **nu o poate fabrica**.

</details>

Ștergeți cele patru linii adăugate la pasul 6. Le înlocuiți cu o altă protecție în pagina următoare.

> [!NOTE]
> În Uniunea Europeană, pentru cookie-urile care nu sunt necesare funcționării site-ului (de exemplu cele de publicitate), site-ul trebuie să ceară acordul vizitatorului. De aici vin bannerele cu „Acceptați cookie-urile?”.

## Checkpoint

* Ce înseamnă că HTTP „nu are memorie”?
* În ce antet trimite serverul un cookie? În ce antet îl trimite browserul înapoi?
* De ce `setcookie` trebuie apelată înainte de orice afișare?
* Cine poate modifica un cookie? Ce urmează de aici pentru protejarea unei pagini?

**Pasul următor:** [3. Sesiuni și autentificare](Lab10.3-Sesiuni-si-autentificare)
