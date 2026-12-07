# Laborator 8: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 8 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Primul PHP**. Până acum, serverul trimitea fișiere. De azi, serverul **rulează programe** care construiesc pagina în momentul cererii.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab8.sh | bash
```

Comanda descarcă un script de pe GitHub și îl rulează. Scriptul:

1. instalează Nginx și **PHP**;
2. pornește **PHP-FPM**, programul care va rula fișierele PHP (despre el, în pagina 1);
3. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 7, cu tot cu formularul de rezervare;
4. configurează Nginx să servească acest folder, **la fel ca până acum**: legătura dintre Nginx și PHP o faceți voi, în pagina 1;
5. verifică dacă serverul răspunde.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200.
```

> [!NOTE]
> Dacă vi se cere parola, este parola utilizatorului `student`. Nu apare pe ecran în timp ce o tastați.

> [!TIP]
> Dacă rulați scriptul a doua oară, site-ul existent nu se pierde: e mutat într-un folder `site-vechi-...`, lângă `site`.

<details>
<summary>Ce face scriptul, pe larg</summary>

Partea importantă, fără fișierele site-ului:

```bash
sudo apt-get update
sudo apt-get install -y nginx php-fpm php-cli php-mbstring
sudo service php8.3-fpm start
mkdir -p ~/site
# ... aici scriptul creeaza fisierele site-ului ...
chmod o+x ~
sudo tee /etc/nginx/sites-available/default  # aceeasi configuratie ca in Laboratorul 7
sudo nginx -t
sudo service nginx restart
```

| Pachet | Ce conține |
| ------ | ---------- |
| `php-fpm` | serverul care rulează fișierele PHP la cererea lui Nginx |
| `php-cli` | comanda `php`, ca să rulați PHP direct din terminal |
| `php-mbstring` | funcții pentru text cu diacritice (le folosiți în Laboratorul 9) |

`8.3` este versiunea de PHP din Ubuntu 24.04, sistemul din container. Pe alt sistem, numele serviciului poate avea alt număr.

</details>

## 3. Verificați

Deschideți în browser `http://IP:PORT_SITE`. Ar trebui să vedeți pagina **Boabe, cafenea de cartier**, iar la **Rezervare**, formularul din Laboratorul 7.

În terminal:

```bash
php -v
```

Prima linie trebuie să înceapă cu `PHP 8.3`.

## 4. Deschideți site-ul în VS Code

1. Conectați-vă la container din VS Code, cu **Remote-SSH**, ca în [Conectare](Lab1.1-Conectare).
2. **File → Open Folder...** și alegeți `/home/student/site`.
3. Deschideți și un terminal în VS Code: **Terminal → New Terminal**. Comenzile din acest laborator le puteți rula acolo.

> [!TIP]
> Opțional: instalați în VS Code extensia **PHP Intelephense**. Când vă întreabă, alegeți să o instalați pe server (în container). Vă subliniază greșelile de scriere înainte să deschideți pagina în browser.

Ce găsiți în folder:

| Fișier | Ce conține |
| ------ | ---------- |
| `index.html`, `meniu.html`, `contact.html` | paginile de la finalul Laboratorului 7 |
| `rezervare.html` | formularul de rezervare, cu validare în browser și `method="post"` |
| `multumim.html` | pagina afișată după trimiterea formularului |
| `css/stil.css` | stilul site-ului, cu tot cu formularul |
| `imagini/` | logo-ul și imaginile din galerie |

**Pasul următor:** [1. PHP pe server](Lab8.1-PHP-pe-server)
