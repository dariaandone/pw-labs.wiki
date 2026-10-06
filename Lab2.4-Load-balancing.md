# 4. Load balancing

**Obiectiv:** împărțiți cererile între două servere și observați ce se întâmplă când unul dintre ele cade.

## Problema

Un site cu mulți vizitatori nu poate rula pe un singur server. Se folosesc mai multe servere identice, iar în fața lor un **load balancer** împarte cererile.

```mermaid
flowchart LR
    A[Client] --> B[Nginx :80]
    B --> C[Apache :8080]
    B --> D[Server B :8081]
```

> [!NOTE]
> În laborator, cele două servere din spate rulează în același container, pe porturi diferite. Este o **simulare pedagogică** a arhitecturii, nu o configurație de producție: dacă acest container se oprește, cad toate serverele deodată. Pe un sistem real, serverele din spate ar fi calculatoare separate.

În această pagină, configurarea este dată pas cu pas. Atenția voastră merge la experimente: ce face load balancer-ul când totul merge și când ceva cade.

## Pasul 1: Server B

Al doilea server din spate este un site Nginx pe portul 8081, la fel ca al doilea site din Lab 1.6.

Creați folderul și pagina:

```bash
sudo mkdir -p /var/www/serverb
echo '<h1>Răspuns de la Server B</h1>' | sudo tee /var/www/serverb/index.html
```

Creați fișierul de configurare:

```bash
sudo nano /etc/nginx/sites-available/balansare
```

Introduceți:

```nginx
server {
    listen 8081;
    root /var/www/serverb;
    index index.html;
}
```

Activați site-ul, testați configurația și aplicați-o:

```bash
sudo ln -s /etc/nginx/sites-available/balansare /etc/nginx/sites-enabled/balansare
sudo nginx -t
sudo service nginx reload
```

Verificați:

```bash
curl localhost:8081
```

Trebuie să apară `<h1>Răspuns de la Server B</h1>`.

## Pasul 2: grupul de servere

În Lab 2.2, `proxy_pass` a primit adresa unui singur server. Pentru mai multe servere, Nginx are nevoie mai întâi de un grup.

Deschideți din nou fișierul `balansare`:

```bash
sudo nano /etc/nginx/sites-available/balansare
```

Adăugați **deasupra** blocului `server` existent:

```nginx
upstream echipa {
    server 127.0.0.1:8080;
    server 127.0.0.1:8081;
}
```

| Element                  | Rol                                                    |
| ------------------------ | ------------------------------------------------------ |
| `upstream`               | definește un grup de servere din spate                 |
| `echipa`                 | numele grupului, ales de voi; îl veți folosi în `proxy_pass` |
| `server 127.0.0.1:8080;` | primul membru al grupului: Apache                      |
| `server 127.0.0.1:8081;` | al doilea membru al grupului: Server B                 |

Fișierul are acum două blocuri, unul sub altul: `upstream echipa { ... }` și `server { ... }`.

> [!WARNING]
> `upstream` stă la același nivel cu `server`, nu în interiorul lui. Liniile `server ...;` din `upstream` nu sunt blocuri `server { }`: sunt doar adresele membrilor grupului.

Nu aplicați încă: grupul nu este folosit de nimeni până la pasul următor.

## Pasul 3: trimiterea cererilor către grup

Deschideți site-ul implicit:

```bash
sudo nano /etc/nginx/sites-available/default
```

Sub blocul `location /apache/` din Lab 2.2, adăugați:

```nginx
	location /echipa/ {
		proxy_pass http://echipa/;
	}
```

Comparați cu `/apache/`: acolo, după `http://` urma o adresă (`127.0.0.1:8080`). Aici urmează **numele grupului**. Nginx alege la fiecare cerere unul dintre serverele din `upstream echipa`.

Testați și aplicați:

```bash
sudo nginx -t
sudo service nginx reload
```

Blocați? Vedeți [indiciile pentru 2.4](Indicii-Lab2#lab-24).

## Experimentul 1: cum se împart cererile

**Predicție:** trimiteți 6 cereri către `/echipa/`. Câte ajung la fiecare server și în ce ordine? Notați răspunsul înainte să continuați.

```bash
for i in $(seq 1 6); do curl -s localhost/echipa/; done
```

`for` repetă comanda `curl` de 6 ori. Opțiunea `-s` (silent) ascunde mesajele de progres ale lui `curl`, ca să rămână doar paginile primite.

> **Întrebare:** Se potrivește rezultatul cu predicția? Descrieți regula după care Nginx alege serverul.

Metoda pe care ați descoperit-o se numește **round robin**: serverele primesc cereri pe rând, unul după altul.

Încercați și din browser: deschideți `http://IP:PORT_SITE/echipa/` și apăsați F5 de mai multe ori.

## Experimentul 2: un server cade

Veți opri Apache. Înainte de asta, notați **două** predicții:

* ce primesc clienții care accesează `/echipa/`?
* ce primesc clienții care accesează `/apache/`?

Opriți Apache și testați ambele adrese:

```bash
sudo service apache2 stop
for i in $(seq 1 6); do curl -s localhost/echipa/; done
curl -I localhost/apache/
```

Citiți ultimele linii din jurnalul de erori Nginx:

```bash
sudo tail -n 3 /var/log/nginx/error.log
```

Comparați rezultatele cu predicțiile voastre.

> **Întrebare:** Ce cod a primit `/apache/` și ce înseamnă? Ce spune mesajul din jurnal despre conexiunea către Apache? De ce `/echipa/` s-a comportat altfel?

Lăsați Apache oprit pentru experimentul următor.

## Experimentul 3: niciun server

**Predicție:** ce primesc clienții pe `/echipa/` dacă **ambele** servere din spate sunt oprite?

Apache este deja oprit. Ca să „cadă” și Server B, mutați-l temporar pe alt port. Grupul `echipa` îl caută în continuare pe 8081, unde nu va mai asculta nimeni.

```bash
sudo nano /etc/nginx/sites-available/balansare
```

În blocul `server`, schimbați `listen 8081;` în `listen 8089;`. Nu modificați blocul `upstream`. Aplicați:

```bash
sudo nginx -t
sudo service nginx reload
```

Verificați că pe 8081 nu mai răspunde nimeni, apoi testați:

```bash
curl localhost:8081
curl -I localhost/echipa/
sudo tail -n 3 /var/log/nginx/error.log
```

> **Întrebare:** Ce cod a primit `/echipa/`? Cine l-a generat, dacă niciun server din spate nu funcționează?

### Readuceți totul la starea inițială

În `/etc/nginx/sites-available/balansare`, schimbați înapoi `listen 8089;` în `listen 8081;`. Apoi:

```bash
sudo nginx -t
sudo service nginx reload
sudo service apache2 start
```

Verificați că ambele servere răspund din nou, pe rând:

```bash
for i in $(seq 1 6); do curl -s localhost/echipa/; done
```

## Checkpoint

* De ce `/echipa/` a funcționat cu Apache oprit, iar `/apache/` nu?
* Ce înseamnă `502 Bad Gateway`? Cine îl generează: Nginx sau serverul din spate?
* Ce ați găsit în jurnalul de erori Nginx care dovedește cauza?
* De ce serverele din spatele unui load balancer trebuie să aibă exact același conținut?

## Ce ați construit în acest laborator

```text
Browser → Nginx :80 ─┬─ /            → /var/www/html
                     ├─ Host: blog.local, magazin.local → site-uri separate
                     ├─ /apache/     → Apache :8080
                     └─ /echipa/     → Apache :8080 + Server B :8081
```

Un singur port expus, mai multe site-uri și mai multe servere în spate: la scară mică, arhitectura multor site-uri reale.

**Pasul următor:** [Provocări opționale](Lab2-Provocari)

**Laboratorul următor:** [Laborator 3: Permisiuni](Lab3.1-Permisiuni)
