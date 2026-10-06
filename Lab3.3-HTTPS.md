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

Blocați? Vedeți [indiciile pentru 3.3](Indicii-Lab3#lab-33).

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
