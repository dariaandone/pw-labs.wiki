# 4. Ce nu poate face un server static

**Obiectiv:** descoperiți ce lipsește unui server care doar trimite fișiere și ce veți învăța în laboratoarele următoare.

În patru laboratoare, serverul vostru a învățat multe: mai multe site-uri, proxy, parole, HTTPS, cache. Toate au un lucru în comun: serverul trimite **fișiere care există deja**. Un astfel de server se numește **server static**.

## 1. Un formular de contact

Creați o pagină cu un formular:

```bash
sudo nano /var/www/html/contact.html
```

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Contact</title>
</head>
<body>
    <h1>Scrieți-ne</h1>
    <form action="/multumim.html" method="get">
        <p>Nume: <input name="nume"></p>
        <p>Mesaj: <input name="mesaj"></p>
        <button>Trimite</button>
    </form>
</body>
</html>
```

Și pagina la care duce formularul:

```bash
echo '<h1>Mulțumim pentru mesaj!</h1>' | sudo tee /var/www/html/multumim.html
```

Nu este nevoie să înțelegeți acum codul formularului. Îl veți învăța în laboratorul de HTML.

## 2. Trimiteți un mesaj

Accesați `http://IP:PORT_SITE/contact.html`, completați numele și mesajul și apăsați **Trimite**.

Apare pagina de mulțumire. Priviți bara de adrese:

```text
http://IP:PORT_SITE/multumim.html?nume=Ana&mesaj=Salut
```

Datele au fost puse în adresă, după `?`.

## 3. Unde a ajuns mesajul?

```bash
sudo tail -n 3 /var/log/nginx/access.log
```

Mesajul a ajuns la server, dar singurul loc în care există este jurnalul. Nginx a trimis pagina `multumim.html`, aceeași pentru toată lumea, și a ignorat complet datele.

> **Întrebare:** Ce ar trebui să se întâmple cu un mesaj trimis printr-un formular de contact? Ce program ar trebui să facă asta?

## 4. Altă metodă de trimitere

Formularele trimit de obicei datele cu metoda `POST`, care nu le pune în adresă. Încercați:

```bash
curl -i -X POST -d "nume=Ana&mesaj=Salut" localhost/multumim.html
```

```text
HTTP/1.1 405 Not Allowed
```

Nginx nu știe ce să facă cu datele trimise prin `POST` către un fișier, așa că refuză cererea.

## 5. Ce mai lipsește

Gândiți-vă la un site pe care îl folosiți zilnic. Câte dintre lucrurile de mai jos le poate face serverul vostru?

| Funcție                                         | Server static? |
| ----------------------------------------------- | -------------- |
| Afișează aceeași pagină pentru toată lumea      | Da             |
| Afișează ora exactă a momentului în care accesați pagina | ?     |
| Salvează un mesaj trimis printr-un formular     | ?              |
| Afișează „Bună, Ana!” după autentificare        | ?              |
| Afișează produsele dintr-o bază de date         | ?              |
| Reacționează la un clic fără să reîncarce pagina | ?             |

Pentru toate rândurile cu „?”, serverul are nevoie de ajutor.

## Ce urmează

Răspunsurile vin în laboratoarele următoare:

```mermaid
flowchart LR
    A[HTML și CSS<br>pagini și formulare] --> B[PHP<br>răspunsuri generate]
    B --> C[MySQL<br>date salvate]
    C --> D[PHP și MySQL<br>împreună]
    D --> E[JavaScript<br>reacții în browser]
    E --> F[Aplicația web]
```

* **HTML și CSS:** veți învăța să scrieți paginile și formularele pe care serverul le trimite.
* **PHP:** serverul nu va mai trimite doar fișiere existente, ci va genera răspunsul în momentul cererii. Nginx va trimite cererea către PHP, exact cum a trimis-o către Apache în Laboratorul 2.
* **MySQL:** datele, cum ar fi mesajele din formular, vor fi păstrate într-o bază de date.
* **JavaScript:** pagina va putea reacționa în browser, fără o cerere nouă la server.

Tot ce ați configurat până acum rămâne valabil: HTTPS, parole, cache, jurnale. Doar conținutul nu va mai fi fix.

**Înapoi la:** [Pagina principală](Home)
