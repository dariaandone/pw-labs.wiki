# Laborator 10: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 10 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Cookie-uri și sesiuni**. Construiți panoul de administrare cu lista rezervărilor și îl protejați cu parolă.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab10.sh | bash
```

Scriptul:

1. instalează Nginx și PHP;
2. pornește PHP-FPM;
3. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 9 și folderul `~/date` cu câteva rezervări făcute de clienți în ultimele zile;
4. configurează Nginx pentru PHP;
5. verifică dacă serverul răspunde.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, iar datele existente în `date-vechi-...`.

## 3. Verificați

Deschideți `http://IP:PORT_SITE`, apoi faceți o rezervare din formular. Trebuie să ajungeți la pagina de mulțumire, iar rezervarea să apară la sfârșitul fișierului:

```bash
tail -n 3 ~/date/rezervari.csv
```

Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. Într-un terminal, jurnalul de erori, tot laboratorul:

```bash
sudo tail -f /var/log/nginx/error.log
```

3. Un al doilea terminal pentru comenzi.

Ce găsiți:

| Fișier | Ce conține |
| ------ | ---------- |
| `rezervare.php` | formularul, trimis cu POST la `rezerva.php` |
| `rezerva.php` | verifică datele (`422` la erori), le salvează, trimite la `multumim.php` |
| `meniu.php` | meniul, cu căutare |
| `parti/functii.php` | `pret()`, `esteDeschis()`, `e()`, `cauta()` și constanta `FISIER_REZERVARI` |
| `parti/antet.php`, `parti/subsol.php` | începutul și sfârșitul paginilor |
| `~/date/rezervari.csv` | rezervările, câte una pe linie, în afara folderului site-ului |

Ordinea coloanelor din `rezervari.csv`:

| Poziție | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| ------- | - | - | - | - | - | - | - | - | - | - | -- |
| Câmp | trimisă la | data | ora | persoane | zona | nume | telefon | e-mail | ocazie | mesaj | newsletter |

**Pasul următor:** [1. Panoul de administrare](Lab10.1-Panoul-de-administrare)
