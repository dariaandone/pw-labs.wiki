# 3. Mai multe site-uri pe același port

**Obiectiv:** găzduiți două site-uri diferite pe același port 80 și descoperiți cum alege serverul site-ul potrivit.

## Problema

În Lab 1.6, al doilea site a primit un port separat (3000). Vizitatorii nu scriu însă porturi în bara de adrese. În mod obișnuit, HTTP folosește portul 80, iar HTTPS portul 443. Totuși, pe o singură adresă IP pot exista sute de site-uri.

> **Întrebare:** Dacă adresa IP și portul sunt aceleași pentru toate site-urile, ce altă informație ar putea folosi serverul ca să le deosebească?


## Investigație

Priviți ce trimite `curl` către server:

```bash
curl -v localhost
curl -v 127.0.0.1
```

Comparați liniile care încep cu `>`. Ce linie diferă între cele două cereri?

Cu opțiunea `-H` puteți pune orice valoare în antetul `Host`:

```bash
curl -v -H "Host: orice.local" localhost
```

Browserul pune în `Host` numele din bara de adrese. Astfel, serverul știe ce site ați cerut, chiar dacă toate au aceeași adresă și același port. Site-urile găzduite astfel pe aceeași adresă și același port, deosebite după antetul `Host`, se numesc **virtual hosts**.

## Directiva nouă

În Nginx, `server_name` spune pentru ce valoare a antetului `Host` se aplică un bloc `server`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name exemplu.local;
    ...
}
```

`listen 80;` ascultă pe adresele IPv4, iar `listen [::]:80;` pe cele IPv6. Aveți nevoie de ambele: `curl localhost` poate folosi IPv6 (`::1`), iar dacă blocul vostru nu ascultă și acolo, răspunde site-ul implicit.

## Rezolvare

Creați două site-uri pe portul 80:

| Nume            | Folder              | Conținut `index.html`     |
| --------------- | ------------------- | ------------------------- |
| `blog.local`    | `/var/www/blog`     | `<h1>Blogul meu</h1>`     |
| `magazin.local` | `/var/www/magazin`  | `<h1>Magazinul meu</h1>`  |

Puneți configurația într-un fișier nou, `/etc/nginx/sites-available/vhosts`, și activați-l ca în Lab 1.6.

Blocați? Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

<details>
<summary>Indiciul 1: două blocuri</summary>

Aveți nevoie de **două** blocuri `server` în același fișier. Ambele au `listen 80;` și `listen [::]:80;`, dar fiecare are alt `server_name` și alt `root`.

</details>

<details>
<summary>Indiciul 2: activarea site-ului</summary>

Fișierul din `sites-available` nu este folosit până nu creați legătura în `sites-enabled`:

```bash
sudo ln -s /etc/nginx/sites-available/vhosts /etc/nginx/sites-enabled/vhosts
```

</details>

<details>
<summary>Arată soluția completă</summary>

```bash
sudo mkdir -p /var/www/blog /var/www/magazin
echo '<h1>Blogul meu</h1>' | sudo tee /var/www/blog/index.html
echo '<h1>Magazinul meu</h1>' | sudo tee /var/www/magazin/index.html
sudo nano /etc/nginx/sites-available/vhosts
```

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name blog.local;
    root /var/www/blog;
    index index.html;
}

server {
    listen 80;
    listen [::]:80;
    server_name magazin.local;
    root /var/www/magazin;
    index index.html;
}
```

```bash
sudo ln -s /etc/nginx/sites-available/vhosts /etc/nginx/sites-enabled/vhosts
sudo nginx -t && sudo service nginx reload
```

</details>

## Verificare

```bash
curl -H "Host: blog.local" localhost
curl -H "Host: magazin.local" localhost
```

Aceeași adresă, același port, răspunsuri diferite.

Testați și de pe calculatorul vostru, din PowerShell:

```powershell
curl.exe -H "Host: blog.local" http://IP:PORT_SITE
```

> [!NOTE]
> În PowerShell scrieți `curl.exe`. Fără `.exe`, PowerShell folosește propria comandă, cu alte opțiuni.

## Experiment: un nume necunoscut

**Predicție:** ce site va răspunde pentru un nume pe care nu l-ați configurat?

```bash
curl -H "Host: necunoscut.local" localhost
```

Găsiți explicația în `/etc/nginx/sites-available/default`, pe linia `listen`.

<details>
<summary>Indiciu</summary>

Pe linia `listen` apare un cuvânt în plus după port. Căutați în documentația directivei `listen` ce înseamnă. Pentru un nume necunoscut răspunde site-ul implicit, cel marcat cu `default_server`.

</details>

## Din browser (opțional)

Calculatorul vostru nu știe ce adresă IP are `blog.local`. Pe internet, această traducere o face **DNS**. Local, o puteți face în fișierul `hosts` (`C:\Windows\System32\drivers\etc\hosts` pe Windows, deschis ca administrator; `/etc/hosts` pe Linux și macOS), adăugând:

```text
IP   blog.local magazin.local
```

Apoi accesați `http://blog.local:PORT_SITE`. După laborator, ștergeți linia.

## Checkpoint

* Ce informație din cerere decide ce site răspunde?
* Ce ar trebui să facă cineva ca `blog.local` să funcționeze pentru oricine, de pe orice calculator?
* Un site nou configurat afișează conținutul altui site. Care sunt primele două lucruri pe care le verificați?

**Laboratorul următor:** [Laborator 3: Pregătire](Lab3.0-Pregatire)

**Înapoi la:** [Pagina principală](Home)
