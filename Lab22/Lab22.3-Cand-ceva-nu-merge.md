# 3. Când ceva nu merge

**Obiectiv:** faceți codul cu `fetch` să se poarte corect când serverul răspunde cu o eroare sau nu răspunde deloc.

## 1. Experiment: MySQL oprit

Opriți MySQL:

```bash
sudo service mysql stop
```

Alegeți o altă dată în formularul de rezervare.

**Predicție:** ce vede vizitatorul?

<details>
<summary>Ce se întâmplă</summary>

Mesajul rămâne „Verificăm locurile libere...”, pentru totdeauna. În **Console**, cu roșu:

```text
GET http://.../api/ocupare.php?zi=... 503 (Service Unavailable)
Uncaught (in promise) SyntaxError: Unexpected token 'S', "Site-ul nu"... is not valid JSON
```

Serverul a răspuns cu `503` și textul din `db()`, „Site-ul nu este disponibil acum...” ([Lab 15.4](Lab15.4-Erori-si-fisiere-ascunse)). Codul nu s-a uitat la cod, a încercat să citească textul ca JSON și s-a oprit cu eroare, înainte să schimbe mesajul.

</details>

`fetch` **nu** consideră un `503` sau un `404` o eroare: a primit un răspuns, deci și-a făcut treaba. Verificarea codului e treaba voastră.

## 2. `ok` și `try`

Înlocuiți, în `arataLocurileLibere`, tot ce e după `locuriLibere.textContent = 'Verificăm locurile libere...';` cu:

```js
        try {
            const raspuns = await fetch('/api/ocupare.php?zi=' + encodeURIComponent(campData.value));
            if (!raspuns.ok) {
                throw new Error('Serverul a răspuns cu ' + raspuns.status);
            }
            const date = await raspuns.json();
            locuriLibere.textContent =
                `Mai sunt ${date.interior.libere} locuri înăuntru și ${date.terasa.libere} pe terasă.`;
        } catch (eroare) {
            console.log(eroare);
            locuriLibere.textContent = 'Nu am putut verifica locurile libere. Puteți trimite rezervarea oricum.';
        }
```

| Cod | Ce face |
| --- | ------- |
| `if (!raspuns.ok)` | orice cod în afara lui 200–299 |
| `throw new Error(...)` | „aruncă” o eroare: codul sare direct în `catch` |
| `catch (eroare)` | prinde orice eroare din `try`: codul greșit, JSON-ul stricat, rețeaua căzută |
| `console.log(eroare)` | detaliile, pentru voi, în consolă. Vizitatorul primește o propoziție |

E aceeași idee ca `try`/`catch` din `db()`: detaliile pentru programator, un mesaj clar pentru om.

Alegeți altă dată, cu MySQL încă oprit: apare mesajul nou. Vizitatorul știe că verificarea nu a mers și că poate continua.

Porniți MySQL la loc:

```bash
sudo service mysql start
```

## 3. Experiment: fără rețea

DevTools → **Network** → lista **No throttling** → **Offline**. Alegeți altă dată.

**Predicție:** prinde `catch` și această situație?

<details>
<summary>Ce se întâmplă</summary>

Da. De data aceasta nu există niciun răspuns, deci `fetch` însuși dă eroarea `TypeError: Failed to fetch`. Ajunge tot în `catch`.

Puneți la loc **No throttling**.

</details>

## 4. Experiment: rețea lentă

**Network** → **Slow 3G** (sau **3G**). Alegeți o dată și urmăriți mesajul.

<details>
<summary>Ce se întâmplă</summary>

„Verificăm locurile libere...” stă câteva secunde, apoi apare rezultatul. Fără mesajul de așteptare, vizitatorul ar crede că nu se întâmplă nimic. Pe telefon, pe o rețea slabă, așa arată adesea internetul.

Puneți la loc **No throttling**.

</details>

## 5. Regula

Orice cerere `fetch` poate:

1. să reușească (`ok`);
2. să primească un răspuns de eroare (`!ok`): `400`, `401`, `404`, `500`, `503`;
3. să nu primească niciun răspuns: rețea căzută, server oprit.

Codul vostru trebuie să facă ceva rezonabil în toate trei cazurile. „Rezonabil” aici: formularul rămâne folosibil. Verificarea locurilor e un ajutor, nu o condiție a rezervării.

## Checkpoint

* De ce nu dă `fetch` eroare la un răspuns `503`?
* Ce face `throw`? Unde ajunge codul după el?
* Ce cazuri prinde `catch`?
* Ce vede vizitatorul și ce vedeți voi, când serverul nu merge?
* Cum încercați comportamentul pe o rețea lentă?

**Pasul următor:** [4. Disponibilitatea din panou](Lab22.4-Disponibilitatea-din-panou)
