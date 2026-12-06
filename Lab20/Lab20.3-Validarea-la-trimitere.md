# 3. Validarea la trimitere

**Obiectiv:** scrieți o funcție care verifică un formular întreg după o listă de reguli, în timp ce vizitatorul scrie și la trimitere, și opriți trimiterea când datele sunt greșite.

## 1. De la un câmp la toate

Codul pentru telefon din pagina 2 e bun, dar pentru șase câmpuri l-ați scrie de șase ori. Ce diferă de la un câmp la altul e doar **regula**. Restul (`blur`, `input`, `atins`, mesajul) e la fel.

Ideea: o funcție generală primește formularul și un obiect cu câte o regulă pentru fiecare câmp. O regulă e o funcție care primește valoarea și întoarce mesajul de eroare, sau `''` dacă valoarea e bună.

Ștergeți din `site.js` codul pentru telefon din pagina 2, de la `// Lab 20: telefonul...` până la sfârșitul blocului `if (campTelefon)`. Păstrați funcția `arataEroare`.

## 2. Funcția generală

```js
// Lab 20: verifică un formular după un set de reguli, câmp cu câmp.
// reguli = { idCamp: function (valoare) { return 'mesajul de eroare' sau ''; } }
function activeazaValidarea(formular, reguli) {
    // Mesajele noastre le înlocuiesc pe cele ale browserului
    formular.noValidate = true;

    for (const id in reguli) {
        const camp = formular.querySelector('#' + id);

        // După ce vizitatorul a părăsit câmpul o dată, verificăm la fiecare tastă
        camp.addEventListener('blur', function () {
            camp.dataset.atins = 'da';
            arataEroare(camp, reguli[id](camp.value));
        });
        camp.addEventListener('input', function () {
            if (camp.dataset.atins === 'da') {
                arataEroare(camp, reguli[id](camp.value));
            }
        });
    }

    formular.addEventListener('submit', function (eveniment) {
        let primulGresit = null;
        for (const id in reguli) {
            const camp = formular.querySelector('#' + id);
            camp.dataset.atins = 'da';
            const eroare = reguli[id](camp.value);
            arataEroare(camp, eroare);
            if (eroare !== '' && primulGresit === null) {
                primulGresit = camp;
            }
        }
        if (primulGresit !== null) {
            eveniment.preventDefault();
            primulGresit.focus();
        }
    });
}
```

| Cod | Ce face |
| --- | ------- |
| `formular.noValidate = true` | oprește bulele browserului. Fără JavaScript, rămân: `required`, `pattern`, `min`, `max` din HTML lucrează în continuare |
| `for (const id in reguli)` | trece prin numele regulilor: `'nume'`, `'telefon'`... Ca `foreach ($reguli as $id => ...)` |
| `reguli[id](camp.value)` | ia regula câmpului și o apelează cu valoarea lui |
| `'submit'` | evenimentul trimiterii formularului |
| `eveniment.preventDefault()` | **oprește** trimiterea. Fără el, formularul ar pleca oricum, cu erori cu tot |
| `primulGresit.focus()` | duce cursorul în primul câmp greșit, ca vizitatorul să nu-l caute |
| `camp.dataset.atins = 'da'` la trimitere | după trimitere, toate câmpurile se verifică la fiecare tastă: o eroare dispare imediat ce e corectată |

## 3. Regulile rezervării

Regulile sunt cele din `rezerva.php` ([Lab 9.3](Lab9.3-Validare-pe-server)), scrise în JavaScript:

```js
// Lab 20: data de azi, după calendarul vizitatorului, în formatul 2026-12-07
function dataDeAzi() {
    const acum = new Date();
    const luna = String(acum.getMonth() + 1).padStart(2, '0');
    const zi = String(acum.getDate()).padStart(2, '0');
    return `${acum.getFullYear()}-${luna}-${zi}`;
}

// Lab 20: regulile formularului de rezervare, aceleași ca în rezerva.php
const formularRezervare = document.querySelector('#formular-rezervare');
if (formularRezervare) {
    activeazaValidarea(formularRezervare, {
        nume: function (valoare) {
            if (valoare.trim() === '') {
                return 'Scrieți numele.';
            }
            return valoare.trim().length > 100 ? 'Numele poate avea cel mult 100 de caractere.' : '';
        },
        telefon: function (valoare) {
            return /^0[0-9]{9}$/.test(valoare) ? '' : 'Telefonul are 10 cifre și începe cu 0, de exemplu 0722123456.';
        },
        email: function (valoare) {
            if (valoare === '') {
                return '';
            }
            return /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(valoare) ? '' : 'Adresa de e-mail nu pare corectă.';
        },
        data: function (valoare) {
            if (valoare === '') {
                return 'Alegeți data.';
            }
            return valoare < dataDeAzi() ? 'Alegeți o dată de azi încolo.' : '';
        },
        ora: function (valoare) {
            if (valoare === '') {
                return 'Alegeți ora.';
            }
            return valoare < '07:30' || valoare > '19:30' ? 'Rezervăm între 07:30 și 19:30.' : '';
        },
        persoane: function (valoare) {
            const numar = Number(valoare);
            if (valoare === '' || !Number.isInteger(numar) || numar < 1 || numar > 10) {
                return 'Între 1 și 10 persoane.';
            }
            return '';
        },
    });
}
```

| Cod | De ce |
| --- | ----- |
| `getMonth() + 1` | lunile încep de la 0: ianuarie e 0 |
| `padStart(2, '0')` | `'7'` devine `'07'`, ca datele să se compare corect ca text, ca în PHP |
| `valoare < dataDeAzi()` | datele `an-lună-zi` se compară ca text, la fel ca în [Lab 9.3](Lab9.3-Validare-pe-server) |
| `Number(valoare)` | câmpul dă text. `Number('3')` e 3, `Number('abc')` e `NaN`, „nu e număr” |
| `Number.isInteger(...)` | `2.5` persoane nu e o valoare bună |
| regula de e-mail | doar forma generală: ceva, `@`, ceva, `.`, ceva. Verificarea completă o face `filter_var` pe server |

Obiectul `{ nume: function ..., telefon: function ... }` e ca un tablou asociativ PHP, cu funcții ca valori.

## 4. Încercați

1. Trimiteți formularul gol: șase mesaje, iar cursorul ajunge în **Nume**.
2. Scrieți numele: mesajul lui dispare imediat.
3. Alegeți o dată de ieri, ora 06:00, 12 persoane: câte un mesaj pentru fiecare.
4. Corectați tot și trimiteți: ajungeți la pagina de mulțumire.

## 5. Experiment: aceleași reguli, de două ori

Regulile sunt acum scrise de două ori: în `rezerva.php` și în `site.js`.

> **Întrebare:** cafeneaua începe să primească rezervări pentru grupuri de 12 persoane. Ce se întâmplă dacă schimbați regula doar în PHP? Dar doar în JavaScript?

<details>
<summary>Răspuns</summary>

* **Doar în PHP:** JavaScript-ul oprește formularul la 11 persoane, deși serverul l-ar primi. Clienții nu pot face rezervarea.
* **Doar în JavaScript:** formularul pleacă, iar serverul îl refuză cu `422`. Clientul vede pagina de erori a serverului.

Regulile trebuie ținute la fel în ambele locuri. JavaScript-ul e pentru confortul vizitatorului: află imediat ce a greșit. Serverul e cel care decide.

</details>

## Checkpoint

* Ce primește funcția `activeazaValidarea`? Ce e o regulă?
* Ce face `formular.noValidate = true`? Ce se întâmplă fără JavaScript?
* Ce face `eveniment.preventDefault()` la `submit`?
* De ce trebuie `padStart` la data de azi?
* De ce regulile din JavaScript trebuie să fie aceleași cu cele din PHP?

**Pasul următor:** [4. Formularul de produs](Lab20.4-Formularul-de-produs)
