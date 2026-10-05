# Laborator 1: Mediul de lucru

## Ce aveți la dispoziție

Fiecare participant are propriul server Linux (Ubuntu), la care se conectează prin **SSH**.

Serverul rulează într-un **container Docker**, găzduit pe laptopul laboratorului.

> **Important:** Pentru exercițiile din laborator, containerul se comportă în mare parte ca un server Linux obișnuit.

## Container sau mașină virtuală?

Un **container** oferă un mediu izolat pentru aplicații și servicii, dar folosește nucleul sistemului de operare al gazdei.

O **mașină virtuală** simulează un calculator complet și are propriul sistem de operare și propriul nucleu.

|                   | Mașină virtuală | Container    |
| ----------------- | --------------- | ------------ |
| Sistem de operare | Sistem complet  | Mediu izolat |
| Nucleu propriu    | Da              | Nu           |
| Consum de resurse | Mai mare        | Mai mic      |
| Pornire           | Mai lentă       | Rapidă       |

În laborator folosim containere pentru a putea rula câte un mediu separat pentru fiecare participant, fără costul de resurse al unei mașini virtuale complete.

## Drumul unei cereri

Când accesați serverul din browser, cererea trece prin laptopul laboratorului și ajunge în containerul vostru:

```mermaid
flowchart LR
    A[Browser] -->|Cerere HTTP| B[Laptopul laboratorului]
    B -->|Docker: redirecționare port| C[Containerul vostru]
    C -->|Port 80| D[Nginx]
    D -->|Răspuns HTTP| A
```

Fiecare container are asociat un **port diferit pe laptop**. Docker redirecționează cererile primite pe acel port către **portul 80 din container**, unde ascultă serverul Nginx.

Astfel, mai multe servere Nginx pot rula în paralel fără să folosească același port pe laptop.

## Porturile voastre

La laborator veți primi câte un port pe laptop pentru fiecare serviciu de care aveți nevoie. Docker redirecționează doar aceste porturi:

| Port primit   | Port în container | La ce folosește                  | Unde apare           |
| ------------- | ----------------- | -------------------------------- | -------------------- |
| `PORT_SSH`    | `22`              | Conectarea prin SSH              | Lab 1.1              |
| `PORT_SITE`   | `80`              | Site-ul principal, prin HTTP     | Lab 1.3 și următoare |
| `PORT_SITE2`  | `3000`            | Al doilea site                   | Lab 1.6              |
| `PORT_HTTPS`  | `443`             | Site-ul prin HTTPS               | Lab 3.3 și următoare |

Orice alt port din container (de exemplu `8080`) răspunde doar din interiorul containerului, nu și din browserul vostru.

## Particularități ale containerului

Majoritatea comenzilor Linux pe care le veți folosi funcționează normal:

* instalarea pachetelor cu `apt`;
* configurarea fișierelor din `/etc`;
* utilizarea utilizatorilor, grupurilor și permisiunilor;
* accesul prin SSH;
* consultarea logurilor din `/var/log`.

Există însă câteva diferențe față de un server Linux complet:

* containerul nu rulează `systemd`;
* comanda `systemctl` nu este disponibilă;
* serviciile sunt gestionate cu `service`.

### De ce nu folosim `systemctl`?

Pe un sistem Linux obișnuit, `systemd` gestionează serviciile sistemului, iar `systemctl` este comanda folosită pentru pornirea, oprirea sau repornirea acestora.

Containerul nostru nu rulează `systemd`, așa că pentru serviciile disponibile în container vom folosi `service`.

De exemplu, pentru repornirea Nginx:

```bash
sudo service nginx restart
```

**Pasul următor:** [1. Conectare](Lab1.1-Conectare)
