# 3. Instalarea și pornirea Nginx

**Obiectiv:** instalați Nginx, porniți serverul web și accesați prima pagină din browser.

**Nginx** este serverul web pe care îl vom folosi în acest laborator. El primește cereri HTTP și trimite răspunsuri, cum ar fi pagini HTML.

## Pașii

### 1. Actualizați lista de pachete

Executați:

```bash id="5g5vqd"
sudo apt update
```

Comanda actualizează lista cu informații despre pachetele disponibile.

La prima utilizare a `sudo`, vi se poate solicita parola.

> `apt update` **nu instalează** programe. Doar actualizează informațiile despre pachetele disponibile.

### 2. Instalați Nginx

Executați:

```bash id="oj3s9u"
sudo apt install -y nginx
```

Vor apărea mai multe mesaje în terminal. Acest lucru este normal.

Opțiunea `-y` confirmă automat întrebările de tip „Do you want to continue?”.

### 3. Verificați instalarea

Executați:

```bash id="q0m8tb"
nginx -v
```

Ar trebui să fie afișată versiunea instalată a Nginx.

### 4. Porniți serverul

Executați:

```bash id="a5m2vy"
sudo service nginx start
```

În mediul nostru, Nginx trebuie pornit manual deoarece containerul nu rulează `systemd`.

### 5. Verificați dacă Nginx rulează

Executați:

```bash id="wz6ghk"
service nginx status
```

Ar trebui să apară un mesaj care indică faptul că Nginx rulează, de exemplu:

```text
nginx is running
```

### 6. Testați serverul din interiorul containerului

Executați:

```bash id="g3yrm8"
curl localhost
```

Comanda trimite o cerere către serverul web care rulează pe calculatorul curent.

Ar trebui să vedeți în terminal codul HTML al paginii implicite Nginx, care conține mesajul:

```text
Welcome to nginx!
```

> `localhost` se referă la calculatorul pe care este executată comanda. În cazul nostru, acesta este containerul vostru.

### 7. Accesați serverul din browser

Acum deschideți browserul de pe calculatorul vostru și accesați:

```text
http://IP:PORT_SITE
```

Înlocuiți `IP` și `PORT_SITE` cu valorile primite la laborator.

Ar trebui să vedeți pagina implicită:

**Welcome to nginx!**

În acest moment avem:

```text
Browser → Laptop → Docker → Container → Nginx
```

Browserul este clientul, iar Nginx este serverul web care răspunde cererii.

**Pasul următor:** [4. Cerere și răspuns](Lab1-4-Cerere-si-raspuns)
