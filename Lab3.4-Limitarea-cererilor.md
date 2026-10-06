# 4. Limitarea cererilor

**Obiectiv:** protejați serverele din spate împotriva unui număr prea mare de cereri venite de la același client și observați ce primește clientul când depășește limita.

## Problema

Un client care trimite sute de cereri pe secundă poate bloca un server: un program scris greșit, un robot care copiază site-ul sau un atac. În Lab 4.2 veți vedea în jurnal un astfel de client.

Vom proteja grupul de servere `echipa` din Laboratorul 2. Pe un site real, serverele din spate fac de obicei munca grea (baze de date, calcule), deci ele trebuie protejate cel mai mult.

## Atacați-vă propriul server

**Predicție:** dacă trimiteți 20 de cereri cât de repede posibil către `/echipa/`, câte vor primi `200`?

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

| Parte                 | Ce face                                     |
| --------------------- | ------------------------------------------- |
| `seq 1 20`            | Generează numerele de la 1 la 20            |
| `-o /dev/null`        | Aruncă conținutul răspunsului               |
| `-w "%{http_code} "`  | Afișează doar codul de răspuns              |

## Cerința

Permiteți maximum **2 cereri pe secundă de la un client** (de la o adresă IP) către `/echipa/` și observați ce se întâmplă când limita este depășită. Cererile peste limită trebuie respinse cu codul `429 Too Many Requests`. Restul site-ului nu trebuie afectat.

Găsiți în documentația Nginx modulul care limitează **rata cererilor** (nu numărul de conexiuni). Citiți acolo:

* unde se definește regula (și în ce context este permisă directiva);
* cum se aplică regula într-un bloc `location`;
* ce cod de răspuns trimite Nginx implicit pentru cererile respinse.

> [!NOTE]
> Fișierele din `/etc/nginx/conf.d/` sunt citite automat de Nginx, în contextul `http`. Sunt locul potrivit pentru reguli folosite de mai multe site-uri.

Blocați? Vedeți [indiciile pentru 3.4](Indicii-Lab3#lab-34).

## Verificare

**Predicție:** din 20 de cereri trimise în rafală, câte vor trece? Ce cod vor primi celelalte?

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/echipa/; done; echo
```

Ați primit codul cerut? Dacă nu, comparați cu ce ați citit în documentație despre codul implicit și reparați.

**Investigație:**

1. Ce scrie în jurnalul de erori Nginx despre cererile respinse?

   ```bash
   sudo tail -n 3 /var/log/nginx/error.log
   ```

2. Ce coduri apar pentru aceste cereri în `/var/log/nginx/access.log`?
3. Cererile respinse au ajuns la Apache și la Server B? Demonstrați cu jurnalul lui Apache, urmărit cu `sudo tail -f` în timp ce rulați bucla.

**Restul site-ului:**

```bash
for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code} " localhost/; done; echo
```

**Din browser:** accesați `http://IP:PORT_SITE/echipa/` și apăsați **F5** în ritm normal, apoi foarte repede, de mai multe ori la rând. Ce observați?

## Checkpoint

* Câte cereri din rafală au trecut? Era ce ați prezis? Dacă nu, care a fost cauza?
* Ce comandă ați folosit pentru a demonstra că cererile respinse nu au ajuns la serverele din spate?
* De ce `429` este un cod mai potrivit decât `503` pentru această situație?
* Limita este pe adresă IP. Ce problemă ar apărea dacă toți studenții unei facultăți ies pe internet prin aceeași adresă IP?

## Ce ați construit în acest laborator

```text
Browser ─┬─ http://IP:PORT_SITE    → Nginx :80
         │     ├─ /documente/  → listare dezactivată
         │     ├─ /admin/      → parolă (vizibilă pe drum!)
         │     └─ /echipa/     → maximum 2 cereri/secundă de la un client
         │
         └─ https://IP:PORT_HTTPS → Nginx :443, conexiune criptată
               └─ /admin/      → parolă, protejată pe drum
```

**Pasul următor:** [Provocări opționale](Lab3-Provocari)

**Laboratorul următor:** [Laborator 4: Cache și compresie](Lab4.1-Cache-si-compresie)
