# 2. Validare în browser

> [!IMPORTANT]
> **Lucru manual.** Scrieți codul fără AI.

**Obiectiv:** faceți browserul să verifice datele înainte de trimitere și demonstrați că această verificare **nu** protejează serverul.

## 1. Formularul gol

Deschideți `rezervare.html` și apăsați **Trimite rezervarea** fără să completați nimic.

Formularul pleacă, iar cafeneaua primește o rezervare fără nume, fără telefon și fără oră. Proprietarul nu are ce face cu ea.

## 2. Câmpuri obligatorii

Adăugați atributul `required` câmpurilor fără de care rezervarea nu are sens:

```html
<input type="text" id="nume" name="nume" required>
```

Faceți la fel pentru `telefon`, `data`, `ora` și `persoane`. E-mailul rămâne opțional.

Încercați din nou să trimiteți formularul gol. Browserul se oprește la primul câmp obligatoriu necompletat și afișează un mesaj, în limba browserului.

## 3. Limite și formate

Browserul poate verifica mai mult decât „e completat sau nu”:

| Atribut | Unde | Exemplu | Ce verifică |
| ------- | ---- | ------- | ----------- |
| `type="email"` | e-mail | | conține `@` și ceva după el |
| `min`, `max` | număr, dată, oră | `min="1" max="10"` | valoarea e între limite |
| `pattern` | text, telefon | `pattern="0[0-9]{9}"` | valoarea respectă un model (o expresie regulată) |
| `maxlength` | text | `maxlength="500"` | cel mult atâtea caractere |
| `title` | orice câmp cu `pattern` | | textul afișat când modelul nu e respectat |

Adăugați:

* la `persoane`: între 1 și 10 persoane;
* la `ora`: între `07:30` și `19:30`;
* la `telefon`: un număr de 10 cifre care începe cu 0, cu un mesaj explicativ;
* la `mesaj`: cel mult 500 de caractere.

<details>
<summary>Soluție</summary>

```html
<input type="tel" id="telefon" name="telefon" required
       pattern="0[0-9]{9}" title="10 cifre, începând cu 0, de exemplu 0722123456">

<input type="time" id="ora" name="ora" required min="07:30" max="19:30">

<input type="number" id="persoane" name="persoane" required min="1" max="10">

<textarea id="mesaj" name="mesaj" rows="4" maxlength="500"></textarea>
```

`0[0-9]{9}` înseamnă: cifra `0`, urmată de exact 9 cifre de la 0 la 9.

</details>

Testați fiecare regulă cu o valoare greșită: 15 persoane, ora 22:00, telefonul `12345`, e-mailul `ana`.

> **Întrebare:** cineva alege o dată din trecut, de exemplu de anul trecut. Puteți împiedica asta doar cu atributele de mai sus? De ce ar fi greu? (Răspunsul vine în laboratorul de JavaScript.)

## 4. Experiment: ocoliți validarea din DevTools

Clic dreapta pe câmpul **Nume** → **Inspect**. În arbore, faceți dublu-clic pe atributul `required` și ștergeți-l. Apăsați **Enter**.

**Predicție:** acum puteți trimite formularul cu numele gol?

Încercați.

<details>
<summary>Ce se întâmplă</summary>

Da. Validarea din browser e scrisă în pagină, iar pagina se află pe calculatorul vizitatorului. El o poate modifica oricum vrea.

</details>

## 5. Experiment: ocoliți complet browserul

Nu e nevoie nici măcar de un browser. În terminal:

```bash
curl -i "localhost/multumim.html?nume=&telefon=abc&persoane=-5&email=nu-e-email"
```

**Predicție:** ce cod de răspuns primiți?

<details>
<summary>Ce se întâmplă</summary>

`200 OK` și pagina de mulțumire. Datele, toate greșite, apar în jurnal exact ca ale unui client real. Serverul nu a văzut niciodată atributele `required`, `min` sau `pattern`: ele există doar în HTML, pentru browser.

</details>

## 6. Ce înseamnă asta

| Validarea din browser | Validarea pe server |
| --------------------- | ------------------- |
| ajută vizitatorul cinstit să nu greșească | protejează aplicația de **orice** date |
| se poate ocoli ușor | nu se poate ocoli: rulează pe serverul vostru |
| e o comoditate | e obligatorie |

Regula de aur a aplicațiilor web: **nu aveți încredere în nimic din ce vine de la browser**. Validarea din HTML rămâne utilă, dar serverul trebuie să verifice totul din nou. Nginx singur nu poate face asta. În laboratorul de PHP veți scrie programul care o face.

## Checkpoint

* Ce face atributul `required`?
* Ce verifică `pattern="0[0-9]{9}"`?
* Numiți două moduri de a trimite date greșite, ocolind validarea din browser.
* De ce validarea trebuie făcută **și** pe server?

**Pasul următor:** [3. GET și POST](Lab7/Lab7.3-GET-si-POST)
