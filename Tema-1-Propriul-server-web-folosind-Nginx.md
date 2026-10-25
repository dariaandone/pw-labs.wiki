# Tema 1: Propriul server web folosind Nginx

## Pe scurt

Vă instalați propriul server Linux într-o mașină virtuală, pe laptopul vostru, și publicați pe el două site-uri cu Nginx. Este ce ați făcut în laborator în containere, dar de data aceasta construiți totul de la zero, pe calculatorul vostru.

|  |  |
| --- | --- |
| Ce predați | un raport PDF, cu capturi de ecran și explicații |
| Unde predați | prin e-mail, la dariaandone03@gmail.com |
| Termen | luni, 9 noiembrie 2026, ora 23:59 |
| Ce vă trebuie | un laptop cu Windows, cel puțin 8 GB de memorie RAM și 25 GB liberi pe disc |

Tema are trei părți:

1. **Partea A**, ghidată pas cu pas: instalați VirtualBox și Ubuntu Server și vă conectați la server din PowerShell și din VS Code.
2. **Partea B**, doar cu cerințe: configurați Nginx cu două site-uri. Aici nu primiți comenzile; folosiți ce ați învățat în cadrul laboratorului.
3. **Partea C**, experimente: faceți o predicție, o verificați și explicați rezultatul.

**Nu ștergeți mașina virtuală după ce predați tema.** Este serverul pe care veți lucra la Tema 2 (HTML și CSS) și la Tema 3 (PHP și MySQL).


## Datele voastre personale

Fiecare student are propriile nume și porturi. Completați tabelul de mai jos **înainte să începeți** și folosiți exact aceste valori în toată tema. Capturile de ecran cu alte nume nu sunt acceptate.

| Ce | Regula | Exemplu: Ioana Popescu, nr. 17 | Valoarea voastră |
| --- | --- | --- | --- |
| `N` | numărul vostru din lista grupei | 17 |  |
| Numele serverului | `srv-` + numele de familie, cu litere mici, fără diacritice | `srv-popescu` |  |
| Utilizatorul | inițiala prenumelui + numele de familie, cu litere mici, fără diacritice | `ipopescu` |  |
| Portul SSH | 2200 + N | 2217 |  |
| Portul site-ului | 8000 + N | 8017 |  |
| Primul site | numele de familie + `.local` | `popescu.local` |  |
| Al doilea site | `blog-` + numele de familie + `.local` | `blog-popescu.local` |  |

Dacă numele de familie are mai multe părți, folosiți-o pe prima. De exemplu, pentru Maria Ionescu-Pop: `srv-ionescu`, `mionescu`.

În restul temei, unde vedeți valorile din exemplu (`2217`, `ipopescu`, `popescu.local` etc.), le înlocuiți cu ale voastre.

## Partea A: mașina virtuală

Urmați pașii în ordine. La pașii marcați cu **Captura A1**, **A2** etc. faceți o captură de ecran pentru raport (cu **Win+Shift+S**).

### A1. Instalați VirtualBox

1. Intrați pe [virtualbox.org/wiki/Downloads](https://www.virtualbox.org/wiki/Downloads) și descărcați **Windows hosts**.
2. Rulați fișierul descărcat și lăsați toate opțiunile implicite.
3. Dacă apare un avertisment despre **Python** sau **win32api** (*Missing Dependencies*), apăsați **Yes**. Nu aveți nevoie de ele.
4. Dacă apare un avertisment că rețeaua se va întrerupe pentru câteva secunde, apăsați **Yes**. Windows poate cere și permisiunea de a instala drivere: acceptați.

> **Imagine:** fereastra principală VirtualBox, după instalare.

### A2. Descărcați Ubuntu Server

De pe [ubuntu.com/download/server](https://ubuntu.com/download/server), descărcați **Ubuntu Server 26.04.1 LTS**. Fișierul se numește `ubuntu-26.04.1-live-server-amd64.iso` și are aproximativ 3 GB. Nu îl deschideți, lăsați-l în *Downloads*.

Alegeți varianta **Server**, nu **Desktop**. Veți lucra pe server din VS Code, de pe Windows, așa că nu aveți nevoie de interfață grafică în mașină. Varianta Server are nevoie de mai puțină memorie și merge mai repede.

### A3. Creați mașina

1. În VirtualBox, apăsați **New**.
2. Completați:
   - **Name:** numele serverului vostru, de exemplu `srv-popescu`;
   - **ISO Image:** fișierul descărcat la pasul A2.
3. VirtualBox recunoaște singur sistemul: **Type: Linux**, **Version: Ubuntu (64-bit)**.
4. **Opriți instalarea automată.** Căutați opțiunea **Unattended Installation**. În funcție de versiunea VirtualBox, este o bifă **Skip Unattended Installation**, pe care o bifați, sau o secțiune separată, pe care o lăsați dezactivată. Altfel, VirtualBox instalează Ubuntu singur, cu utilizatorul `vboxuser`, și nu vă mai puteți alege numele.
5. **Hardware:** **Base Memory** 2048 MB și **Processors** 2.
6. **Hard Disk:** **Create a Virtual Hard Disk Now**, 20 GB. Lăsați nebifat **Pre-allocate Full Size**: fișierul ocupă pe disc doar cât folosește mașina.
7. Apăsați **Finish**. **Nu porniți încă mașina.**


### A4. Configurați rețeaua

Mașina folosește rețeaua **NAT**: iese pe Internet prin laptop, dar laptopul nu o vede direct. Ca să ajungeți la ea, deschideți pe laptop două „uși” care duc spre porturile din mașină. Este aceeași idee ca la containerele din laborator.

1. Selectați mașina → **Settings** → **Network** → **Adapter 1**. Lăsați **Attached to: NAT**.
2. Deschideți **Port Forwarding** (în unele versiuni, sub **Advanced**).
3. Adăugați două reguli cu butonul **+**:

| Name | Protocol | Host IP | Host Port | Guest IP | Guest Port |
| --- | --- | --- | --- | --- | --- |
| ssh | TCP | 127.0.0.1 | 2200 + N | (gol) | 22 |
| web | TCP | 127.0.0.1 | 8000 + N | (gol) | 80 |

4. **OK**, apoi din nou **OK**.

*Host Port* este portul de pe laptop, diferit pentru fiecare student. *Guest Port* este portul din mașină și este același pentru toată lumea: 22 pentru SSH, 80 pentru site-uri. `127.0.0.1` înseamnă că ușile se deschid doar pentru laptopul vostru, nu și pentru restul rețelei.


**Captura A1:** fereastra *Port Forwarding*, cu regulile voastre.

### A5. Instalați Ubuntu

Apăsați **Start**. Instalarea se face numai din tastatură: săgeți, **Tab**, **Space** pentru bife, **Enter** pentru confirmare. Ca să scoateți mouse-ul din fereastra mașinii, apăsați **Ctrl din dreapta**.

1. Alegeți **Try or Install Ubuntu Server** și așteptați un minut.
2. **Language:** English. Mesajele de eroare în engleză se caută mai ușor pe Internet.
3. **Keyboard:** English (US).
4. **Type of install:** **Ubuntu Server**, nu varianta *minimized*.
5. **Network:** trebuie să apară o adresă de tipul `10.0.2.15`. Lăsați așa → **Done**.
6. **Proxy:** gol → **Done**.
7. **Mirror:** așteptați câteva secunde. Când apare mesajul *This mirror location passed tests*, coborâți cu **Tab** la **Done** și apăsați **Enter**. Nu așteptați să se oprească textul din fereastră: este doar jurnalul testului.
8. **Storage:** **Use an entire disk** → **Done** → **Continue**. Este discul virtual de 20 GB creat la pasul A3, nu discul laptopului. Nu veți pierde nimic de pe Windows. Când apare fereastra *Confirm destructive action*, alegeți **Continue**. Se formatează doar discul virtual al mașinii.
9. **Profile:**
   - **Your name:** numele vostru;
   - **Your server's name:** numele serverului, de exemplu `srv-popescu`;
   - **Pick a username:** utilizatorul vostru, de exemplu `ipopescu`;
   - **Password:** o parolă pe care o țineți minte. Veți avea nevoie de ea la fiecare `sudo`.
10. **Ubuntu Pro:** **Skip for now**.
11. **SSH:** **bifați Install OpenSSH server**, cu Space. Fără ea nu vă puteți conecta din PowerShell sau din VS Code.
12. **Featured snaps:** nu bifați nimic → **Done**.
13. Așteptați finalul instalării (între 5 și 15 minute), apoi **Reboot Now**. Dacă apare mesajul *Please remove the installation medium*, apăsați **Enter**.


### A6. Primii pași pe server

1. În fereastra mașinii, autentificați-vă cu utilizatorul și parola alese la instalare. Parola nu apare pe ecran cât timp o tastați.
2. Actualizați lista pachetelor și instalați actualizările disponibile:

```bash
sudo apt update && sudo apt upgrade -y
```

3. Verificați spațiul disponibil pe sistemul de fișiere:

```bash
df -h /
```

De aici înainte nu mai lucrați în fereastra mașinii, unde copy-paste nu funcționează, ci din PowerShell sau din VS Code, conectați la server prin SSH.


### A7. Conectați-vă din PowerShell

Pe laptop, deschideți **PowerShell** și scrieți, cu portul și utilizatorul vostru:

```powershell
ssh -p 2217 ipopescu@127.0.0.1
```

La prima conectare, răspundeți `yes`, apoi scrieți parola. Verificați că sunteți pe serverul vostru:

```bash
hostnamectl; whoami; date
```

**Captura A2:** PowerShell, conectat la server, cu rezultatul comenzii `hostnamectl; whoami; date`.

### A8. Conectați-vă din VS Code

Lucrați exact ca la laborator, doar că pe serverul vostru.

1. În VS Code, instalați extensia **Remote - SSH** (de la Microsoft), dacă nu o aveți.
2. **F1** → **Remote-SSH: Open SSH Configuration File...** → alegeți fișierul din folderul vostru de utilizator (`C:\Users\...\.ssh\config`).
3. Adăugați la final, cu datele voastre:

```text
Host tema1
    HostName 127.0.0.1
    Port 2217
    User ipopescu
```

4. Salvați, apoi **F1** → **Remote-SSH: Connect to Host...** → **tema1**. La întrebarea despre sistemul de operare, alegeți **Linux**, apoi scrieți parola.
5. Prima conectare durează 1-2 minute: VS Code instalează pe server componentele de care are nevoie.
6. Deschideți un terminal în VS Code (**Terminal → New Terminal**). Trebuie să vedeți promptul serverului, de exemplu `ipopescu@srv-popescu:~$`.


**Captura A3:** VS Code conectat la server, cu **SSH: tema1** vizibil în colțul din stânga jos și promptul serverului în terminal.

### A9. Salvați un punct de revenire înainte de configurarea Nginx

Faceți snapshot-ul acum: sistemul este actualizat (A6) și conectarea prin SSH merge (A7, A8), dar Nginx nu este încă instalat. Nu îl faceți mai târziu, după ce ați început Partea B.

1. Opriți mașina: `sudo poweroff`.
2. În VirtualBox, lângă numele mașinii, apăsați iconița cu listă → **Snapshots** → **Take**, cu numele `instalare-curata`.

Dacă stricați ceva mai târziu, reveniți la acest punct în câteva secunde (**Restore**), fără să reinstalați Ubuntu.


**Captura A4:** lista *Snapshots*, cu `instalare-curata`.

### Pornirea mașinii de acum încolo

Pentru că lucrați din VS Code, nu aveți nevoie de fereastra mașinii. Porniți-o din săgeata de lângă **Start** → **Headless Start**: mașina rulează în fundal, fără fereastră. Așteptați un minut, apoi vă conectați din VS Code. O opriți cu `sudo poweroff`.

## Partea B: serverul web

De aici primiți doar **ce trebuie să obțineți**, nu și comenzile. Totul a fost făcut deja în cadrul laboratorului: lângă fiecare cerință găsiți pagina din wiki unde a apărut. Lucrați din VS Code sau din PowerShell, conectați prin SSH.

> ⚠️ Pe mașina virtuală există `systemd`, spre deosebire de containerele din laborator. Merg atât `sudo service nginx reload`, cât și `sudo systemctl reload nginx`.

### Cerințele

| Nr. | Cerința | Unde ați mai văzut-o |
| --- | --- | --- |
| B1 | Nginx este instalat, rulează și pornește singur după repornirea mașinii. | [Lab 1.3](https://github.com/dariaandone/pw-labs/wiki/Lab1.3-Instalare-Nginx) |
| B2 | Există două site-uri, `popescu.local` și `blog-popescu.local`, ambele pe portul 80. Fiecare are fișierul lui de configurare în `/etc/nginx/sites-available/` și folderul lui în `/var/www/`. | [Lab 1.6](https://github.com/dariaandone/pw-labs/wiki/Lab1.6-Al-doilea-site), [Lab 2.3](https://github.com/dariaandone/pw-labs/wiki/Lab2.3-Virtual-hosts) |
| B3 | Fiecare site are o pagină `index.html` proprie, cu numele vostru și numele site-ului, ca să se vadă clar care dintre ele a răspuns. | [Lab 1.5](https://github.com/dariaandone/pw-labs/wiki/Lab1.5-Pagina-ta) |
| B4 | Fiecare site scrie cererile într-un jurnal separat: `/var/log/nginx/popescu.access.log` și `/var/log/nginx/blog-popescu.access.log`. | [Lab 1.4](https://github.com/dariaandone/pw-labs/wiki/Lab1.4-Cerere-si-raspuns) |
| B5 | Site-ul `popescu.local` are o pagină 404 proprie, care păstrează codul de răspuns `404`. | [Provocări Lab 1](https://github.com/dariaandone/pw-labs/wiki/Lab1-Provocari) |
| B6 | Din browserul de pe Windows, adresele `http://popescu.local:8017` și `http://blog-popescu.local:8017` afișează fiecare site-ul potrivit. | pasul de mai jos |

### Cum ajunge browserul la numele site-urilor (B6)

Windows nu știe că `popescu.local` înseamnă laptopul vostru. Îi spuneți asta în fișierul `hosts`:

1. Deschideți **Notepad ca administrator**: căutați *Notepad* în meniul Start, clic dreapta → **Run as administrator**.
2. **File → Open**, scrieți `C:\Windows\System32\drivers\etc\hosts` și alegeți **All Files** în colțul din dreapta jos.
3. Adăugați la final o linie, cu numele voastre:

```text
127.0.0.1    popescu.local    blog-popescu.local
```

4. Salvați.

Cererea ajunge la `127.0.0.1:8017`, adică la portul 80 din mașină, prin regula de port forwarding. Browserul trimite însă și numele scris în bara de adrese, iar Nginx alege site-ul după el.


### Capturile pentru partea B

- **Captura B1:** rezultatul comenzii `sudo nginx -T | grep -E "server_name|root|access_log|error_page"`.
- **Captura B2:** browserul de pe Windows, cu `http://popescu.local:8017`.
- **Captura B3:** browserul de pe Windows, cu `http://blog-popescu.local:8017`.
- **Captura B4:** browserul, cu o adresă inexistentă pe primul site (de exemplu `http://popescu.local:8017/nu-exista`), și rezultatul comenzii `curl -I -H "Host: popescu.local" localhost/nu-exista` din mașină.
- **Captura B5:** ultimele linii din fiecare dintre cele două jurnale (`sudo tail -n 3 ...`), după ce ați deschis ambele site-uri în browser.

În raport, pentru fiecare cerință, explicați în una-două propoziții ce ați făcut și de ce. Puneți și conținutul celor două fișiere de configurare, ca text, nu ca imagine.

## Partea C: experimente

Pentru fiecare experiment, scrieți în raport patru lucruri, în această ordine:

1. **Predicția:** ce credeți că se va întâmpla, scrisă **înainte** să rulați ceva. O predicție greșită nu se depunctează. O predicție „corectată” după aceea se vede.
2. **Ce ați făcut:** comenzile rulate.
3. **Ce s-a întâmplat:** o captură sau rezultatul copiat ca text.
4. **Explicația:** de ce s-a întâmplat așa, cu cuvintele voastre.

### C1. Serverul oprit

Opriți Nginx. Ce vede browserul de pe Windows la `http://popescu.local:8017`? Ce arată `curl -v localhost` în mașină? Porniți Nginx la loc.

### C2. Un nume necunoscut

Ce site răspunde la o cerere pentru un nume pe care nu l-ați configurat?

```bash
curl -H "Host: altceva.local" localhost
```

Dar dacă deschideți în browser `http://127.0.0.1:8017`, fără nume? De ce?

### C3. O greșeală în configurație

În configurația site-ului `blog-popescu.local`, ștergeți un `;` de la finalul unei linii. Ce spune `sudo nginx -t`? Ce se întâmplă cu cele două site-uri dacă dați totuși `reload`? Dar dacă dați `restart`? Reparați greșeala.

### C4. Cine vine la server?

Deschideți `http://popescu.local:8017` în browserul de pe Windows, apoi consultați ultima linie din `/var/log/nginx/popescu.access.log`.

1. Ce adresă IP apare în jurnal pentru client?
2. Ce adresă IP are mașina virtuală? Aflați-o folosind `ip a`.
3. Este adresa din jurnal una dintre cele două (a laptopului sau a mașinii)? Explicați de unde vine, urmărind traseul cererii dintre browser și server prin rețeaua NAT și regula de port forwarding.

**Indiciu:** revedeți configurația NAT și regulile de port forwarding din pasul A4.

## Raportul

Trimiteți raportul într-un e-mail la dariaandone03@gmail.com, cu **subiectul** `Tema 1 - Nume Prenume - grupa`, de exemplu `Tema 1 - Popescu Ioana - 1234`. Atașați **un singur fișier PDF**, numit `Tema1_Nume_Prenume.pdf`, cu următoarele secțiuni:

1. **Prima pagină:** numele, grupa și tabelul cu datele voastre personale, completat.
2. **Partea A:** capturile A1–A4, fiecare cu o propoziție despre ce arată.
3. **Partea B:** pentru fiecare cerință, ce ați făcut și de ce, apoi capturile B1–B5 și cele două fișiere de configurare, ca text.
4. **Partea C:** cele patru experimente, fiecare cu predicție, comenzi, rezultat și explicație.
5. **Cum am folosit AI:** două-trei propoziții, vedeți secțiunea următoare.

### Regulile pentru capturi

- Faceți capturile cu **Win+Shift+S** și lipiți-le direct în document (Word sau Google Docs), apoi salvați ca PDF.
- În fiecare captură din terminal trebuie să se vadă **promptul cu utilizatorul și numele serverului vostru**, de exemplu `ipopescu@srv-popescu:~$`. În capturile din browser trebuie să se vadă **bara de adrese**.
- Captura cu alte nume decât ale voastre, sau fără prompt și bară de adrese, nu este acceptată.
- Nu decupați capturile atât de mult încât să nu se mai vadă comanda rulată.
- Configurațiile și rezultatele lungi se pun ca **text**, într-un font cu lățime fixă (de exemplu Consolas), nu ca imagine.


### Secțiunea „Cum am folosit AI” din raport

Este obligatorie, dar scurtă: două-trei propoziții.

- **Dacă ați folosit AI:** spuneți la ce parte (de exemplu B2 sau C3), de ce l-ați folosit și ce ați făcut cu răspunsul (l-ați folosit ca atare, l-ați corectat, l-ați verificat în terminal).
- **Dacă nu ați folosit AI:** scrieți „Nu am folosit AI la această temă.”
