# Comenzi

Această pagină este o **fișă de referință** pentru comenzile folosite în laborator. Nu este necesar să memorați toate comenzile; reveniți aici atunci când aveți nevoie de una.

## Terminal

| Comandă               | Ce face                                       |
| --------------------- | --------------------------------------------- |
| `pwd`                 | Arată folderul curent                         |
| `ls`, `ls -l`         | Listează fișierele și folderele               |
| `cd nume`, `cd ..`    | Intră într-un folder, respectiv urcă un nivel |
| `mkdir nume`          | Creează un folder                             |
| `nano fisier`         | Deschide un fișier pentru editare             |
| `cat fisier`          | Afișează conținutul unui fișier               |
| `cp sursa destinatie` | Copiază un fișier                             |
| `mv sursa destinatie` | Mută sau redenumește un fișier                |
| `sudo comanda`        | Execută comanda cu drepturi de administrator  |
| `hostname`            | Arată numele serverului                       |
| `comanda --help`      | Afișează informații de ajutor pentru comandă  |

## Pachete și servicii

| Comandă                      | Ce face                                           |
| ---------------------------- | ------------------------------------------------- |
| `sudo apt update`            | Actualizează lista de pachete disponibile         |
| `sudo apt install -y nginx`  | Instalează Nginx                                  |
| `nginx -v`                   | Afișează versiunea Nginx                          |
| `sudo service nginx start`   | Pornește Nginx                                    |
| `sudo service nginx stop`    | Oprește Nginx                                     |
| `sudo service nginx restart` | Repornește Nginx                                  |
| `sudo service nginx reload`  | Reîncarcă configurația Nginx fără a opri serverul |
| `service nginx status`       | Arată starea Nginx                                |
| `sudo nginx -t`              | Verifică configurația Nginx                       |
| `sudo apache2ctl configtest` | Verifică configurația Apache — bonus              |
| `sudo service apache2 start` | Pornește Apache — bonus                           |

> **Regulă utilă pentru Nginx:** după modificarea configurației, verificați mai întâi:
>
> ```bash
> sudo nginx -t
> ```
>
> Dacă testul este reușit, aplicați modificarea:
>
> ```bash
> sudo service nginx reload
> ```

## Rețea și jurnale

| Comandă                                    | Ce face                                                        |
| ------------------------------------------ | -------------------------------------------------------------- |
| `curl localhost`                           | Trimite o cerere HTTP și afișează răspunsul                    |
| `curl -I localhost`                        | Afișează doar antetele răspunsului HTTP                        |
| `sudo tail -f /var/log/nginx/access.log`   | Urmărește în timp real cererile din jurnal. Ieșire cu `Ctrl+C` |
| `sudo tail -n 20 /var/log/nginx/error.log` | Afișează ultimele 20 de linii din jurnalul de erori            |
| `ss -tlnp`                                 | Arată porturile pe care ascultă programele                     |

## Fișiere și foldere Nginx

| Cale                          | Ce conține                                 |
| ----------------------------- | ------------------------------------------ |
| `/etc/nginx/nginx.conf`       | Configurația principală Nginx              |
| `/etc/nginx/sites-available/` | Configurațiile disponibile pentru site-uri |
| `/etc/nginx/sites-enabled/`   | Configurațiile activate                    |
| `/var/www/html`               | Folderul implicit al site-ului             |
| `/var/log/nginx/access.log`   | Cererile primite de Nginx                  |
| `/var/log/nginx/error.log`    | Erorile raportate de Nginx                 |

## SSH

| Comandă                         | Ce face                                                |
| ------------------------------- | ------------------------------------------------------ |
| `ssh student@IP -p PORT_SSH`    | Conectează utilizatorul `student` la server prin SSH   |
| `ssh-keygen -R "[IP]:PORT_SSH"` | Șterge amprenta SSH memorată pentru serverul respectiv |

Ultima comandă este utilă, de exemplu, după refacerea containerului, când SSH afișează o eroare deoarece amprenta serverului s-a schimbat.
