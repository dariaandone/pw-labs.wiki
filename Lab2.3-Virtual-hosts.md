# 3. Mai multe site-uri pe același port

**Obiectiv:** găzduiți două site-uri diferite pe același port 80, deosebite doar prin numele cerut de client.

În Laboratorul 1, al doilea site a primit un port separat (3000). Pe internet, însă, toate site-urile folosesc același port, 80 pentru HTTP. Pe un singur server pot exista sute de site-uri pe același port.

Cum știe serverul ce site vreți? Din antetul **`Host`**, pe care browserul îl trimite la fiecare cerere.

## 1. Vedeți antetul `Host`

```bash
curl -v localhost
```

Opțiunea `-v` afișează și cererea trimisă. Liniile care încep cu `>` sunt trimise de `curl` către server:

```text
> GET / HTTP/1.1
> Host: localhost
> User-Agent: curl/...
```

`curl` a pus automat în `Host` numele din adresă. Browserul face la fel.

## 2. Creați cele două site-uri

```bash
sudo mkdir -p /var/www/blog /var/www/magazin
echo '<h1>Blogul meu</h1>' | sudo tee /var/www/blog/index.html
echo '<h1>Magazinul meu</h1>' | sudo tee /var/www/magazin/index.html
```

## 3. Configurați Nginx

Creați un fișier nou de configurare:

```bash
sudo nano /etc/nginx/sites-available/vhosts
```

Introduceți:

```nginx
server {
    listen 80;
    server_name blog.local;
    root /var/www/blog;
    index index.html;
}

server {
    listen 80;
    server_name magazin.local;
    root /var/www/magazin;
    index index.html;
}
```

Ambele blocuri ascultă pe **același port**. Diferă doar prin `server_name`.

Activați configurația, testați și aplicați:

```bash
sudo ln -s /etc/nginx/sites-available/vhosts /etc/nginx/sites-enabled/vhosts
sudo nginx -t
sudo service nginx reload
```

## 4. Testați din container

Cu `-H` puteți trimite orice valoare în antetul `Host`:

```bash
curl -H "Host: blog.local" localhost
curl -H "Host: magazin.local" localhost
curl localhost
```

Aceeași adresă, același port, trei răspunsuri diferite.

> **Întrebare:** Ce site a răspuns la ultima comandă, în care `Host` era `localhost`? De ce?

<details>
<summary>Indiciu</summary>

Uitați-vă în `/etc/nginx/sites-available/default` la linia `listen`. Ce scrie după `80`?

</details>

## 5. Testați de pe calculatorul vostru

Deschideți **PowerShell** pe calculatorul vostru (nu în terminalul conectat la container) și rulați:

```powershell
curl.exe -H "Host: blog.local" http://IP:PORT_SITE
curl.exe -H "Host: magazin.local" http://IP:PORT_SITE
```

> [!NOTE]
> În PowerShell scrieți `curl.exe`, nu `curl`. Fără `.exe`, PowerShell folosește propria comandă, care are alte opțiuni.

Răspunsurile vin de la serverul vostru, prin rețea, la fel ca dintr-un browser.

## 6. Și din browser? (opțional)

Browserul pune în `Host` numele din bara de adrese, deci ar trebui să scrieți `http://blog.local:PORT_SITE`. Calculatorul vostru însă nu știe ce adresă IP are `blog.local`.

Pe internet, această traducere din nume în adresă IP o face **DNS**. Local, o puteți face voi, în fișierul `hosts`:

* Windows: `C:\Windows\System32\drivers\etc\hosts` (deschis ca administrator)
* Linux/macOS: `/etc/hosts` (cu `sudo`)

Adăugați la final o linie de forma:

```text
IP   blog.local magazin.local
```

Apoi accesați în browser `http://blog.local:PORT_SITE` și `http://magazin.local:PORT_SITE`.

> [!WARNING]
> Modificarea fișierului `hosts` cere drepturi de administrator. După laborator, ștergeți linia adăugată.

## Întrebări

1. Ce ar trebui să cumpere și să configureze cineva ca `blog.local` să funcționeze pentru oricine, de pe orice calculator?
2. De ce nu putea exista acest mecanism fără antetul `Host`?

<details>
<summary>Indiciu pentru întrebarea 1</summary>

Un nume de domeniu real și o înregistrare DNS care îl leagă de adresa IP a serverului.

</details>

**Pasul următor:** [4. Load balancing](Lab2.4-Load-balancing)
