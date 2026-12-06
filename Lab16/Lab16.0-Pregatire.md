# Laborator 16: Pregătire

**Obiectiv:** aduceți containerul în starea de care are nevoie acest laborator. Laboratorul 16 nu depinde de laboratoarele anterioare: ajunge să urmați această pagină, chiar dacă ați lipsit data trecută sau ați primit alt container.

Tema laboratorului: **Datele vizitatorilor în SQL**. Site-ul citește din MySQL, dar doar comenzi scrise în întregime de voi. Azi intră în comenzi și valori trimise de vizitatori: ziua din panou, textul căutat, `id`-ul unui produs, rezervările din formular. Și, odată cu ele, cel mai cunoscut atac asupra bazelor de date.

## 1. Conectarea

Vă conectați prin SSH la containerul primit la laborator, cu `PORT_SSH`. Dacă nu ați mai făcut asta, urmați pașii din [Conectare](Lab1.1-Conectare).

| Nume        | La ce folosește                             | Port în container |
| ----------- | ------------------------------------------- | ----------------- |
| `PORT_SSH`  | conectarea prin SSH                         | 22                |
| `PORT_SITE` | site-ul, din browser: `http://IP:PORT_SITE` | 80                |

## 2. Pregătiți containerul

Copiați și rulați **o singură comandă**:

```bash
curl -fsSL https://raw.githubusercontent.com/dariaandone/pw-labs/main/setup/lab16.sh | bash
```

Scriptul:

1. instalează Nginx, PHP și MySQL, dacă lipsesc, și le pornește;
2. creează folderul `~/site` cu site-ul cafenelei de la finalul Laboratorului 15: meniul și panoul citesc din MySQL, iar folderul `parti/` e blocat în Nginx;
3. creează baza de date `cafenea` de la finalul Laboratorului 15, cu utilizatorul `boabe_app`;
4. configurează Nginx pentru PHP;
5. verifică dacă serverul web și MySQL răspund.

La final trebuie să vedeți:

```text
Gata! Serverul raspunde cu 200, iar MySQL ruleaza.
```

> [!TIP]
> Dacă rulați scriptul a doua oară, nimic nu se pierde: site-ul existent e mutat în `site-vechi-...`, iar o bază de date `cafenea` existentă e salvată în `cafenea-vechi-....sql`, în folderul personal.

## 3. Verificați

Deschideți meniul, `http://IP:PORT_SITE/meniu.php`: produsele vin din baza de date, grupate pe categorii.

În terminal:

```bash
curl -I localhost/parti/config.php
```

Trebuie să primiți `403 Forbidden`.

Dacă primiți `503` sau `Can't connect to local MySQL server through socket`, porniți MySQL: `sudo service mysql start`. Dacă primiți `502 Bad Gateway`, porniți PHP-FPM: `sudo service php8.3-fpm start`.

## 4. Pregătiți-vă locul de lucru

1. În VS Code: **Remote-SSH**, apoi **File → Open Folder...** → `/home/student/site`.
2. Un terminal cu jurnalul de erori, deschis tot laboratorul:

```bash
sudo tail -f /var/log/nginx/error.log
```

3. Un al doilea terminal pentru MySQL: `sudo mysql cafenea`.
4. Un al treilea terminal pentru comenzi obișnuite.

**Pasul următor:** [1. SQL injection](Lab16.1-SQL-injection)
