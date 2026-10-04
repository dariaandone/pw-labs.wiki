# 5. Pagina dumneavoastră

**Obiectiv:** creați o pagină proprie pe server și o accesați din browser.

Nginx servește fișierele aflate în folderul:

```text id="0w0gks"
/var/www/html
```

Acesta este folderul din care vom publica paginile site-ului nostru.

## Pașii

### 1. Verificați folderul site-ului

Executați:

```bash id="w7p7ch"
ls -l /var/www/html
```

Ar trebui să vedeți un fișier numit:

```text id="lq7lq7"
index.nginx-debian.html
```

Acesta este fișierul care conține pagina implicită **Welcome to nginx!**.

### 2. Creați propria pagină

Creați un fișier nou:

```bash id="g0s2ps"
sudo nano /var/www/html/index.html
```

Introduceți următorul cod:

```html id="2o6e2e"
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Serverul meu</title>
</head>
<body>
    <h1>Salut din serverul meu!</h1>
    <p>Numele meu este ... și acesta este serverul meu Nginx.</p>
</body>
</html>
```

Înlocuiți `...` cu numele vostru.

Salvați fișierul:

* **Ctrl + O**
* **Enter**
* **Ctrl + X**

### 3. Accesați pagina în browser

Reîmprospătați pagina din browser cu **F5**.

Ar trebui să vedeți acum pagina voastră în locul paginii **Welcome to nginx!**.

> **Important:** Nu este necesar să reporniți Nginx după modificarea unui fișier HTML. Nginx servește fișierul actualizat la următoarea cerere.

### 4. Verificați și din terminal

Executați:

```bash id="6n4xaq"
curl localhost
```

Ar trebui să vedeți în terminal codul HTML al paginii voastre.

## De ce apare pagina voastră?

Atunci când este solicitată pagina principală `/`, Nginx caută un fișier de index în folderul site-ului.

În cazul nostru, fișierul:

```text id="o3s3a5"
/var/www/html/index.html
```

este folosit pentru pagina principală.

Anterior, deoarece nu exista `index.html`, Nginx afișa pagina implicită `index.nginx-debian.html`.

> Nu este nevoie să modificați sau să ștergeți fișierul `index.nginx-debian.html`. În acest laborator ne este suficient să observăm că `index.html` este folosit pentru pagina principală.

## Modificare

Modificați textul din:

```html id="4hsh2w"
<h1>Salut din serverul meu!</h1>
```

și puneți un mesaj propriu.

De exemplu:

```html id="1zpqky"
<h1>Bine ați venit pe serverul meu!</h1>
```

Salvați fișierul și reîmprospătați pagina în browser.

Observați că modificarea apare imediat, fără să reporniți Nginx.

**Pasul următor:** [6. Al doilea site](Lab1.6-Al-doilea-site)
