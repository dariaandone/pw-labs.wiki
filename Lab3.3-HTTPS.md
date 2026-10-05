# 3. HTTPS

**Obiectiv:** vedeți parola trimisă prin HTTP interceptată pe drum, apoi configurați HTTPS și verificați că aceeași cerere nu mai poate fi citită.

**HTTPS** este HTTP trimis printr-o conexiune criptată. Cererile și răspunsurile sunt aceleași, dar pe drum nu le mai poate citi nimeni în afară de client și server.

Pentru acest pas veți folosi un port nou, primit la laborator: `PORT_HTTPS`. Docker îl redirecționează către portul **443** din container, portul standard pentru HTTPS.

## 1. Interceptați o cerere HTTP

`tcpdump` este un program care afișează tot ce trece printr-o interfață de rețea. Instalați-l:

```bash
sudo apt install -y tcpdump
```

Aveți nevoie de **două terminale** conectate la container.

În primul terminal, porniți captura:

```bash
sudo tcpdump -i lo -A 'tcp port 80'
```

| Opțiune        | Ce face                                                           |
| -------------- | ----------------------------------------------------------------- |
| `-i lo`        | Ascultă pe interfața locală, cea folosită de cererile `localhost` |
| `-A`           | Afișează conținutul pachetelor ca text                            |
| `tcp port 80`  | Doar traficul pe portul 80                                        |

În al doilea terminal, trimiteți cererea cu parolă:

```bash
curl -u admin:PAROLA localhost/admin/
```

În primul terminal căutați linia:

```text
Authorization: Basic YWRtaW46cGFyb2xhMTIz
```

Așa vede cererea oricine se află pe drumul dintre client și server. Din pasul anterior știți că acest text se decodifică imediat.

Opriți captura cu **Ctrl + C**.

## 2. Creați un certificat

HTTPS are nevoie de un **certificat**: un fișier care conține cheia publică a serverului și identitatea lui (numele site-ului).

Pe internet, certificatele sunt emise de **autorități de certificare**, organizații în care browserele au încredere. În laborator vom crea un certificat **auto-semnat**: serverul își garantează singur identitatea.

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/laborator.key \
  -out /etc/ssl/certs/laborator.crt \
  -subj "/CN=$(hostname)"
```

Comanda creează două fișiere:

| Fișier           | Ce conține                                         | Cine îl vede             |
| ---------------- | -------------------------------------------------- | ------------------------ |
| `laborator.crt`  | Certificatul, cu cheia publică                     | Oricine se conectează    |
| `laborator.key`  | Cheia privată                                      | Doar serverul            |

> [!WARNING]
> Cheia privată nu se trimite nimănui și nu se pune niciodată în folderul site-ului. Cine o are se poate da drept serverul vostru.

Priviți certificatul:

```bash
openssl x509 -in /etc/ssl/certs/laborator.crt -noout -subject -issuer -dates
```

`subject` (pentru cine este) și `issuer` (cine l-a emis) sunt identice. Asta înseamnă „auto-semnat”.

## 3. Configurați site-ul HTTPS

Creați un fișier nou:

```bash
sudo nano /etc/nginx/sites-available/https
```

Introduceți:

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

Este același site, cu aceleași fișiere și aceeași zonă protejată, dar pe portul 443 și cu criptare.

```bash
sudo ln -s /etc/nginx/sites-available/https /etc/nginx/sites-enabled/https
sudo nginx -t
sudo service nginx reload
```

## 4. Testați din container

```bash
curl https://localhost
```

```text
curl: (60) SSL certificate problem: self-signed certificate
```

`curl` refuză conexiunea: nu are încredere într-un certificat semnat de server însuși.

Opțiunea `-k` îi spune să continue oricum:

```bash
curl -k https://localhost
```

Acum primiți pagina.

## 5. Testați din browser

Accesați:

```text
https://IP:PORT_HTTPS
```

Browserul afișează un avertisment de securitate, de tipul „Conexiunea nu este privată”.

Înainte să continuați, deschideți detaliile certificatului (de obicei, din avertisment sau din pictograma de lângă adresă). Găsiți numele pentru care a fost emis și emitentul.

Apoi alegeți opțiunea de a continua (de exemplu **Avansat → Continuați**).

> **Întrebare:** Conexiunea este criptată, dar browserul vă avertizează. Ce nu poate verifica browserul?

<details>
<summary>Indiciu</summary>

HTTPS promite două lucruri: că nimeni nu citește datele pe drum și că vorbiți chiar cu site-ul pe care îl credeți. Al doilea lucru îl garantează autoritatea de certificare. Cine garantează pentru certificatul vostru?

</details>

## 6. Comparați cu un site real

```bash
curl -sv https://github.com -o /dev/null 2>&1 | grep -E "subject:|issuer:"
```

La GitHub, emitentul este o autoritate de certificare, diferită de site. Browserul are încredere în ea, deci are încredere și în certificatul emis de ea.

## 7. Interceptați o cerere HTTPS

Reluați experimentul de la pasul 1, de data aceasta pe portul 443.

În primul terminal:

```bash
sudo tcpdump -i lo -A 'tcp port 443'
```

În al doilea terminal:

```bash
curl -k -u admin:PAROLA https://localhost/admin/
```

În captură apar pachete, dar conținutul lor este de neînțeles. Nu mai există nicio linie `Authorization` și nici `GET /admin/`.

Opriți captura cu **Ctrl + C**.

## Întrebări

1. Ce ar putea vedea totuși cineva care interceptează o conexiune HTTPS? Gândiți-vă la ce apare în captură, chiar dacă nu puteți citi conținutul.
2. Accesați `http://IP:PORT_HTTPS` (cu `http`, nu `https`). Ce mesaj primiți și de ce?
3. De ce credeți că astăzi aproape toate site-urile folosesc HTTPS, chiar și cele fără parole?

**Pasul următor:** [4. Limitarea cererilor](Lab3.4-Limitarea-cererilor)
