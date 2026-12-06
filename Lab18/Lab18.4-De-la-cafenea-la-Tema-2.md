# 4. De la cafenea la Tema 2

**Obiectiv:** legați fiecare cerință de PHP și MySQL din Tema 2 de locul din laborator unde ați făcut-o deja pe cafenea și pregătiți mașina virtuală pentru aplicația voastră.

## 1. Ce ați construit

În Laboratoarele 11–18, cafeneaua a trecut de la un fișier CSV la o aplicație completă:

```text
Vizitator                     Angajat autentificat
meniu.php  (căutare, filtru)  admin/login.php, iesire.php
produs.php?id=                admin/produse.php
rezervare.php → rezerva.php   admin/produs-nou.php, produs-modifica.php, produs-sterge.php
                              admin/rezervari.php (filtru pe zi)

parti/  (blocat în Nginx)     functii.php: db(), e(), pret(), verificaProdus(), mesajele
                              config.php: utilizatorul MySQL și parola lui
                              antet.php, subsol.php, meniu-admin.php, formular-produs.php
                              doar-admin.php: paza panoului

MySQL: cafenea                categorii ◀── produse     rezervari     utilizatori
       boabe_app              SELECT, INSERT, UPDATE, DELETE doar pe cafenea.*
```

## 2. Cerințele din Tema 2 și unde le-ați exersat

| Cerința | Pe cafenea | Unde |
| ------- | ---------- | ---- |
| S3, fișierele ascunse | `location ^~ /parti/ { deny all; }` | [Lab 15.4](Lab15.4-Erori-si-fisiere-ascunse) |
| D1, cheia străină | `produse.categorie_id` → `categorii.id`, `RESTRICT` | [Lab 13.2](Lab13.2-Categorii-si-cheia-straina), [13.4](Lab13.4-Stergerea-unei-categorii) |
| D2, tipurile | `DECIMAL`, `DATE`, `TIME`, `BOOLEAN`, `ENUM` | [Lab 11.3](Lab11.3-Tipuri-de-date) |
| D3, utilizatorul aplicației | `boabe_app` | [Lab 14.3](Lab14.3-Utilizatorul-aplicatiei) |
| D4, înregistrările | `INSERT` cu mai multe rânduri | [Lab 11.4](Lab11.4-Adaugarea-datelor) |
| F1, lista publică | `meniu.php`, cu `JOIN` | [Lab 15.2](Lab15.2-Meniul-din-baza-de-date) |
| F2, căutare și filtru | `meniu.php?q=...&categorie=...` | [Lab 16.2](Lab16.2-Cautarea-in-meniu) |
| F3, pagina de detalii | `produs.php?id=...` | [Lab 16.3](Lab16.3-Pagina-unui-produs) |
| F4, adăugare, modificare, ștergere | `admin/produs-*.php` | [Lab 17](Lab17.1-Lista-produselor) |
| F5, login cu parola ca hash | `utilizatori`, `password_hash` | [Lab 18.1](Lab18.1-Tabelul-utilizatorilor), [18.2](Lab18.2-Autentificarea-cu-utilizator) |
| F6, Post/Redirect/Get | `302` apoi `200` în **Network** | [Lab 17.4](Lab17.4-Stergerea) |
| P1, validare pe server | `verificaProdus()`, erori lângă câmpuri | [Lab 17.2](Lab17.2-Adaugarea) |
| P2, instrucțiuni pregătite | `prepare` + `execute` | [Lab 16.1](Lab16.1-SQL-injection) |
| P3, `htmlspecialchars` | `e()`, și în `value` | [Lab 9.2](Lab9.2-XSS), [Lab 17.2](Lab17.2-Adaugarea) |
| P4, paza panoului | `doar-admin.php`, verificat cu `curl -i` | [Lab 18.3](Lab18.3-Paza-panoului) |
| H1, antet și subsol comune | `parti/antet.php`, `subsol.php` | [Lab 8.4](Lab8.4-Include-si-functii) |

Cerințele de JavaScript, J1–J3, le exersați în Laboratoarele 19–22.

## 3. Pe mașina virtuală

Aplicația din Tema 2 rulează pe mașina virtuală din Tema 1, nu în container. Diferențele:

| Container (laborator) | Mașina virtuală (Tema 2) |
| --------------------- | ------------------------ |
| fără `systemd`: `sudo service mysql start` după fiecare repornire | cu `systemd`: serviciile pornesc singure (cerința S1) |
| site-ul în `~/site`, singurul site | aplicația în `/var/www/app-NUME.local`, lângă site-urile din Tema 1 |
| `parti/` | `inc/` (structura orientativă din temă) |
| baza `cafenea`, utilizatorul `boabe_app` | baza `app_NUME`, utilizatorul `NUME_app` |

Pașii, în ordine, cu `popescu` în loc de numele vostru. Nu îi copiați orbește: fiecare îl recunoașteți dintr-un laborator.

**1. Pachetele** (cum ați făcut în scripturile de pregătire):

```bash
sudo apt update
sudo apt install mysql-server php-fpm php-mysql php-mbstring
systemctl status mysql 'php*-fpm.service' --no-pager -n 0
```

Versiunea de PHP de pe mașina virtuală poate fi alta decât `8.3`. Socketul exact îl găsiți cu `ls /run/php/`.

**2. Baza și utilizatorul** ([Lab 11.2](Lab11.2-Primul-tabel), [Lab 14.3](Lab14.3-Utilizatorul-aplicatiei)):

```sql
CREATE DATABASE app_popescu;
CREATE USER 'popescu_app'@'localhost' IDENTIFIED BY 'o-parola-lunga-a-voastra';
GRANT SELECT, INSERT, UPDATE, DELETE ON app_popescu.* TO 'popescu_app'@'localhost';
```

Apoi tabelele voastre, `CREATE TABLE`, scrise într-un fișier `.sql` și trimise cu `sudo mysql app_popescu < ~/tabele.sql` ([Lab 11.4](Lab11.4-Adaugarea-datelor)).

**3. Blocul `server` din Nginx**, ca în Tema 1, plus PHP ([Lab 8.1](Lab8.1-PHP-pe-server)) și folderul blocat ([Lab 15.4](Lab15.4-Erori-si-fisiere-ascunse)):

```nginx
server {
    listen 80;
    server_name app-popescu.local;

    root /var/www/app-popescu.local;
    index index.php;

    location / {
        try_files $uri $uri/ =404;
    }

    location ^~ /inc/ {
        deny all;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    }
}
```

Numărul din `php8.3-fpm.sock` îl potriviți cu ce ați găsit la pasul 1.

**4. Codul.** Porniți de la fișierele cafenelei: `functii.php`, `config.php`, `doar-admin.php`, formularul. Le adaptați la tabelul vostru. Nu copiați produsele, categoriile, cafeneaua: aplicația trebuie să fie a voastră, iar la prezentare explicați fiecare fișier.

> [!TIP]
> Înainte de predare, rulați comenzile din coloana „Captura pentru raport” din Tema 2, una câte una, pe mașina virtuală. Dacă una nu dă ce trebuie, laboratorul din tabelul de mai sus vă spune unde să vă uitați.

## Checkpoint

* Unde ați exersat fiecare dintre cerințele P1–P4?
* Ce e diferit între container și mașina virtuală la pornirea serviciilor?
* De ce aveți nevoie de `^~` la blocarea folderului `inc/`?
* Cu ce utilizator MySQL se conectează aplicația voastră? Ce drepturi are?

**Pasul următor:** [Provocări opționale](Lab18-Provocari)

**Laboratorul următor:** [Laborator 19: Pregătire](Lab19.0-Pregatire)
