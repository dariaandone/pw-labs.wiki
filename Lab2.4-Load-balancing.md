# 4. Load balancing

**Obiectiv:** configurați Nginx să împartă cererile între două servere și observați ce se întâmplă când unul dintre ele se oprește.

Un site cu mulți vizitatori nu poate rula pe un singur server. Se folosesc mai multe servere identice, iar în fața lor un **load balancer** împarte cererile între ele.

```mermaid
flowchart LR
    A[Browser] --> B[Nginx :80]
    B -->|cererea 1, 3, 5...| C[Apache :8080]
    B -->|cererea 2, 4, 6...| D[Server B :8081]
```

Pe un sistem real, serverele din spate ar fi pe calculatoare diferite. În laborator le simulăm pe porturi diferite, în același container.

## 1. Creați al doilea server din spate

Primul server este Apache, pe portul 8080. Al doilea va fi un site Nginx pe portul 8081:

```bash
sudo mkdir -p /var/www/serverb
echo '<h1>Răspuns de la Server B</h1>' | sudo tee /var/www/serverb/index.html
```

## 2. Configurați grupul de servere

Creați un fișier nou:

```bash
sudo nano /etc/nginx/sites-available/balansare
```

Introduceți:

```nginx
upstream echipa {
    server 127.0.0.1:8080;
    server 127.0.0.1:8081;
}

server {
    listen 8081;
    root /var/www/serverb;
    index index.html;
}
```

| Bloc                | Rol                                                      |
| ------------------- | -------------------------------------------------------- |
| `upstream echipa`   | Definește un grup de servere, numit `echipa`             |
| `server ...` din el | Fiecare server din grup                                  |
| `server { }`        | Site-ul de pe portul 8081, adică „Server B”              |

Activați:

```bash
sudo ln -s /etc/nginx/sites-available/balansare /etc/nginx/sites-enabled/balansare
```

## 3. Trimiteți cererile către grup

Deschideți configurația site-ului implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Sub blocul `location /apache/` din pasul 2, adăugați:

```nginx
	location /echipa/ {
		proxy_pass http://echipa/;
	}
```

Observați că după `http://` nu mai este o adresă, ci numele grupului.

```bash
sudo nginx -t
sudo service nginx reload
```

## 4. Observați împărțirea

Trimiteți șase cereri la rând:

```bash
for i in 1 2 3 4 5 6; do curl -s localhost/echipa/; done
```

`for` repetă comanda de șase ori. Opțiunea `-s` ascunde mesajele de progres ale lui `curl`.

Răspunsurile alternează între Apache și Server B. Nginx împarte cererile pe rând, metodă numită **round robin**.

Încercați și din browser: `http://IP:PORT_SITE/echipa/`, apoi apăsați **F5** de mai multe ori.

## 5. Opriți un server

Ce se întâmplă dacă un server din spate se defectează? Opriți Apache:

```bash
sudo service apache2 stop
```

Trimiteți din nou cereri:

```bash
for i in 1 2 3 4 5 6; do curl -s localhost/echipa/; done
```

Toate răspunsurile vin acum de la Server B. Site-ul funcționează în continuare, iar vizitatorii nu observă nimic.

Uitați-vă în jurnalul de erori al Nginx:

```bash
sudo tail -n 5 /var/log/nginx/error.log
```

Căutați un mesaj de tipul:

```text
connect() failed (111: Connection refused) while connecting to upstream
```

Nginx a încercat să contacteze Apache, a primit refuz și a trimis cererea la celălalt server.

## 6. Când nu mai există alternativă

Apache este încă oprit. Accesați adresa care duce **doar** la Apache:

```bash
curl -I localhost/apache/
```

Ce cod de răspuns primiți?

`502 Bad Gateway` înseamnă: „eu, proxy-ul, funcționez, dar serverul din spatele meu nu răspunde”. Este o eroare pe care o veți întâlni pe site-uri reale.

Porniți Apache la loc:

```bash
sudo service apache2 start
```

## Întrebări

1. De ce `/echipa/` a funcționat cu Apache oprit, iar `/apache/` nu?
2. Ce cod de răspuns ați fi primit la `/echipa/` dacă ambele servere din spate ar fi fost oprite?
3. Pe un site real, cele două servere din spate ar trebui să aibă exact același conținut. De ce?

## Ce ați construit în acest laborator

```text
Browser → Nginx :80 ─┬─ /            → /var/www/html
                     ├─ Host: blog.local, magazin.local → site-uri separate
                     ├─ /apache/     → Apache :8080
                     └─ /echipa/     → Apache :8080 + Server B :8081
```

Un singur port expus către exterior, mai multe site-uri și mai multe servere în spate. Aceasta este, la scară mică, arhitectura multor site-uri reale.

**Pasul următor:** [Provocări opționale](Lab2-Provocari)

**Laboratorul următor:** [Laborator 3: Permisiuni și 403](Lab3.1-Permisiuni)
