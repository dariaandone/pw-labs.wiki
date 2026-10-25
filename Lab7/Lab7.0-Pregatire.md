# Laborator 7: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 7 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Formulare**.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab7.sh | bash
```

Comanda descarcă un script de pe GitHub și îl rulează. Scriptul:

1. instalează Nginx;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 6, plus pagina `rezervare.html`, unde veți scrie formularul, și pagina `multumim.html`;
3. configurează Nginx să servească acest folder;
4. verifică dacă serverul răspunde.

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
sudo apt-get install -y nginx
mkdir -p ~/site
# ... aici scriptul creează fișierele site-ului ...
chmod o+x ~
sudo tee /etc/nginx/sites-available/default  # scrie configurația de mai jos
sudo nginx -t
sudo service nginx restart
```

Configurația scrisă de script:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    root /home/student/site;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

Față de laboratoarele anterioare, `root` nu mai este `/var/www/html`, ci folderul vostru, `/home/student/site`. Fișierele vă aparțin, deci le puteți modifica fără `sudo`. `chmod o+x ~` permite lui `www-data` să treacă prin folderul vostru personal până la site (vă amintiți din [Lab 3.1](Lab3.1-Permisiuni)?).

Ca să citească `index.html`, `www-data` trebuie să **treacă prin fiecare folder** de pe drum. Permisiunea `x` pe un folder înseamnă „aveți voie să treceți prin el":

```mermaid
flowchart LR
    W(["www-data<br/>(Nginx)"]) --> R["/<br/>x pentru toți"]
    R --> H["/home<br/>x pentru toți"]
    H --> S["/home/student<br/>fără x pentru ceilalți<br/>→ chmod o+x ~"]
    S --> D["/home/student/site"]
    D --> F["index.html"]

    classDef ok fill:#d4edda,stroke:#28a745,color:#000
    classDef fix fill:#fff3cd,stroke:#e0a800,color:#000
    class R,H,D,F ok
    class S fix
```

Fără `chmod o+x ~`, drumul se oprește la folderul `student`, iar Nginx răspunde cu `403`. Comanda adaugă (`+x`) dreptul de trecere pentru *others* (`o`), adică oricine altcineva decât voi și grupul vostru. Nu îi dă voie să listeze sau să citească alte fișiere din folder.

</details>

## 3. Verificați

Deschideți în browser `http://IP:PORT_SITE`. Ar trebui să vedeți pagina **Boabe, cafenea de cartier**, cu meniul de navigare pe orizontală și galeria pe trei coloane.

## 4. Deschideți site-ul în VS Code

În acest laborator scrieți mult cod, așa că lucrați în VS Code, nu în `nano`:

1. Conectați-vă la container din VS Code, cu **Remote-SSH**, ca în [Conectare](Lab1.1-Conectare).
2. **File → Open Folder...** și alegeți `/home/student/site`.
3. Modificați un fișier, salvați cu **Ctrl+S** (pe Mac, **Cmd+S**) și reîmprospătați browserul cu **F5**.

Ce găsiți în folder:

| Fișier | Ce conține |
| ------ | ---------- |
| `index.html`, `meniu.html`, `contact.html` | paginile de la finalul Laboratorului 6 |
| `rezervare.html` | pagina în care veți scrie formularul |
| `multumim.html` | pagina afișată după trimiterea formularului |
| `css/stil.css` | stilul de la finalul Laboratorului 6 |
| `imagini/` | logo-ul și imaginile din galerie |

## Context pentru AI

Când întrebați un asistent AI ceva despre acest laborator, lipiți întâi textul de mai jos. Fără el, AI-ul nu știe în ce mediu lucrați și vă poate da comenzi care nu merg la voi, de exemplu `systemctl`.

```text
Lucrez la un laborator de tehnologii web. Mediul meu:
- un container Docker cu Ubuntu 24.04, la care mă conectez prin SSH;
- containerul nu rulează systemd: serviciile se gestionează cu
  "sudo service nginx start|reload|restart", nu cu systemctl;
- serverul web este Nginx și servește folderul ~/site
  (index.html, meniu.html, contact.html, rezervare.html, multumim.html, css/stil.css, imagini/);
- deschid site-ul din browserul de pe laptop, la http://IP:PORT_SITE;
- folosesc doar HTML și CSS simplu: fără Bootstrap, Tailwind sau JavaScript.
Azi scriu formularul de rezervare: câmpuri, validare în browser, GET și POST, stil.
Sunt începător: explică-mi de ce, nu doar ce să scriu,
și nu-mi rescrie fișierele întregi.
```

Regulile pentru folosirea AI-ului sunt în [Lucrul cu AI](Lucrul-cu-AI). Pe scurt: paginile marcate **Lucru manual** le faceți fără AI, iar ultima pagină a laboratorului este dedicată lucrului cu AI.

**Pasul următor:** [1. Elementele unui formular](Lab7.1-Elementele-formularului)
