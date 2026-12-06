# 4. Copia de siguranță

**Obiectiv:** salvați toată baza de date într-un fișier cu `mysqldump`, refaceți-o după o ștergere și vedeți de ce copia nu are ce căuta în folderul site-ului.

## 1. Salvarea

Într-un terminal Linux:

```bash
sudo mysqldump cafenea > ~/cafenea.sql
ls -lh ~/cafenea.sql
```

`mysqldump` scrie baza de date ca **o listă de comenzi SQL**: cele care ar crea-o din nou, de la zero. `>` trimite rezultatul în fișier.

Uitați-vă în el:

```bash
grep -n "CREATE TABLE\|INSERT INTO\|DROP TABLE" ~/cafenea.sql | cut -c1-80
```

```text
22:DROP TABLE IF EXISTS `categorii`;
25:CREATE TABLE `categorii` (
39:INSERT INTO `categorii` VALUES (3,'Băuturi reci'),(1,'Cafea'),(2,'Deserturi');
47:DROP TABLE IF EXISTS `produse`;
50:CREATE TABLE `produse` (
69:INSERT INTO `produse` VALUES (1,'Espresso',10.00,12.00,1,1),(2,'Cappuccino',12.00,...
...
```

Pentru fiecare tabel: șterge-l dacă există, creează-l, pune rândurile înapoi. Le recunoașteți pe toate: sunt comenzile din Laboratoarele 11–13. Deschideți fișierul și în VS Code.

> **Întrebare:** de ce nu copiați pur și simplu fișierele din `/var/lib/mysql`?

<details>
<summary>Răspuns</summary>

Pentru că serverul lucrează cu ele chiar în timp ce le copiați: o parte din date e încă în memorie, iar o copie făcută în acel moment poate fi stricată. Apoi, fișierele acelea pot fi citite doar de aceeași versiune de MySQL. Fișierul `.sql` e text, merge pe orice server MySQL și se poate citi de un om.

</details>

## 2. Experiment: dezastrul

Copia există. Acum, ce se teme orice administrator:

```bash
sudo mysql -e "DROP DATABASE cafenea"
sudo mysql -e "SHOW DATABASES"
```

`cafenea` nu mai există. Deschideți panoul de administrare: încă merge, pentru că site-ul citește tot din fișierul CSV. Din Laboratorul 15, ar da eroare.

## 3. Refacerea

Fișierul conține tabelele, dar nu și baza. O creați goală, apoi îi trimiteți fișierul, ca în [Lab 11.4](Lab11.4-Adaugarea-datelor):

```bash
sudo mysql -e "CREATE DATABASE cafenea"
sudo mysql cafenea < ~/cafenea.sql
sudo mysql cafenea -e "SELECT COUNT(*) FROM rezervari; SELECT * FROM categorii ORDER BY id;"
```

Totul e la loc: rezervările, produsele, categoriile, cheia străină, indexul `idx_data`.

**Predicție:** utilizatorul `boabe_app` mai are acces la `cafenea`?

```bash
mysql -u boabe_app -p cafenea -e "SELECT COUNT(*) FROM produse"
```

<details>
<summary>Ce se întâmplă</summary>

Da. Utilizatorii și drepturile lor nu stau în baza `cafenea`, ci în baza `mysql` a serverului. Dreptul a fost dat pe numele `cafenea.*`, iar baza nouă are același nume.

Asta înseamnă și că `mysqldump cafenea` **nu** salvează utilizatorul. Pe un server nou, `CREATE USER` și `GRANT` se fac din nou.

</details>

> [!TIP]
> O copie de siguranță pe care nu ați încercat niciodată s-o refaceți e doar o speranță. Ce ați făcut acum, ștergerea urmată de refacere, e singurul fel în care știți sigur că o copie e bună.

## 4. Experiment: copia în locul greșit

Un administrator grăbit pune copia lângă site, „ca s-o descarce mai ușor”:

```bash
cp ~/cafenea.sql ~/site/
curl -s -o /dev/null -w "%{http_code}\n" localhost/cafenea.sql
```

**Predicție:** ce cod primiți? Ce poate citi oricine?

<details>
<summary>Ce se întâmplă</summary>

`200`. Nginx trimite orice fișier din `root`, iar `.sql` e un fișier ca oricare altul. Oricine ghicește adresa descarcă toată baza de date:

```bash
curl -s localhost/cafenea.sql | grep -o "Ioana Rădulescu[^)]*"
```

```text
Ioana Rădulescu','0744555666','ioana@example.com','aniversare','Aducem noi tortul.',1
```

Numele, telefoanele și e-mailurile tuturor clienților. Într-o aplicație cu conturi, și hash-urile parolelor. Nu e nevoie de niciun atac: doar de un nume de fișier ușor de ghicit, ca `backup.sql` sau `baza.sql`. Există programe care încearcă automat astfel de nume, ca în discuția despre listarea folderelor din [Lab 3.1](Lab3.1-Permisiuni).

</details>

Ștergeți-l imediat:

```bash
rm ~/site/cafenea.sql
```

Copiile de siguranță stau **în afara** folderului site-ului, ca `~/date` din [Lab 9.4](Lab9.4-Salvarea-rezervarilor).

> [!IMPORTANT]
> Tema 2 cere `baza.sql`, făcut cu `mysqldump`, în arhiva predată, dar **nu** în folderul aplicației de pe server (cerința S3). Faceți exportul în folderul personal, de exemplu `sudo mysqldump app_NUME > ~/baza.sql`.

## 5. Ce urmează

Baza de date e gata: tabele legate, date cu tipuri, un index, un utilizator pentru site, o copie de siguranță. Site-ul încă citește rezervările din fișierul CSV.

În Laboratorul 15, PHP se conectează ca `boabe_app`, iar meniul și panoul de administrare încep să citească din MySQL.

## Checkpoint

* Ce conține fișierul făcut de `mysqldump`?
* Cum refaceți o bază de date dintr-un fișier `.sql`?
* De ce `mysqldump cafenea` nu salvează și utilizatorul `boabe_app`?
* Ce se întâmplă dacă puneți copia în `~/site`?
* De ce trebuie încercată refacerea, nu doar salvarea?

**Pasul următor:** [Provocări opționale](Lab14-Provocari)

**Laboratorul următor:** [Laborator 15: Pregătire](Lab15.0-Pregatire)
