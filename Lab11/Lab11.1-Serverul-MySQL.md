# 1. Serverul MySQL

**Obiectiv:** vedeți că MySQL e un server, ca Nginx și PHP-FPM, vă conectați la el și îi trimiteți primele comenzi SQL.

## 1. Încă un server

Până acum, în container rulau două servere: Nginx și PHP-FPM. De azi, mai e unul:

```bash
ps -eo user,cmd | grep [m]ysqld
sudo ss -tlnp | grep mysqld
```

```text
mysql    /bin/sh /usr/bin/mysqld_safe
mysql    /usr/sbin/mysqld --basedir=/usr --datadir=/var/lib/mysql ...
LISTEN 0  151  127.0.0.1:3306   0.0.0.0:*  users:(("mysqld",pid=4306,fd=23))
LISTEN 0  70   127.0.0.1:33060  0.0.0.0:*  users:(("mysqld",pid=4306,fd=20))
```

| Ce vedeți | Ce înseamnă |
| --------- | ----------- |
| `mysqld` | serverul MySQL. `d` de la sfârșit vine de la *daemon*, un program care rulează în fundal, ca `php-fpm` |
| `mysqld_safe` | un mic program care pornește `mysqld` și îl repornește dacă se oprește din cauza unei erori |
| utilizatorul `mysql` | serverul rulează cu propriul utilizator, nu cu `root`, la fel ca `www-data` pentru Nginx |
| `127.0.0.1:3306` | ascultă pe portul **3306**, dar **doar** pe `127.0.0.1`: se pot conecta doar programele din container |
| `33060` | un al doilea port, pentru un alt fel de conexiune, pe care nu îl folosiți |

**Întrebare:** de ce ascultă MySQL doar pe `127.0.0.1`, iar Nginx pe toate adresele?

<details>
<summary>Răspuns</summary>

Pe Nginx trebuie să ajungă oricine are un browser. La MySQL trebuie să ajungă doar programele de pe același server, adică PHP. Un vizitator nu vorbește niciodată direct cu baza de date: trece prin Nginx și prin programul PHP, care decide ce are voie să ceară.

```text
Browser ──HTTP──▶ Nginx ──▶ PHP-FPM ──SQL──▶ MySQL
                                      (doar din container)
```

</details>

Datele stau în fișiere, în `/var/lib/mysql`, dar nu le citiți și nu le modificați niciodată direct: doar serverul MySQL lucrează cu ele.

## 2. Conectarea

Programul prin care vorbiți cu serverul se numește tot `mysql`. Porniți-l:

```bash
sudo mysql
```

```text
Welcome to the MySQL monitor.  Commands end with ; or \g.
...
mysql>
```

Promptul s-a schimbat în `mysql>`: de acum, tot ce scrieți ajunge la serverul MySQL, nu la terminalul Linux.

> **Întrebare:** de ce `sudo`? Încercați fără:
>
> ```bash
> mysql -u root
> ```

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 1698 (28000): Access denied for user 'root'@'localhost'
```

Pe Ubuntu, utilizatorul `root` din MySQL nu are parolă. MySQL îl lasă să intre doar dacă programul care se conectează rulează chiar ca `root` în Linux. Asta face `sudo`. Așa nu există nicio parolă de administrator care să poată fi ghicită sau furată. În [Lab 14](Lab14.3-Utilizatorul-aplicatiei) creați un utilizator separat, cu parolă, pentru site.

</details>

## 3. Primele comenzi

În `mysql>`, scrieți:

```sql
SELECT VERSION(), NOW(), CURDATE();
```

```text
+-------------------------+---------------------+------------+
| VERSION()               | NOW()               | CURDATE()  |
+-------------------------+---------------------+------------+
| 8.0.46-0ubuntu0.24.04.5 | 2026-12-06 21:12:35 | 2026-12-06 |
+-------------------------+---------------------+------------+
1 row in set (0.00 sec)
```

Limbajul în care vorbiți cu baza de date se numește **SQL**. `SELECT` cere o informație. Aici nu cereți încă date dintr-un tabel, doar trei valori calculate de server: versiunea, data și ora, data de azi.

Răspunsul vine **mereu** ca un tabel, cu nume de coloane, chiar și pentru o singură valoare.

> **Întrebare:** ora din `NOW()` e cu 2 ore în urmă față de ceasul vostru. Unde ați mai văzut asta?

<details>
<summary>Răspuns</summary>

În [Lab 8.2](Lab8.2-Primele-instructiuni): serverul lucrează în ora UTC. PHP a primit `date_default_timezone_set('Europe/Bucharest')`, MySQL nu. Țineți minte diferența: când PHP și MySQL scriu ora în același tabel, trebuie să folosească același fus orar.

</details>

## 4. Experiment: `;` uitat

Scrieți fără punct și virgulă și apăsați **Enter**:

```sql
SELECT CURDATE()
```

**Predicție:** ce se întâmplă?

<details>
<summary>Ce se întâmplă</summary>

```text
mysql> SELECT CURDATE()
    ->
```

Nimic nu se execută. Promptul devine `->`: MySQL așteaptă continuarea comenzii. O comandă SQL se termină abia la `;`, nu la **Enter**. Așa puteți scrie o comandă lungă pe mai multe rânduri.

Scrieți acum doar `;` și apăsați **Enter**: comanda rulează.

</details>

Alte lucruri utile în `mysql>`:

| Tastă sau comandă | Ce face |
| ----------------- | ------- |
| săgeata sus | aduce comenzile de mai devreme, ca în terminalul Linux |
| `Ctrl+C` | renunță la comanda pe care o scrieți |
| `\c` | renunță la o comandă scrisă pe mai multe rânduri |
| `exit` | ieșire din `mysql`, înapoi în terminalul Linux |

Majusculele din `SELECT` nu sunt obligatorii: `select curdate();` merge la fel. Se scriu cu majuscule din obișnuință, ca să se vadă ușor ce e cuvânt SQL și ce e nume ales de voi.

## 5. Bazele de date de pe server

```sql
SHOW DATABASES;
```

```text
+--------------------+
| Database           |
+--------------------+
| information_schema |
| mysql              |
| performance_schema |
| sys                |
+--------------------+
```

Un server MySQL ține mai multe **baze de date**, separate între ele. Cele patru de aici sunt ale serverului însuși: de exemplu, `mysql` conține utilizatorii și drepturile lor. Nu le modificați.

Un singur server poate ține bazele de date ale mai multor aplicații: magazinul, blogul, cafeneaua. La fel cum un singur Nginx servea mai multe site-uri în [Lab 1.6](Lab1.6-Al-doilea-site).

## 6. Experiment: serverul oprit

Ieșiți din `mysql` cu `exit`. Opriți serverul și încercați să vă conectați:

```bash
sudo service mysql stop
sudo mysql
```

**Predicție:** ce eroare primiți? Seamănă cu una de la Nginx?

<details>
<summary>Ce se întâmplă</summary>

```text
ERROR 2002 (HY000): Can't connect to local MySQL server through socket '/var/run/mysqld/mysqld.sock' (2)
```

E echivalentul lui `Connection refused` de la Nginx: nu ascultă nimeni. Programul `mysql` nu folosește aici portul 3306, ci un **socket**, un fișier special prin care două programe de pe același calculator vorbesc între ele. Ați mai văzut unul: `/run/php/php8.3-fpm.sock`, prin care Nginx vorbește cu PHP-FPM.

</details>

Porniți serverul la loc:

```bash
sudo service mysql start
```

Mesajul `su: warning: cannot change directory to /nonexistent` e inofensiv: utilizatorul `mysql` nu are folder personal.

> [!IMPORTANT]
> Containerul nu are `systemd`: după o repornire a containerului, MySQL nu pornește singur. Pe mașina virtuală din Tema 2 pornește singur, ca Nginx.

Conectați-vă din nou cu `sudo mysql` și lăsați terminalul deschis pentru pagina următoare.

## Checkpoint

* Ce program e serverul MySQL? Cu ce utilizator rulează? Pe ce port ascultă?
* De ce poate ajunge la MySQL doar un program din container?
* De ce merge `sudo mysql`, dar nu `mysql -u root`?
* Ce înseamnă promptul `->`?
* Ce eroare primiți când serverul MySQL e oprit?

**Pasul următor:** [2. Baza de date și primul tabel](Lab11.2-Primul-tabel)
