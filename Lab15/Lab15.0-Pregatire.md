# Laborator 15: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 15 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **PHP și MySQL**. Până acum, site-ul citea fișiere, iar baza de date stătea separat, în terminal. De azi, programele PHP vorbesc cu MySQL: meniul și panoul de administrare se construiesc din tabele.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab15.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 10: meniul încă scris în `meniu.php`, panoul încă citește fișierul CSV;
3. creează baza de date `cafenea` de la finalul Laboratorului 14: produse cu categorii, rezervări, indexul `idx_data` și utilizatorul `boabe_app`, cu parola `Cafea-Buna-2026`;
4. configurează Nginx pentru PHP;
5. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

## 3. Verificați

Deschideți `http://IP:PORT_SITE/meniu.php` și panoul, `http://IP:PORT_SITE/admin/rezervari.php` (parola `cafea-buna`).

În terminal, verificați că utilizatorul aplicației se poate conecta:

```bash
mysql -u boabe_app -p cafenea -e "SELECT COUNT(*) FROM produse;"
```

Parola e `Cafea-Buna-2026`. Trebuie să vedeți 9 produse.

Dacă primiți `503` sau `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`. Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. Un terminal cu jurnalul de erori, deschis tot laboratorul:

```bash
sudo tail -f /var/log/nginx/error.log
```

3. Un al doilea terminal pentru MySQL: `sudo mysql cafenea`.
4. Un al treilea terminal pentru comenzi obișnuite.

**Pasul următor:** [1. Conexiunea din PHP](Lab15.1-Conexiunea-din-PHP)
