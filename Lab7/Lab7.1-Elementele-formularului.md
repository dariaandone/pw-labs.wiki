# 1. Elementele unui formular

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** construiți formularul de rezervare al cafenelei, câmp cu câmp, și vedeți exact ce date trimite browserul serverului.

În [Laboratorul 3](Lab3/Lab3.5-Server-static) ați trimis un formular simplu de rezervare și ați văzut că datele ajung doar în jurnalul serverului. Acum îl scrieți corect. În laboratorul de PHP, același formular va salva rezervările pe bune.

## 1. Formularul și primul câmp

Deschideți `rezervare.html`. Înlocuiți comentariul din `main` cu:

```html
<form action="multumim.html" method="get">
    <p>
        <label for="nume">Nume</label>
        <input type="text" id="nume" name="nume">
    </p>

    <button type="submit">Trimite rezervarea</button>
</form>
```

| Element sau atribut | Rol |
| ------------------- | --- |
| `<form>` | containerul formularului |
| `action` | adresa la care se trimit datele |
| `method` | cum se trimit: `get` sau `post` (pagina 3) |
| `<input>` | un câmp; tipul lui îl dă atributul `type` |
| `name` | numele sub care se trimite valoarea câmpului |
| `<label>` | eticheta câmpului; `for` trebuie să fie egal cu `id`-ul câmpului |
| `<button type="submit">` | butonul care trimite formularul |

Dați clic pe **textul** „Nume”, nu pe câmp.

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

Cursorul intră în câmp. Legătura `for` - `id` face eticheta să aparțină câmpului: zona pe care se poate da clic e mai mare (util pe telefon), iar cititoarele de ecran citesc eticheta când ajung la câmp.

</details>

## 2. Trimiteți și citiți adresa

Scrieți `Ana Popescu` și trimiteți. Uitați-vă la bara de adrese a paginii `multumim.html`:

```text
http://IP:PORT_SITE/multumim.html?nume=Ana+Popescu
```

După `?` urmează datele: `nume` (din atributul `name`) și valoarea scrisă. Spațiul a devenit `+`. Încercați și cu `Ioana Rădulescu`: ce devine `ă`?

Uitați-vă și în jurnal:

```bash
sudo tail -n 3 /var/log/nginx/access.log
```

## 3. Restul câmpurilor

Adăugați câmpurile de mai jos, **înainte** de buton. Pentru fiecare: un `p` cu `label` și câmp, iar `for`, `id` și `name` cu aceeași valoare.

| Etichetă | `type` | `id` și `name` |
| -------- | ------ | -------------- |
| Telefon | `tel` | `telefon` |
| E-mail | `email` | `email` |
| Data | `date` | `data` |
| Ora | `time` | `ora` |
| Număr de persoane | `number` | `persoane` |

Deschideți pagina și pe telefon sau în modul telefon din DevTools. Dați clic pe fiecare câmp.

**Predicție:** de ce ar conta tipul câmpului, dacă oricum se scrie text în el?

<details>
<summary>Ce se întâmplă</summary>

Fiecare tip schimbă modul de completare: `date` deschide un calendar, `time` un selector de oră, `number` are săgeți, iar pe telefon `tel` deschide tastatura numerică și `email` o tastatură cu `@`. În plus, browserul poate verifica valoarea, cum veți vedea în pagina următoare.

</details>

## 4. Alegeri: radio, listă, căsuță

Unele răspunsuri se aleg, nu se scriu. Adăugați, tot înainte de buton:

```html
<fieldset>
    <legend>Unde doriți să stați?</legend>
    <label><input type="radio" name="zona" value="interior" checked> Înăuntru</label>
    <label><input type="radio" name="zona" value="terasa"> Pe terasă</label>
</fieldset>

<p>
    <label for="ocazie">Ocazie</label>
    <select id="ocazie" name="ocazie">
        <option value="">Nicio ocazie anume</option>
        <option value="aniversare">Aniversare</option>
        <option value="afaceri">Întâlnire de afaceri</option>
    </select>
</p>

<p>
    <label for="mesaj">Mesaj</label>
    <textarea id="mesaj" name="mesaj" rows="4"></textarea>
</p>

<p>
    <label><input type="checkbox" name="newsletter" value="da"> Vreau să primesc oferta săptămânii pe e-mail</label>
</p>
```

| Element | Când îl folosiți |
| ------- | ---------------- |
| `type="radio"` | o singură alegere din câteva variante, toate vizibile. Butoanele radio cu același `name` formează un grup: alegerea unuia îl deselectează pe celălalt |
| `fieldset` + `legend` | grupează câmpurile care țin de aceeași întrebare |
| `select` + `option` | o alegere din mai multe variante, într-o listă care se deschide |
| `textarea` | text pe mai multe rânduri |
| `type="checkbox"` | da sau nu, independent de restul |

Aici `label` e scris **în jurul** câmpului, fără `for`. E o altă formă, la fel de corectă.

## 5. Experiment: ce se trimite?

Completați tot formularul, **fără** să bifați căsuța newsletter-ului, și trimiteți. Citiți adresa primită.

**Predicții:**

1. Ce valoare se trimite pentru `zona`: textul „Pe terasă” sau altceva?
2. Apare `newsletter` în adresă?

Apoi trimiteți din nou, cu căsuța bifată.

<details>
<summary>Ce se întâmplă</summary>

1. Se trimite `zona=terasa`: valoarea din `value`, nu textul afișat. La `select` la fel: `ocazie=aniversare`.
2. O căsuță nebifată **nu se trimite deloc**. Bifată, se trimite `newsletter=da`. Serverul deduce „nu” din lipsa ei.

</details>

## 6. Experiment: câmpul fără nume

Ștergeți atributul `name` de la câmpul telefonului. Completați și trimiteți.

**Predicție:** apare telefonul în adresă?

<details>
<summary>Ce se întâmplă</summary>

Nu. Un câmp fără `name` nu se trimite, oricât de completat ar fi. E una dintre cele mai frecvente greșeli în formulare: totul pare în regulă în pagină, dar datele nu ajung niciodată la server.

</details>

Puneți la loc `name="telefon"`.

<details>
<summary>Formularul complet, la finalul acestei pagini</summary>

```html
<form action="multumim.html" method="get">
    <p>
        <label for="nume">Nume</label>
        <input type="text" id="nume" name="nume">
    </p>
    <p>
        <label for="telefon">Telefon</label>
        <input type="tel" id="telefon" name="telefon">
    </p>
    <p>
        <label for="email">E-mail</label>
        <input type="email" id="email" name="email">
    </p>
    <p>
        <label for="data">Data</label>
        <input type="date" id="data" name="data">
    </p>
    <p>
        <label for="ora">Ora</label>
        <input type="time" id="ora" name="ora">
    </p>
    <p>
        <label for="persoane">Număr de persoane</label>
        <input type="number" id="persoane" name="persoane">
    </p>

    <fieldset>
        <legend>Unde doriți să stați?</legend>
        <label><input type="radio" name="zona" value="interior" checked> Înăuntru</label>
        <label><input type="radio" name="zona" value="terasa"> Pe terasă</label>
    </fieldset>

    <p>
        <label for="ocazie">Ocazie</label>
        <select id="ocazie" name="ocazie">
            <option value="">Nicio ocazie anume</option>
            <option value="aniversare">Aniversare</option>
            <option value="afaceri">Întâlnire de afaceri</option>
        </select>
    </p>
    <p>
        <label for="mesaj">Mesaj</label>
        <textarea id="mesaj" name="mesaj" rows="4"></textarea>
    </p>
    <p>
        <label><input type="checkbox" name="newsletter" value="da"> Vreau să primesc oferta săptămânii pe e-mail</label>
    </p>

    <button type="submit">Trimite rezervarea</button>
</form>
```

</details>

## Checkpoint

* Ce rol are atributul `name`? Dar `id`?
* Cum legați o etichetă de câmpul ei? De ce contează?
* Ce se trimite pentru un buton radio: textul afișat sau `value`?
* Ce se trimite pentru o căsuță nebifată?

**Pasul următor:** [2. Validare în browser](Lab7/Lab7.2-Validare)
