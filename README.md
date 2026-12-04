# demo-stack

Baza startowa do wdrażania **Demo Fit** (dieta) i **Demo Gym** (treningi) na jednym serwerze, pod jedną domeną.

| Repozytorium | Co to jest |
|---|---|
| [demo-fit](https://github.com/Kacper-Murawski/demo-fit) | Dziennik posiłków, kcal i makro (na bazie OpenFIT, AGPL-3.0) |
| [demo-gym](https://github.com/Kacper-Murawski/demo-gym) | Plany, treningi i postępy (na bazie Habcore Gym / openGym, AGPL-3.0) |
| demo-stack (to repo) | Reverse proxy, strona startowa, kopie zapasowe, autostart, instrukcje |

```
                      ┌────────────── serwer (VPS) ───────────────┐
 przeglądarka ──443──▶│ Caddy (HTTPS, Let's Encrypt)               │
                      │   /      → strona startowa (/srv/demo-landing)
                      │   /fit/  → 127.0.0.1:18795  Demo Fit (docker)
                      │   /gym/  → 127.0.0.1:18796  Demo Gym (docker)
                      └────────────────────────────────────────────┘
```

## Zawartość

| Ścieżka | Co robi |
|---|---|
| `caddy/Caddyfile` | reverse proxy: strona startowa, `/fit/`, `/gym/`, nagłówki bezpieczeństwa |
| `landing/` | strona startowa z dwoma kafelkami (statyczny HTML) |
| `backup/kopia.sh`, `backup/demo-kopia.cron` | codzienna kopia danych obu aplikacji (03:30, 14 dni) |
| `systemd/claude-vps.service` | (opcjonalnie) start sesji Claude Code w tmux po restarcie serwera |
| `INSTRUKCJA-TESTERA.md` | instrukcja dla testerów |

## Wdrożenie od zera (Ubuntu)

1. **Docker** (oficjalne repozytorium) i **Caddy** (`apt install caddy`).
2. **Demo Fit:** `git clone …/demo-fit && cd demo-fit && cp .env.example .env` → uzupełnij (`BASE_PATH=/fit`,
   domena, `FIT_PASSKEYS=0`, `INVITE_ONLY=1`) → `docker compose up -d --build`. Szczegóły w README demo-fit.
3. **Demo Gym:** `git clone …/demo-gym && cd demo-gym && cp .env.example .env` → uzupełnij (`BASE_PATH=/gym`,
   `APP_URL`, `PASSWORD_LOGIN=1`, `GYM_PASSKEYS=0`, `INVITE_ONLY=1`, `DEFAULT_LANG=pl`, `WEB_PORT=127.0.0.1:18796`)
   → `docker compose up -d --build`. Pierwszy admin: README demo-gym.
4. **Strona startowa:** `mkdir -p /srv/demo-landing && cp landing/* /srv/demo-landing/`.
5. **Caddy:** `cp caddy/Caddyfile /etc/caddy/Caddyfile` (podmień domenę) → `caddy validate --config /etc/caddy/Caddyfile`
   → `systemctl reload caddy`. Rekord A domeny musi wskazywać na serwer; certyfikat Caddy pobierze sam.
6. **Kopie zapasowe:** `install -m 755 backup/kopia.sh /usr/local/bin/demo-kopia`,
   `install -m 644 backup/demo-kopia.cron /etc/cron.d/demo-kopia`. Kopie trafiają do `/var/backups/demo/`
   (tylko root; zawierają dane osobowe i pliki `.env`). Warto co jakiś czas skopiować je poza serwer.
7. **Firewall:** `ufw default deny incoming`, `ufw allow 22/tcp`, `ufw allow 80/tcp`, `ufw allow 443/tcp`,
   `ufw allow 443/udp`, `ufw enable`. Aplikacje słuchają tylko na 127.0.0.1, więc na świat wystawiony jest tylko Caddy.

## Branding pod klienta

- **Demo Fit:** `frontend/app.config.json` (nazwa, opis), kolory w `frontend/src/index.css`, ikony `frontend/scripts/ikony.sh`.
- **Demo Gym:** kolory w `frontend/src/index.css` i `frontend/src/lib/format.js` (`brand`), logo i ikony
  `scripts/brand-demo/generuj.sh` (`KOLOR`, `NAZWA`, `LITERA_PATH`), dane klienta w dokumentach z `.env`
  (bez przebudowy).
- **Strona startowa:** `landing/index.html` (kolory w `:root`), ikony `landing/fit.png`, `landing/gym.png`.

## Przed pierwszym płatnym klientem

- Regulamin i polityka prywatności z prawdziwymi danymi usługodawcy i hostingu; dla danych o zdrowiu
  (waga, pomiary, dieta) wyraźna zgoda – art. 9 RODO (w Demo Gym `LEGAL=on`).
- Umowa powierzenia przetwarzania danych (art. 28 RODO) z siłownią, jeśli to ona jest administratorem danych klientów.
- **Media ćwiczeń Gym visual** w Demo Gym nie są na AGPL: komercyjnie tylko z własną licencją
  (gymvisual.com) albo obraz bez mediów (`EXERCISE_MEDIA=0`).
- AGPL-3.0: kod źródłowy wersji, z której korzystają użytkownicy, musi być dla nich dostępny (te repozytoria
  są publiczne; zmiany wdrażaj dopiero po wypchnięciu).
- Kopie zapasowe poza serwerem i test ich odtworzenia.

## Licencja

Pliki tego repozytorium: AGPL-3.0, jak aplikacje.
