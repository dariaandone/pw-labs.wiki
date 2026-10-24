# Laborator 3: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 3 nu depinde de laboratoarele anterioare: e suficient să urmați această pagină.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1/Lab1.1-Conectare).

Pentru acest laborator aveți nevoie de trei porturi:

| Nume         | La ce folosește                               | Port în container |
| ------------ | --------------------------------------------- | ----------------- |
| `PORT_SSH`   | conectarea prin SSH                           | 22                |
| `PORT_SITE`  | site-ul, din browser: `http://IP:PORT_SITE`   | 80                |
| `PORT_HTTPS` | site-ul criptat: `https://IP:PORT_HTTPS`      | 443               |

## 2. Instalați și porniți Nginx

```bash
sudo apt update
sudo apt install -y nginx apache2-utils
sudo service nginx start
```

`apache2-utils` conține comanda `htpasswd`, de care aveți nevoie în pagina 2. Nu instalează serverul Apache.

> [!NOTE]
> Containerul nu rulează `systemd`, deci serviciile nu pornesc singure. După fiecare repornire a containerului, rulați din nou `sudo service nginx start`.

## 3. Verificați

```bash
curl -I localhost
```

Trebuie să vedeți `HTTP/1.1 200 OK` și `Server: nginx`. Deschideți și din browser `http://IP:PORT_SITE`: apare pagina de bun venit a lui Nginx.

## Ce trebuie să știți despre Nginx

| Ce                              | Unde sau cum                                  |
| ------------------------------- | --------------------------------------------- |
| Fișierele site-ului             | `/var/www/html`                               |
| Configurația site-ului implicit | `/etc/nginx/sites-available/default`          |
| Alte site-uri                   | câte un fișier în `/etc/nginx/sites-available/` |
| Site-urile active               | legăturile din `/etc/nginx/sites-enabled/`    |
| Verificarea configurației       | `sudo nginx -t`                               |
| Aplicarea configurației         | `sudo service nginx reload`                   |
| Cererile primite                | `/var/log/nginx/access.log`                   |
| Erorile                         | `/var/log/nginx/error.log`                    |

Configurația e formată din blocuri. Blocul `server` descrie un site, iar în interiorul lui, blocurile `location` spun ce se întâmplă cu anumite adrese:

```nginx
server {
    listen 80;
    root /var/www/html;

    location /adresa/ {
        # reguli pentru adresele care incep cu /adresa/
    }
}
```

După **orice** modificare: întâi `sudo nginx -t`, apoi `sudo service nginx reload`. Dacă testul arată o eroare, citiți fișierul și linia din mesaj și nu aplicați până nu trece.

Instrumentul principal de verificare este `curl -v`, care arată toată conversația cu serverul: la ce adresă și port v-ați conectat (liniile cu `*`), cererea trimisă (`>`) și răspunsul primit (`<`).

**Pasul următor:** [1. Permisiuni și 403](Lab3/Lab3.1-Permisiuni)
