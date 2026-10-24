# 5. Ce nu poate face un server static

**Obiectiv:** descoperiți ce lipsește unui server care doar trimite fișiere și ce componente are o aplicație web.

## Problema

Proprietarul unei cafenele vă cere:

> „Clienții trebuie să poată face rezervări din site. Vreau să văd lista rezervărilor în panoul de administrare. Și pe pagina principală să scrie «Buna, Ana!» dacă Ana are cont.”

Până acum ați configurat un server care trimite pagini. Cererea proprietarului îi cere mai mult: să primească date de la clienți și să le păstreze. Vedem mai jos de ce nu ajunge ce ați construit.

## Experiment: un formular

Prima cerință este ca clienții să trimită rezervări. Să vedem ce se întâmplă cu datele de la un formular.

Creați o pagină cu un formular de rezervare:

```bash
sudo nano /var/www/html/rezervare.html
```

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Rezervare</title>
</head>
<body>
    <h1>Rezervati o masa</h1>
    <form action="/multumim.html" method="get">
        <p>Nume: <input name="nume"></p>
        <p>Ora: <input name="ora"></p>
        <button>Trimite</button>
    </form>
</body>
</html>
```

```bash
echo '<h1>Multumim pentru rezervare!</h1>' | sudo tee /var/www/html/multumim.html
```

Codul formularului îl veți învăța în laboratorul de HTML.

Formularul de mai sus folosește metoda `GET`: browserul adaugă datele la sfârșitul adresei, după semnul `?`, și cere pagina `multumim.html`.

**Predicție:** după ce trimiteți formularul, unde vor ajunge numele și ora?

Accesați `http://IP:PORT_SITE/rezervare.html`, completați și trimiteți. Apoi investigați:

* Ce apare în bara de adrese?
* Ce apare în `sudo tail -n 3 /var/log/nginx/access.log`?
* Unde mai există datele trimise, în afară de jurnal?

<details>
<summary>Verificați răspunsurile</summary>

* **Bara de adrese:** `.../multumim.html?nume=Ana&ora=19`. Datele sunt chiar în adresă, deci oricine vede adresa le vede.
* **Jurnalul:** aceeași adresă, cu tot cu `?nume=Ana&ora=19`. Nginx notează fiecare cerere exact cum a primit-o.
* **Alte locuri:** în istoricul browserului și în orice link copiat din bara de adrese.
* **Concluzie:** datele au ajuns doar la Nginx, care le-a scris în jurnal și le-a ignorat. Pagina `multumim.html` este aceeași pentru oricine, deci rezervarea nu a fost salvată nicăieri.

</details>

Formularele trimit de obicei datele prin metoda `POST`, care le pune în corpul cererii, nu în adresă:

```bash
curl -i -X POST -d "nume=Ana&ora=19" localhost/multumim.html
```

| Parte                | Ce înseamnă                                                                                      |
| -------------------- | ------------------------------------------------------------------------------------------------ |
| `-i`                 | afișează și antetele răspunsului, nu doar conținutul (aici ne interesează codul de stare)        |
| `-X POST`            | trimite cererea cu metoda `POST`, în loc de `GET`                                                |
| `-d "nume=Ana&ora=19"` | datele trimise în corpul cererii, ca perechi `nume=valoare` separate prin `&`, ca într-un formular |
| `localhost/multumim.html` | adresa căreia îi trimitem cererea                                                           |

Ce cod primiți? Ce credeți că înseamnă?

<details>
<summary>Verificați răspunsul</summary>

Primiți `405 Not Allowed`. Un server static știe doar să *citească* fișiere (`GET`). Metoda `POST` înseamnă „primește aceste date și fă ceva cu ele", iar Nginx singur nu are ce să facă: nu are o aplicație care să le salveze. De aceea este nevoie de o aplicație în spatele lui.

</details>

## Ce lipsește

Serverul vostru trimite **fișiere care există deja**: aceeași pagină pentru oricine o cere. Un astfel de server se numește **server static**.

## Arhitectura unei aplicații web

<details>
<summary>Cum arată un site care poate face toate acestea</summary>

```mermaid
flowchart LR
    A[Browser<br>HTML, CSS, JavaScript]
    B[Server web<br>Nginx]
    C[Aplicație<br>PHP]
    D[(Bază de date<br>MySQL)]

    A -->|"1. cerere (orice pagină)"| B
    B -->|"2a. fișier static: îl trimite direct"| A
    B -->|"2b. cerere dinamică: o trimite mai departe"| C
    C -->|"3. citește / salvează date"| D
    D -->|"4. date"| C
    C -->|"5. pagina generată"| B
    B -->|"6. răspuns"| A
```

Toate cererile ajung întâi la Nginx. Drumul depinde de ce se cere:

* **Fișier static** (o imagine, `index.html`): Nginx îl trimite singur, pașii 1 și 2a.
* **Pagină dinamică** (o rezervare, „Bună, Ana!”): pașii 1, 2b, 3, 4, 5, 6. Răspunsul se întoarce tot prin Nginx, nu direct de la aplicație.

Rolul fiecărei piese:

* **Nginx** rămâne în față: livrează fișierele statice și trimite restul mai departe, către aplicație. HTTPS, parolele și limitele configurate în acest laborator rămân ale lui.
* **Aplicația** generează răspunsul în momentul cererii: citește datele trimise și decide ce să afișeze.
* **Baza de date** păstrează rezervările și conturile între vizite. Doar aplicația vorbește cu ea, browserul nu ajunge niciodată direct la ea.

</details>


## Ce urmează

```mermaid
flowchart LR
    A[HTML și CSS] --> B[PHP]
    B --> C[MySQL]
    C --> D[JavaScript]
    D --> E[Aplicația web]
```

Fiecare laborator adaugă una dintre piesele din schemă. Serverul configurat de voi rămâne baza pe care rulează toate.

**Pasul următor:** [Provocări opționale](Lab3-Provocari)

**Laboratorul următor:** [Laborator 4: Pregătire](Lab4.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
