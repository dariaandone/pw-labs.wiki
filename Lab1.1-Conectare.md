# 1. Conectarea la server

**Obiectiv:** vă conectați la containerul vostru Linux prin **SSH**.

## De ce aveți nevoie

Veți primi următoarele date:

* adresa serverului (`IP`);
* portul SSH (`PORT_SSH`);
* utilizatorul: `student`;
* parola.

## Varianta A: din terminal

Puteți folosi **PowerShell** în Windows sau un terminal în Linux/macOS.

Executați:

```bash
ssh student@IP -p PORT_SSH
```

Înlocuiți `IP` și `PORT_SSH` cu valorile primite la laborator.

### Prima conectare

La prima conectare este posibil să apară o întrebare referitoare la amprenta serverului.

Scrieți:

```text
yes
```

și apăsați **Enter**.

Apoi introduceți parola.

> **Important:** parola nu este afișată în terminal în timp ce o tastați — nici măcar sub formă de steluțe. Acest comportament este normal.

Dacă autentificarea a reușit, veți vedea un prompt asemănător cu:

```text
student@web5:~$
```

Numele containerului (`web5` în exemplu) poate fi diferit pentru fiecare participant.

## Varianta B: din VS Code

Dacă preferați să lucrați direct în **Visual Studio Code**, puteți folosi extensia **Remote - SSH**.

### 1. Instalați extensia

În VS Code, instalați extensia **Remote - SSH**.

### 2. Configurați conexiunea SSH

Apăsați **F1** și căutați:

```text
Remote-SSH: Open SSH Configuration File
```

Alegeți fișierul de configurare din folderul `.ssh`.

Adăugați următoarea configurație:

```text
Host serverul-meu
    HostName IP
    User student
    Port PORT_SSH
```

Înlocuiți `IP` și `PORT_SSH` cu valorile primite.

### 3. Conectați-vă la server

Apăsați din nou **F1** și alegeți:

```text
Remote-SSH: Connect to Host...
```

Selectați:

```text
serverul-meu
```

Introduceți parola atunci când vi se solicită.

> La prima conectare, VS Code va instala automat pe server componentele necesare pentru conexiunea Remote-SSH. Prima conectare poate dura puțin mai mult.

### 4. Deschideți terminalul

În VS Code, deschideți terminalul cu:

**Ctrl + `**

Verificați că terminalul este conectat la serverul vostru. Comenzile executate aici vor rula pe server, nu pe calculatorul personal.

## Verificarea conexiunii

În terminal executați:

```bash
hostname
```

Comanda trebuie să afișeze numele containerului vostru, de exemplu:

```text
web5
```

Dacă primiți numele containerului, conexiunea SSH funcționează.

## Întrebare de reflecție

Ce înseamnă `-p` în comanda:

```bash
ssh student@IP -p PORT_SSH
```

De ce nu folosim portul SSH implicit, `22`?

<details>
<summary>Indiciu</summary>

SSH folosește implicit portul `22`. În laborator, mai multe containere rulează pe același laptop, astfel încât fiecare container are un port SSH diferit expus către exterior.

</details>

**Pasul următor:** [2. Terminal](Lab1-2-Terminal)
