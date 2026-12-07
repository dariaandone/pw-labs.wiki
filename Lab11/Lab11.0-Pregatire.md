# Laborator 11: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 11 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Primul tabel în MySQL**. În [Lab 10.4](Lab10.4-Limitele-fisierelor) ați văzut unde nu mai ajunge un fișier CSV. De azi, datele cafenelei trec într-o bază de date.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab11.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și **MySQL**. Prima dată durează câteva minute: MySQL e un program mare;
2. pornește PHP-FPM și serverul MySQL;
3. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 10, cu panoul de administrare;
4. creează folderul `~/date` cu rezervările din ultimele zile și din următoarele două săptămâni;
5. configurează Nginx pentru PHP;
6. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, datele în `date-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

<details>
<summary>Ce face scriptul, pe larg</summary>

Partea nouă față de Laboratorul 10:

```bash
sudo apt-get install -y nginx php-fpm php-cli php-mbstring php-mysql mysql-server
printf '[client]\ndefault-character-set = utf8mb4\n' | sudo tee /etc/mysql/conf.d/romana.cnf
sudo service mysql start
sudo chmod 755 /var/run/mysqld
```

| Ce | De ce |
| -- | ----- |
| `mysql-server` | serverul MySQL, împreună cu programul `mysql`, prin care îi trimiteți comenzi |
| `php-mysql` | legătura dintre PHP și MySQL. O veți folosi în Laboratorul 15 |
| `romana.cnf` | îi spune programului `mysql` să trimită textul în UTF-8. Fără această setare, în container, diacriticele ar ajunge stricate în baza de date |
| `chmod 755 /var/run/mysqld` | în container, folderul prin care programele vorbesc cu MySQL rămâne uneori închis pentru toți, în afară de `root` |

</details>

## 3. Verificați

Deschideți `http://IP:PORT_SITE`. Site-ul cafenelei arată ca la finalul Laboratorului 10. Panoul de administrare, `http://IP:PORT_SITE/admin/rezervari.php`, se deschide cu parola `cafea-buna`.

În terminal:

```bash
sudo mysql -e "SELECT VERSION();"
```

Trebuie să vedeți versiunea serverului MySQL, de exemplu `8.0.46-0ubuntu0.24.04.5`.

Dacă primiți `Can't connect to local MySQL server through socket`, porniți MySQL:

```bash
sudo service mysql start
```

## 4. Pregătiți-vă locul de lucru

În acest laborator lucrați aproape numai în terminal, în programul `mysql`. Site-ul nu se schimbă.

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student`.
2. Un terminal pentru MySQL, deschis tot laboratorul (îl porniți în pagina 1).
3. Un al doilea terminal pentru comenzi obișnuite.

> [!TIP]
> Comenzile SQL sunt uneori lungi. Le puteți scrie întâi într-un fișier din VS Code, de exemplu `~/sql/lab11.sql`, apoi le copiați în terminal. La final aveți toate comenzile laboratorului într-un singur loc, utile la recapitulare.

**Pasul următor:** [1. Serverul MySQL](Lab11.1-Serverul-MySQL)
