# 3. HTTPS

**Obiectiv:** demonstrați că o parolă trimisă prin HTTP poate fi citită pe drum, configurați HTTPS și demonstrați că aceeași cerere nu mai poate fi citită.

Pentru această pagină folosiți un port nou, primit la laborator: `PORT_HTTPS`. Docker îl redirecționează către portul **443** din container, portul standard pentru HTTPS.

## Problema

În pagina anterioară ați văzut că parola călătorește în antetul `Authorization`, doar codificată. Acum o veți vedea interceptată.

`tcpdump` afișează pachetele care trec printr-o interfață de rețea:

```bash
sudo apt install -y tcpdump
```

> [!NOTE]
> `tcpdump -i lo` capturează traficul de pe interfața loopback, prin care trec cererile trimise la `localhost` din container. Experimentul demonstrează diferența dintre HTTP în clar și traficul TLS într-un mediu controlat; nu demonstrează că orice trafic din rețea poate fi capturat. Pe o rețea reală, traficul HTTP necriptat poate fi citit de cine controlează un echipament aflat pe drumul datelor.

## Experiment: HTTP

Aveți nevoie de două terminale. În primul:

```bash
sudo tcpdump -i lo -A 'tcp port 80'
```

`-i lo` alege interfața, `-A` afișează conținutul ca text, iar `tcp port 80` păstrează doar traficul pe portul 80.

**Predicție:** ce veți vedea în captură când trimiteți cererea cu parolă?

În al doilea terminal:

```bash
curl -u admin:PAROLA localhost/admin/
```

Căutați în captură cererea și antetul `Authorization`. Opriți captura cu **Ctrl + C**.

## Ce garantează HTTPS

HTTPS înseamnă HTTP transmis printr-o conexiune **TLS**. Nu se reduce la „ascunderea parolei”. TLS oferă trei proprietăți:

| Proprietate                   | Ce înseamnă                                                                 |
| ----------------------------- | --------------------------------------------------------------------------- |
| **Confidențialitate**         | Cine interceptează conexiunea nu poate citi conținutul                      |
| **Integritate**               | O modificare a datelor pe drum este detectată                               |
| **Autentificarea serverului** | Clientul poate verifica, prin certificat, că vorbește cu serverul pe care îl crede |

## Instrumentele HTTPS

HTTPS are nevoie de un **certificat**: un fișier cu cheia publică a serverului și numele site-ului. Pe internet, certificatele sunt emise de **autorități de certificare**, în care browserele au încredere. În laborator creați un certificat **auto-semnat**: serverul își garantează singur identitatea.

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/laborator.key \
  -out /etc/ssl/certs/laborator.crt \
  -subj "/CN=$(hostname)"
```

| Fișier          | Ce conține                       | Cine îl vede          |
| --------------- | -------------------------------- | --------------------- |
| `laborator.crt` | Certificatul, cu cheia publică   | Oricine se conectează |
| `laborator.key` | Cheia privată                    | Doar serverul         |

> [!WARNING]
> Cheia privată nu se trimite nimănui și nu se pune niciodată în folderul site-ului. Cine o are se poate da drept serverul vostru.

Directivele Nginx pentru HTTPS:

| Directivă                          | Rol                                    |
| ---------------------------------- | -------------------------------------- |
| `listen 443 ssl;`                  | Ascultă pe 443 și folosește criptarea  |
| `ssl_certificate CALE;`            | Certificatul                           |
| `ssl_certificate_key CALE;`        | Cheia privată                          |

## Rezolvare

Creați un fișier nou, `/etc/nginx/sites-available/https`, cu un bloc `server` care:

* ascultă pe 443 cu criptare;
* servește aceleași fișiere ca site-ul implicit (`/var/www/html`);
* protejează `/admin/` cu aceeași parolă ca în pagina anterioară.

Activați, testați, aplicați.

### Ajutor

Blocați? Deschideți indiciile pe rând și încercați din nou după fiecare. Soluția completă este ultima variantă, nu prima.

<details>
<summary>Indiciul 1</summary>

Blocul `server` din fișierul `https` seamănă cu cel al celui de-al doilea site din Lab 1.6: `listen`, `root`, `index`. Adăugați directivele `ssl_` și blocul `location /admin/` copiat din site-ul implicit.

</details>

<details>
<summary>Indiciul 2</summary>

Nu uitați legătura din `sites-enabled` și `ssl` după `listen 443`. Fără `ssl`, Nginx vorbește HTTP simplu pe portul 443.

</details>

<details>
<summary>Arată soluția completă</summary>

```nginx
server {
    listen 443 ssl;

    ssl_certificate     /etc/ssl/certs/laborator.crt;
    ssl_certificate_key /etc/ssl/private/laborator.key;

    root /var/www/html;
    index index.html;

    location /admin/ {
        auth_basic "Zona de administrare";
        auth_basic_user_file /etc/nginx/.htpasswd;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/https /etc/nginx/sites-enabled/https
sudo nginx -t && sudo service nginx reload
```

Cu certificatul auto-semnat, datele sunt criptate, dar identitatea serverului nu este garantată de nimeni: `subject` și `issuer` sunt identice. La GitHub, emitentul este o autoritate de certificare în care browserul are încredere.

În captura HTTPS se văd în continuare adresele, porturile, momentul și dimensiunea pachetelor, dar nu și conținutul: nici adresa paginii, nici antetele, nici parola.

Experimentul cu `tcpdump` demonstrează direct **confidențialitatea**. Integritatea nu a fost testată (nu ați modificat date pe drum), iar autentificarea serverului nu funcționează cu un certificat auto-semnat: `curl` l-a respins până ați folosit `-k`.

</details>

## Verificare

**Predicție:** `curl` va accepta certificatul?

```bash
curl -v https://localhost
```

Citiți eroarea. Apoi:

```bash
curl -k https://localhost
```

`-k` îi spune lui `curl` să continue chiar dacă nu are încredere în certificat.

Din browser: `https://IP:PORT_HTTPS`. Înainte să treceți de avertisment, deschideți detaliile certificatului și găsiți pentru cine a fost emis și de cine.

Comparați cu un site real:

```bash
openssl x509 -in /etc/ssl/certs/laborator.crt -noout -subject -issuer
curl -sv https://github.com -o /dev/null 2>&1 | grep -E "subject:|issuer:"
```

Ce diferență observați între `subject` și `issuer` la cele două certificate?

## Experiment: HTTPS

Repetați captura, de data aceasta pe portul 443.

```bash
sudo tcpdump -i lo -A 'tcp port 443'
```

```bash
curl -k -u admin:PAROLA https://localhost/admin/
```

**Predicție:** veți mai găsi antetul `Authorization`? Dar adresa `/admin/`?

## Checkpoint

* Care dintre proprietățile HTTPS (confidențialitate, integritate, autentificarea serverului) este demonstrată direct de experimentul realizat în laborator?
* Care dintre ele funcționează cu certificatul vostru auto-semnat? Care nu, și de ce?
* Ce ar putea afla, totuși, cineva care interceptează o conexiune HTTPS? Gândiți-vă la ce apare în captură, chiar dacă nu puteți citi conținutul.
* Accesați `http://IP:PORT_HTTPS` (cu `http`). Ce primiți și de ce?
* De ce astăzi aproape toate site-urile folosesc HTTPS, chiar și cele fără parole?

**Pasul următor:** [4. Limitarea cererilor](Lab3.4-Limitarea-cererilor)
