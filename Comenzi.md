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
| `ls -l fisier`        | Arată permisiunile și proprietarul            |
| `ls -ld folder`       | Arată permisiunile folderului însuși          |
| `namei -l cale`       | Arată permisiunile fiecărui folder de pe cale |
| `chmod 644 fisier`    | Schimbă permisiunile unui fișier              |
| `ps -eo user,cmd`     | Arată programele care rulează și utilizatorul |
| `seq 1 20`            | Generează numerele de la 1 la 20              |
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
| `sudo nginx -T`              | Afișează configurația completă, din toate fișierele |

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

## Apache

| Comandă                       | Ce face                                     |
| ----------------------------- | ------------------------------------------- |
| `sudo apt install -y apache2` | Instalează Apache                           |
| `sudo service apache2 start`  | Pornește Apache                             |
| `sudo service apache2 stop`   | Oprește Apache                              |
| `sudo service apache2 reload` | Reîncarcă configurația Apache               |
| `service apache2 status`      | Arată starea Apache                         |
| `sudo apache2ctl configtest`  | Verifică configurația Apache                |

## Rețea și jurnale

| Comandă                                    | Ce face                                                        |
| ------------------------------------------ | -------------------------------------------------------------- |
| `curl localhost`                           | Trimite o cerere HTTP și afișează răspunsul                    |
| `curl -I localhost`                        | Afișează doar antetele răspunsului HTTP                        |
| `curl -i localhost`                        | Afișează antetele și conținutul răspunsului                    |
| `curl -v localhost`                        | Afișează toată conversația: conexiune, cerere, răspuns         |
| `curl -H "Host: blog.local" localhost`     | Trimite cererea cu un antet ales de voi                        |
| `sudo tail -f /var/log/nginx/access.log`   | Urmărește în timp real cererile din jurnal. Ieșire cu `Ctrl+C` |
| `sudo tail -n 20 /var/log/nginx/error.log` | Afișează ultimele 20 de linii din jurnalul de erori            |
| `sudo ss -tlnp`                            | Arată porturile pe care ascultă programele                     |
| `sudo tail -f /var/log/apache2/access.log` | Urmărește în timp real cererile primite de Apache              |

## Fișiere și foldere Nginx

| Cale                          | Ce conține                                 |
| ----------------------------- | ------------------------------------------ |
| `/etc/nginx/nginx.conf`       | Configurația principală Nginx              |
| `/etc/nginx/sites-available/` | Configurațiile disponibile pentru site-uri |
| `/etc/nginx/sites-enabled/`   | Configurațiile activate                    |
| `/etc/nginx/conf.d/`          | Reguli comune tuturor site-urilor          |
| `/etc/nginx/.htpasswd`        | Utilizatorii și parolele (Laboratorul 3)   |
| `/etc/ssl/certs/`             | Certificatele                              |
| `/etc/ssl/private/`           | Cheile private                             |
| `/var/www/html`               | Folderul implicit al site-ului             |
| `/var/log/nginx/access.log`   | Cererile primite de Nginx                  |
| `/var/log/nginx/error.log`    | Erorile raportate de Nginx                 |

## Securitate

| Comandă                                        | Ce face                                                |
| ---------------------------------------------- | ------------------------------------------------------ |
| `sudo htpasswd -c -B /etc/nginx/.htpasswd admin` | Creează fișierul de parole cu utilizatorul `admin` (bcrypt) |
| `sudo htpasswd -B /etc/nginx/.htpasswd alt`    | Adaugă un utilizator într-un fișier existent           |
| `curl -u admin:PAROLA localhost/admin/`        | Trimite cererea cu utilizator și parolă                |
| `echo TEXT \| base64 -d`                       | Decodifică un text Base64                              |
| `curl -k https://localhost`                    | Cerere HTTPS care acceptă un certificat auto-semnat    |
| `openssl x509 -in fisier.crt -noout -subject -issuer -dates` | Afișează detaliile unui certificat          |
| `sudo tcpdump -i lo -A 'tcp port 80'`          | Afișează traficul de pe portul 80. Ieșire cu `Ctrl+C`  |
| `curl -s -o /dev/null -w "%{http_code}" URL`   | Afișează doar codul de răspuns                         |

## Analiza jurnalelor

| Comandă                                  | Ce face                                                 |
| ---------------------------------------- | ------------------------------------------------------- |
| `head -n 5 fisier`, `tail -n 5 fisier`   | Primele, respectiv ultimele 5 linii                     |
| `wc -l fisier`                           | Numără liniile                                          |
| `grep text fisier`                       | Păstrează liniile care conțin textul                    |
| `awk '{print $9}' fisier`                | Afișează coloana 9                                      |
| `awk '$9 == 404 {print $7}' fisier`      | Afișează coloana 7 doar pentru liniile cu `404`         |
| `sort`, `sort -rn`, `sort -u`            | Ordonează; numeric descrescător; fără duplicate         |
| `uniq -c`                                | Numără liniile identice consecutive                     |
| `... \| sort \| uniq -c \| sort -rn`      | Rețeta „de câte ori apare fiecare valoare”              |

## Fișiere și foldere Apache

| Cale                                           | Ce conține                                 |
| ---------------------------------------------- | ------------------------------------------ |
| `/etc/apache2/ports.conf`                      | Porturile pe care ascultă Apache           |
| `/etc/apache2/sites-available/000-default.conf`| Configurația site-ului implicit            |
| `/var/www/apache`                              | Folderul site-ului Apache (Laboratorul 2)  |
| `/var/log/apache2/access.log`                  | Cererile primite de Apache                 |
| `/var/log/apache2/error.log`                   | Erorile raportate de Apache                |

## PHP

| Comandă                                   | Ce face                                                  |
| ----------------------------------------- | -------------------------------------------------------- |
| `php -v`                                  | Afișează versiunea PHP                                   |
| `php -r 'echo 2 + 3;'`                    | Rulează o bucată de cod PHP direct din terminal          |
| `php -l fisier.php`                       | Verifică dacă fișierul are greșeli de scriere, fără să-l ruleze |
| `sudo service php8.3-fpm start`           | Pornește PHP-FPM (după `502 Bad Gateway`)                |
| `sudo service php8.3-fpm restart`         | Repornește PHP-FPM                                       |
| `sudo tail -f /var/log/nginx/error.log`   | Urmărește erorile PHP pe măsură ce apar. Ieșire cu `Ctrl+C` |
| `curl -d "nume=Ana&ora=18:00" URL`        | Trimite date cu POST, ca un formular                     |
| `curl -b "nume=Ana" URL`                  | Trimite un cookie                                        |
| `curl -i URL`                             | Afișează și antetele răspunsului: cod, `Location`, `Set-Cookie` |
| `php -r 'echo password_hash("PAROLA", PASSWORD_DEFAULT), "\n";'` | Generează hash-ul unei parole       |
| `sudo ls -l /var/lib/php/sessions/`       | Fișierele sesiunilor PHP                                 |

## Fișiere și foldere PHP

| Cale                               | Ce conține                                           |
| ---------------------------------- | ---------------------------------------------------- |
| `/run/php/php8.3-fpm.sock`         | Socketul prin care Nginx trimite cererile la PHP-FPM |
| `/etc/php/8.3/fpm/php.ini`         | Setările PHP pentru site (de exemplu `memory_limit`) |
| `/var/lib/php/sessions/`           | Datele sesiunilor, câte un fișier `sess_...`        |
| `~/site/parti/`                    | Părțile comune ale paginilor (Laboratorul 8)         |
| `~/date/rezervari.csv`             | Rezervările, în afara site-ului (Laboratorul 9)      |

## SSH

| Comandă                         | Ce face                                                |
| ------------------------------- | ------------------------------------------------------ |
| `ssh student@IP -p PORT_SSH`    | Conectează utilizatorul `student` la server prin SSH   |
| `ssh-keygen -R "[IP]:PORT_SSH"` | Șterge amprenta SSH memorată pentru serverul respectiv |

Ultima comandă este utilă, de exemplu, după refacerea containerului, când SSH afișează o eroare deoarece amprenta serverului s-a schimbat.
