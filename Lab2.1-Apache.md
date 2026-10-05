# 1. Apache lângă Nginx

**Obiectiv:** instalați un al doilea server web, Apache, observați de ce două programe nu pot folosi același port și rulați ambele servere în același container.

Nginx și Apache sunt cele mai folosite servere web. Amândouă primesc cereri HTTP și trimit răspunsuri, dar sunt programe diferite, cu fișiere de configurare diferite.

În acest laborator, Apache va avea un rol special: va fi serverul „din spate”, la care Nginx trimite cererile. Pentru asta, mai întâi trebuie să-l instalăm și să-l pornim.

## 1. Vedeți ce ocupă portul 80

Nginx rulează deja pe portul 80. Verificați:

```bash
sudo ss -tlnp
```

Căutați linia care conține `:80` și observați că portul este folosit de `nginx`.

> [!NOTE]
> Dacă Nginx nu apare în listă, porniți-l cu `sudo service nginx start`.

## 2. Salvați pagina voastră

Faceți o copie de siguranță a paginii create în Laboratorul 1:

```bash
sudo cp /var/www/html/index.html ~/index.bak
```

Instalarea Apache folosește același folder, `/var/www/html`, așa că este mai sigur să aveți o copie.

## 3. Instalați Apache

```bash
sudo apt install -y apache2
```

Este posibil ca la finalul instalării să apară mesaje de eroare legate de pornirea serviciului. Este normal: Apache încearcă să pornească pe portul 80, care este ocupat.

## 4. Încercați să porniți Apache

```bash
sudo service apache2 start
```

Pornirea eșuează. Citiți mesajele afișate în terminal și căutați:

```text
(98)Address already in use: AH00072: make_sock: could not bind to address 0.0.0.0:80
```

Apache nu a putut ocupa portul 80. Pentru că nu a pornit deloc, eroarea apare direct în terminal, nu în jurnalul lui.

> **Întrebare:** De ce nu pot două programe să asculte în același timp pe același port?

<details>
<summary>Indiciu</summary>

Un port poate fi privit ca o „ușă” prin care sistemul direcționează conexiunile către un program. Dacă un program folosește deja acea ușă, sistemul nu ar ști cui să-i dea o cerere nouă.

</details>

## 5. Creați folderul propriu al lui Apache

Ca să vedem clar, în pașii următori, care server a răspuns, Apache va avea propriul folder și propria pagină:

```bash
sudo mkdir -p /var/www/apache
echo '<h1>Răspuns de la Apache</h1>' | sudo tee /var/www/apache/index.html
```

## 6. Mutați Apache pe portul 8080

Deschideți fișierul cu porturile lui Apache:

```bash
sudo nano /etc/apache2/ports.conf
```

Găsiți:

```text
Listen 80
```

și modificați în:

```text
Listen 8080
```

Salvați și închideți fișierul.

Apoi deschideți configurația site-ului implicit:

```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

Faceți două modificări:

| Găsiți                         | Înlocuiți cu                     |
| ------------------------------ | -------------------------------- |
| `<VirtualHost *:80>`           | `<VirtualHost *:8080>`           |
| `DocumentRoot /var/www/html`   | `DocumentRoot /var/www/apache`   |

Salvați și închideți fișierul.

> [!NOTE]
> La Apache, `DocumentRoot` are același rol ca `root` la Nginx: folderul din care sunt servite fișierele.

## 7. Testați configurația și porniți Apache

Ca la Nginx, verificați mai întâi configurația:

```bash
sudo apache2ctl configtest
```

Trebuie să vedeți:

```text
Syntax OK
```

Un avertisment referitor la `ServerName` poate apărea. Nu împiedică pornirea serverului.

Porniți Apache:

```bash
sudo service apache2 start
service apache2 status
```

## 8. Verificați ambele servere

```bash
curl -i localhost
curl -i localhost:8080
```

Opțiunea `-i` afișează și antetele, și conținutul. Comparați linia `Server:` și conținutul celor două răspunsuri.

Verificați din nou porturile:

```bash
sudo ss -tlnp
```

Acum ambele servere ascultă în același container, pe porturi diferite:

```text
localhost:80    → Nginx  → /var/www/html
localhost:8080  → Apache → /var/www/apache
```

Verificați că pagina voastră din Laboratorul 1 este încă la locul ei:

```bash
curl localhost
```

Dacă nu mai vedeți pagina voastră, restaurați-o din copie:

```bash
sudo cp ~/index.bak /var/www/html/index.html
```

## 9. Încercați din browser

Deschideți în browser:

```text
http://IP:8080
```

Pagina nu se încarcă.

> **Întrebare:** Apache funcționează, `curl localhost:8080` primește răspuns. De ce nu îl puteți accesa din browser?

<details>
<summary>Indiciu</summary>

Recitiți pagina [Mediul de lucru](Lab1-0-Mediul-de-lucru). Ce porturi ale containerului sunt redirecționate de Docker către exterior?

</details>

Apache este acum un server „ascuns”: răspunde doar din interiorul containerului. În pasul următor, Nginx va deveni intermediarul prin care browserul ajunge la el.

## Comparație

Completați tabelul pe baza observațiilor voastre:

|                                    | Nginx | Apache |
| ---------------------------------- | ----- | ------ |
| Portul folosit acum                |       |        |
| Linia `Server:` din răspuns        |       |        |
| Folderul cu fișierele site-ului    |       |        |
| Folderul de configurare            |       |        |
| Jurnalul de cereri                 |       |        |
| Comanda de testare a configurației |       |        |

<details>
<summary>Verificați-vă răspunsurile</summary>

|                                    | Nginx                       | Apache                        |
| ---------------------------------- | --------------------------- | ----------------------------- |
| Portul folosit acum                | `80`                        | `8080`                        |
| Linia `Server:` din răspuns        | `nginx/...`                 | `Apache/...`                  |
| Folderul cu fișierele site-ului    | `/var/www/html`             | `/var/www/apache`             |
| Folderul de configurare            | `/etc/nginx`                | `/etc/apache2`                |
| Jurnalul de cereri                 | `/var/log/nginx/access.log` | `/var/log/apache2/access.log` |
| Comanda de testare a configurației | `sudo nginx -t`             | `sudo apache2ctl configtest`  |

</details>

**Pasul următor:** [2. Reverse proxy](Lab2.2-Reverse-proxy)
