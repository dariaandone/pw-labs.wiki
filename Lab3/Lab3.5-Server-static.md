# 5. Ce nu poate face un server static

**Obiectiv:** descoperiți ce lipsește unui server care doar trimite fișiere și ce componente are o aplicație web.

## Problema

Proprietarul unei cafenele vă cere:

> „Vreau ca clienții să poată face rezervări din site. Vreau să văd lista rezervărilor în panoul de administrare. Și pe pagina principală să scrie «Bună, Ana!» dacă Ana are cont.”

> **Întrebare:** Ce poate face serverul vostru din toate acestea, cu tot ce ați configurat până acum?

Serverul vostru trimite **fișiere care există deja**: aceeași pagină pentru oricine o cere. Un astfel de server se numește **server static**.

## Experiment: un formular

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

**Predicție:** după ce trimiteți formularul, unde vor ajunge numele și ora?

Accesați `http://IP:PORT_SITE/rezervare.html`, completați și trimiteți. Apoi investigați:

* Ce apare în bara de adrese?
* Ce apare în `sudo tail -n 3 /var/log/nginx/access.log`?
* Unde mai există datele trimise, în afară de jurnal?

Formularele trimit de obicei datele prin metoda `POST`, care nu le pune în adresă:

```bash
curl -i -X POST -d "nume=Ana&ora=19" localhost/multumim.html
```

Ce cod primiți? Ce credeți că înseamnă?

## Ce lipsește

Completați tabelul:

| Funcție                                               | Server static? | Ce ar trebui să existe în plus? |
| ----------------------------------------------------- | -------------- | ------------------------------- |
| Aceeași pagină pentru toată lumea                     | Da             | nimic                           |
| Ora exactă a momentului în care accesați pagina       |                |                                 |
| Salvarea unei rezervări                               |                |                                 |
| Lista tuturor rezervărilor, în panoul de administrare |                |                                 |
| „Bună, Ana!” după autentificare                       |                |                                 |

## Arhitectura unei aplicații web

<details>
<summary>Cum arată un site care poate face toate acestea</summary>

```mermaid
flowchart LR
    A[Browser<br>HTML, CSS, JavaScript] --> B[Server web<br>Nginx]
    B -->|fișiere statice| A
    B -->|cereri dinamice| C[Aplicație<br>PHP]
    C <--> D[(Bază de date<br>MySQL)]
```

* **Nginx** rămâne în față: livrează fișierele statice și trimite restul mai departe, către aplicație. HTTPS, parolele și limitele configurate în acest laborator rămân ale lui.
* **Aplicația** generează răspunsul în momentul cererii: citește datele trimise și decide ce să afișeze.
* **Baza de date** păstrează rezervările și conturile între vizite.

</details>

## Checkpoint

* Cine generează HTML-ul unei pagini dinamice?
* Cine păstrează datele între două vizite?
* De ce Nginx singur nu e suficient pentru o aplicație?

## Ce urmează

```mermaid
flowchart LR
    A[HTML și CSS] --> B[PHP]
    B --> C[MySQL]
    C --> D[JavaScript]
    D --> E[Aplicația web]
```

Fiecare laborator adaugă una dintre piesele din schemă. Serverul configurat de voi rămâne baza pe care rulează toate.

**Pasul următor:** [Provocări opționale](Lab3/Lab3-Provocari)
