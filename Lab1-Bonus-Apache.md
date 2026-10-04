# Bonus: Al doilea server web — Apache

**Obiectiv:** instalați Apache lângă Nginx, observați de ce două programe nu pot folosi același port și rulați ambele servere în același container.

> [!NOTE]
> Această pagină este bonus. O parcurgeți dacă ați terminat laboratorul principal. Dacă nu ajungeți la ea, continuați cu laboratorul următor.

Nginx și Apache sunt două servere web care pot răspunde la cereri HTTP. În acest exercițiu le veți rula în același container, dar pe **porturi diferite**.

## 1. Vedeți ce ocupă portul 80

Nginx rulează deja pe portul 80. Verificați:

```bash
sudo ss -tlnp
```

Căutați linia care conține `:80` și observați că portul este folosit de Nginx.

## 2. Salvați pagina dumneavoastră

Apache folosește implicit folderul `/var/www/html`, același folder în care ați creat pagina în partea 5.

Faceți o copie de siguranță:

```bash
sudo cp /var/www/html/index.html ~/index.bak
```

> [!WARNING]
> Dacă nu ați parcurs partea 5 și nu aveți `index.html`, această comandă va da eroare. Puteți trece peste acest pas.

## 3. Instalați Apache

```bash
sudo apt install -y apache2
```

Apache este acum instalat, dar nu îl putem porni încă pe portul 80.

## 4. Încercați să porniți Apache

```bash
sudo service apache2 start
```

Pornirea ar trebui să eșueze deoarece Apache încearcă să folosească portul 80, ocupat deja de Nginx.

Pentru a vedea eroarea:

```bash
sudo tail -n 5 /var/log/apache2/error.log
```

Căutați un mesaj de tipul:

```text
Address already in use
```

> **Întrebare:** De ce nu pot două programe să asculte în același timp pe același port?

<details>
<summary>Indiciu</summary>

Un port poate fi privit ca o „ușă” prin care sistemul direcționează conexiunile către un program. Dacă un program folosește deja acea ușă, un alt program nu o poate ocupa în același timp.

</details>

## 5. Mutați Apache pe portul 8080

Apache își stabilește portul de ascultare în configurație. Pentru acest exercițiu îl vom schimba de la `80` la `8080`.

Deschideți:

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

Găsiți:

```text
<VirtualHost *:80>
```

și modificați în:

```text
<VirtualHost *:8080>
```

Salvați și închideți fișierul.

## 6. Testați configurația și porniți Apache

Înainte de pornire, verificați configurația:

```bash
sudo apache2ctl configtest
```

Trebuie să vedeți:

```text
Syntax OK
```

Un avertisment referitor la `ServerName` poate apărea și nu împiedică pornirea serverului.

Porniți Apache:

```bash
sudo service apache2 start
```

Verificați:

```bash
service apache2 status
```

## 7. Verificați ambele servere

Testați Nginx:

```bash
curl -I localhost
```

Apoi Apache:

```bash
curl -I localhost:8080
```

Comparați linia `Server:` din cele două răspunsuri.

Ar trebui să observați că:

* `localhost` → Nginx → portul 80
* `localhost:8080` → Apache → portul 8080

Puteți verifica din nou porturile:

```bash
sudo ss -tlnp
```

Acum ar trebui să vedeți că **ambele servere ascultă în același container, dar pe porturi diferite**.

## 8. Aceleași fișiere, alt server

Puneți la loc pagina dumneavoastră:

```bash
sudo cp ~/index.bak /var/www/html/index.html
```

Testați:

```bash
curl localhost
curl localhost:8080
```

Ambele servere pot afișa aceeași pagină deoarece folosesc același folder:

```text
/var/www/html
```

Fișierele HTML nu „aparțin” Nginx sau Apache. Serverul web doar le citește și le trimite clientului.

## Comparație

Completați tabelul pe baza observațiilor voastre:

|                                    | Nginx | Apache |
| ---------------------------------- | ----- | ------ |
| Portul folosit acum                |       |        |
| Linia `Server:` din răspuns        |       |        |
| Folderul de configurare            |       |        |
| Jurnalul de cereri                 |       |        |
| Comanda de testare a configurației |       |        |

<details>
<summary>Verificați-vă răspunsurile</summary>

|                         | Nginx                       | Apache                        |
| ----------------------- | --------------------------- | ----------------------------- |
| Portul folosit acum     | `80`                        | `8080`                        |
| Folderul de configurare | `/etc/nginx`                | `/etc/apache2`                |
| Jurnalul de cereri      | `/var/log/nginx/access.log` | `/var/log/apache2/access.log` |
| Testarea configurației  | `sudo nginx -t`             | `sudo apache2ctl configtest`  |

</details>

> [!NOTE]
> Apache rulează pe portul `8080` în interiorul containerului. Portul 8080 nu este accesibil direct din exterior în configurația laboratorului. În laboratorul următor veți vedea cum poate Nginx să stea în fața altui server și să redirecționeze cererile către acesta.

**Pasul următor:** [Provocări opționale](Lab1-Provocari)
