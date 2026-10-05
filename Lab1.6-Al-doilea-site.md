# 6. Propriul server web: al doilea site

**Obiectiv:** configurați Nginx să servească un al doilea site, pe un alt port, folosind propriul fișier de configurare.

Un server web poate găzdui mai multe site-uri. În această secțiune veți configura un al doilea site, separat de pagina creată anterior.

## 1. Citiți configurația existentă

Mai întâi, analizați configurația site-ului implicit.

> **Important:** În acest pas doar citiți fișierele. Nu modificați configurația existentă.

Executați:

```bash id="g1r5vn"
ls /etc/nginx
```

Apoi:

```bash id="8d5wzq"
cat /etc/nginx/sites-available/default
```

În configurație identificați directivele:

* `listen` — portul pe care ascultă site-ul;
* `root` — folderul din care sunt servite fișierele;
* `index` — fișierul implicit;
* `location` — regulile aplicate anumitor URL-uri.

**Întrebare:** Ce port folosește site-ul implicit? Din ce folder își ia fișierele?

## 2. Creați folderul și pagina celui de-al doilea site

Creați folderul:

```bash id="xehx8c"
sudo mkdir -p /var/www/site2
```

Creați pagina:

```bash id="rxl2gy"
echo '<h1>Al doilea site al meu</h1>' | sudo tee /var/www/site2/index.html
```

Verificați:

```bash id="p2n2a9"
cat /var/www/site2/index.html
```

## 3. Creați configurația pentru al doilea site

Creați un nou fișier de configurare:

```bash id="7q3qf4"
sudo nano /etc/nginx/sites-available/site2
```

Introduceți:

```nginx id="s04j1r"
server {
    listen 3000;

    root /var/www/site2;

    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

### Directivele principale

| Directivă     | Rol                                                      |
| ------------- | -------------------------------------------------------- |
| `server { }`  | Definește configurația unui site                         |
| `listen 3000` | Specifică portul pe care ascultă site-ul                 |
| `root`        | Specifică folderul din care sunt servite fișierele       |
| `index`       | Specifică fișierul folosit pentru pagina principală      |
| `location /`  | Definește regulile pentru URL-urile care încep cu `/`    |
| `try_files`   | Verifică dacă resursa există; dacă nu, răspunde cu `404` |

> [!WARNING]
> Fiți atenți la sintaxa configurației Nginx. Directivele se termină cu `;`, iar blocurile sunt delimitate de `{` și `}`.

## 4. Activați site-ul

Fișierele din `sites-available` nu sunt folosite automat de Nginx.

Creați o legătură către configurația noului site:

```bash id="2p8yhc"
sudo ln -s /etc/nginx/sites-available/site2 /etc/nginx/sites-enabled/site2
```

Astfel, configurația `site2` devine activă.

## 5. Verificați configurația

**Înainte de a aplica modificarea**, verificați configurația Nginx:

```bash id="9jzz3q"
sudo nginx -t
```

Trebuie să apară mesaje asemănătoare cu:

```text id="7vfjhr"
syntax is ok
test is successful
```

Dacă apare o eroare, Nginx va indica de obicei fișierul și linia în care a fost detectată problema.

Corectați eroarea și rulați din nou:

```bash id="izj7gj"
sudo nginx -t
```

## 6. Aplicați configurația

După ce testul a fost trecut cu succes, reîncărcați configurația:

```bash id="5f67xs"
sudo service nginx reload
```

`reload` îi permite lui Nginx să preia noua configurație fără să oprească serverul.

## 7. Verificați al doilea site

Testați mai întâi din container:

```bash id="lq7j3b"
curl localhost:3000
```

Ar trebui să primiți:

```html
<h1>Al doilea site al meu</h1>
```

Apoi deschideți în browser:

```text id="yp9zpa"
http://IP:PORT_SITE2
```

Ar trebui să vedeți:

**Al doilea site al meu**

În acest moment aveți două site-uri:

```text
Site 1 → portul site-ului principal → /var/www/html
Site 2 → portul 3000 în container   → /var/www/site2
```

## Întrebări

1. Ce ați fi făcut dacă `nginx -t` ar fi afișat o eroare?
2. De ce există atât `sites-available`, cât și `sites-enabled`?

<details>
<summary>Indiciu</summary>

Ce se întâmplă dacă ștergeți legătura din `sites-enabled`, dar păstrați fișierul din `sites-available`?

</details>

3. Ce s-ar întâmpla dacă al doilea site ar folosi și el `listen 80`?

## Regula de lucru cu configurația Nginx

În laborator, după orice modificare a configurației Nginx:

```bash
sudo nginx -t
```

Dacă testul este trecut cu succes:

```bash
sudo service nginx reload
```

**Pasul următor:** [Provocări opționale](Lab1-Provocari)

**Laboratorul următor:** [Laborator 2: Apache lângă Nginx](Lab2.1-Apache)
