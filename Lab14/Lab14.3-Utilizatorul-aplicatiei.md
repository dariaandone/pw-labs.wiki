# 3. Utilizatorul aplicației

**Obiectiv:** creați un utilizator MySQL pentru site, cu parolă și cu drepturi doar pe baza `cafenea`, și verificați ce poate și ce nu poate face.

## 1. De ce nu `root`?

Până acum ați lucrat cu `sudo mysql`, adică ca `root`: poate citi, modifica și șterge orice bază de date de pe server, poate crea utilizatori, poate opri serverul. În Laboratorul 15, programele PHP vor vorbi cu MySQL. Cu ce utilizator?

> **Întrebare:** ce s-ar întâmpla dacă un atacator găsește o greșeală în codul PHP și reușește să trimită propriile comenzi SQL prin site, iar site-ul se conectează ca `root`?

<details>
<summary>Răspuns</summary>

Ar putea face orice face `root`: șterge toate bazele de date de pe server, nu doar pe cea a cafenelei, citi tabelul `mysql.user`, crea un utilizator nou pentru el.

Regula se numește **principiul privilegiului minim**: fiecare program primește doar drepturile de care are nevoie. La fel ca în [Lab 3.1](Lab3.1-Permisiuni), unde Nginx rula ca `www-data` și nu putea citi orice fișier. Site-ul cafenelei citește și scrie rânduri în `cafenea`. Atât.

</details>

## 2. Crearea utilizatorului

```sql
CREATE USER 'boabe_app'@'localhost' IDENTIFIED BY 'Cafea-Buna-2026';
```

| Parte | Ce înseamnă |
| ----- | ----------- |
| `'boabe_app'` | numele utilizatorului. `app` arată că e al aplicației, nu al unei persoane |
| `@'localhost'` | se poate conecta **doar** din container. Din altă parte, chiar cu parola corectă, nu intră |
| `IDENTIFIED BY '...'` | parola. MySQL nu o păstrează în clar, ci ca hash, ca `password_hash` din PHP |

Utilizatorul există, dar nu are încă niciun drept. Îi dați exact ce îi trebuie:

```sql
GRANT SELECT, INSERT, UPDATE, DELETE ON cafenea.* TO 'boabe_app'@'localhost';
```

| Parte | Ce înseamnă |
| ----- | ----------- |
| `SELECT, INSERT, UPDATE, DELETE` | poate citi, adăuga, modifica și șterge **rânduri** |
| `ON cafenea.*` | doar în baza `cafenea`, în toate tabelele ei |

Nu primește `CREATE`, `ALTER`, `DROP`: structura tabelelor o schimbați voi, ca administrator, nu site-ul.

Verificați:

```sql
SHOW GRANTS FOR 'boabe_app'@'localhost';
```

```text
+--------------------------------------------------------------------------------+
| Grants for boabe_app@localhost                                                 |
+--------------------------------------------------------------------------------+
| GRANT USAGE ON *.* TO `boabe_app`@`localhost`                                  |
| GRANT SELECT, INSERT, UPDATE, DELETE ON `cafenea`.* TO `boabe_app`@`localhost` |
+--------------------------------------------------------------------------------+
```

`USAGE` înseamnă doar „are voie să se conecteze”.

## 3. Conectarea ca `boabe_app`

Ieșiți din `mysql` și conectați-vă ca noul utilizator, **fără** `sudo`:

```bash
mysql -u boabe_app -p cafenea
```

`-p` cere parola. Nu apare pe ecran în timp ce o tastați.

```sql
SHOW DATABASES;
SELECT COUNT(*) FROM rezervari;
```

**Predicție:** ce baze de date vede `boabe_app`?

<details>
<summary>Ce se întâmplă</summary>

```text
+--------------------+
| Database           |
+--------------------+
| cafenea            |
| information_schema |
| performance_schema |
+--------------------+
```

Doar `cafenea` și două baze de informații, disponibile oricui. `mysql` și `sys` nu există pentru el. Rezervările le citește fără probleme.

</details>

## 4. Experiment: ce nu are voie

Tot ca `boabe_app`, încercați:

```sql
DROP TABLE produse;
SELECT * FROM mysql.user;
CREATE DATABASE alta;
```

**Predicție:** care reușește?

<details>
<summary>Ce se întâmplă</summary>

Niciuna:

```text
ERROR 1142 (42000): DROP command denied to user 'boabe_app'@'localhost' for table 'produse'
ERROR 1142 (42000): SELECT command denied to user 'boabe_app'@'localhost' for table 'user'
ERROR 1044 (42000): Access denied for user 'boabe_app'@'localhost' to database 'alta'
```

Chiar dacă cineva ar reuși să trimită comenzi SQL prin site, ar fi oprit aici. Ar putea în continuare să citească și să șteargă rezervări. De aceea, în Laboratorul 16 învățați cum să nu-i dați deloc această ocazie.

</details>

Ieșiți cu `exit`. Încercați și o parolă greșită:

```bash
mysql -u boabe_app -p cafenea
```

```text
ERROR 1045 (28000): Access denied for user 'boabe_app'@'localhost' (using password: YES)
```

## 5. Unde va sta parola?

În Laboratorul 15, programul PHP se va conecta cu `boabe_app` și parola lui. Parola va fi scrisă într-un fișier PHP, ca hash-ul parolei de administrator din [Lab 10.3](Lab10.3-Sesiuni-si-autentificare). Diferența: aici trebuie parola **în clar**, pentru că PHP o trimite serverului MySQL.

> **Întrebare:** ce trebuie să fie adevărat despre acel fișier? Gândiți-vă la [Lab 8.1](Lab8.1-PHP-pe-server).

<details>
<summary>Răspuns</summary>

Nu trebuie să poată fi descărcat din browser. Cât timp Nginx trimite fișierele `.php` la PHP-FPM, codul nu ajunge la vizitator. Dar o greșeală de configurare l-ar arăta pe tot, cu parola. De aceea, fișierul cu parola se pune într-un folder blocat în Nginx sau, și mai bine, în afara folderului site-ului. Tema 2 cere exact asta, la S3.

</details>

> [!IMPORTANT]
> În Tema 2: baza voastră se numește `app_NUME`, iar utilizatorul `NUME_app`, cu drepturi doar pe `app_NUME`. Cerința D3 cere captura cu `SHOW GRANTS`. Comenzile sunt aceleași ca mai sus.

## Checkpoint

* De ce nu se conectează site-ul ca `root`?
* Ce înseamnă `'boabe_app'@'localhost'`?
* Ce drepturi are `boabe_app`? Ce nu poate face?
* Ce arată `SHOW GRANTS`?
* De ce trebuie protejat fișierul care va conține parola utilizatorului MySQL?

**Pasul următor:** [4. Copia de siguranță](Lab14.4-Copia-de-siguranta)
