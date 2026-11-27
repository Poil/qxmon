# qxmon: q3mon and q4mon

Web-based server browsers and monitors for **Quake 3** (q3mon v0.2a) and **Quake 4** (q4mon v2.4a), written in Perl CGI on top of [qstat](https://github.com/Unity-Technologies/qstat). They list servers from a master server, filter them by game type, map, mod or player, and show live details for a single server.

## Author and license

q3mon and q4mon were written by **slackX** ([dev1ance.net](http://www.dev1ance.net/), project home [qxmon.net](http://www.qxmon.net/)). Both sites are offline and the original downloads are no longer published anywhere, so this repository keeps a working copy alive.

The original archives came with **no license file**; the README only says the software "is available for anyone who wants to use it". All rights remain with the original author. If you are slackX and want this repository changed or taken down, please open an issue.

## History of this repository

- **First commit:** the code as deployed on web.quakelive.fr since 2021, unmodified except for site configuration (server lists, cache paths).
- **Later commits:** fixes for modern Perl and security, listed below.

### Fixes (2026)

- **Perl 5.12+ compatibility:** the parsers used `split(/,,/, $_)` in scalar or void context to fill `@_` implicitly. Perl removed that behaviour, so every query scanned the servers and then showed "NO SERVERS WERE FOUND". These calls are now `@_ = split(...)`.
- **Command injection:** `q_master`, `q_master_search`, `q_protocol`, the favorites cookie and the spy server list were interpolated into the `qstat` shell command unchecked, so a crafted URL could run any command as the web server user. Every value now goes through `qsafe()` (in `*_includes/*-functions.pl`), which accepts only hostnames, `ip:port` and protocol numbers.
- **Cache path:** `$browser_cache` points to the real cache directory under `html/`.
- **Cross-site scripting (XSS):** request parameters (`q_map`, `q_mod`, `q_country`, `q_gnname`, …), the favorites cookie, and everything returned by game servers (names, rules, players) were written into the pages unescaped. Everything is now HTML-escaped where it enters the scripts: request parameters and cookies when they are read, qstat output and cache files line by line, all with the `h()` helper. Entities produced by `qstat -htmlmode` are not escaped twice.
- **Rule variables:** the scripts turn every server rule into a Perl variable (`${$var_name} = ...`). A rogue game server could overwrite the app's own settings, some of which are printed inside JavaScript (`$cookie_domain`), or Perl's special variables. `qx_rule_ok()` now accepts only plain lowercase names, and rejects the settings listed in `%qx_protected` and any `q_*` request variable.

### Known issues

- Under `ScriptAlias`, **every** file in the cgi-bin folders runs as a program: configs, includes, `bin/update_cachefile.pl`, and any backup copy (`*.bak`, `*.old`) you leave there. Keep backups out of cgi-bin, and only allow the entry points (see installation step 5).
- The pages reference long-gone services: Google Analytics `urchin.js`, Xfire, Qtracker, and some master servers.

## Layout

```
q3mon/cgi-bin/   Perl scripts: q3mon-browser.pl, q3mon-spy.pl, q3mon-nm.pl, config, includes, bin/update_cachefile.pl
q3mon/html/      static files served at /q3mon/: css, images, js, cache/
q4mon/cgi-bin/   same for Quake 4 (config.pl, q4mon-*.pl)
q4mon/html/      static files served at /q4mon/
```

The original install instructions are in [q3mon/README.md](q3mon/README.md) and [q4mon/README.md](q4mon/README.md). The author's `CHANGES.txt` files are in `q3mon/html/` and `q4mon/html/`.

## Installation (Debian/Ubuntu, Apache)

1. **Install the dependencies:**
   ```sh
   sudo apt install apache2 qstat libcgi-pm-perl
   sudo a2enmod cgid
   ```
   Debian's `qstat` package installs the binary as `/usr/bin/quakestat`. Set `$QstatPath` in the configs to wherever qstat is.

2. **Copy the files:**
   ```sh
   sudo cp -r q3mon/cgi-bin /usr/lib/cgi-bin/q3mon
   sudo cp -r q4mon/cgi-bin /usr/lib/cgi-bin/q4mon
   sudo cp -r q3mon/html /var/www/html/q3mon
   sudo cp -r q4mon/html /var/www/html/q4mon
   ```
   The scripts `require` their config from these absolute paths: `bin/update_cachefile.pl` uses `/usr/lib/cgi-bin/q[34]mon/...`. If you use other paths, change those `require` lines.

3. **Edit `q3mon-config.pl` and `config.pl`:**
   - `$QstatPath`;
   - `$browser_cache`, e.g. `/var/www/html/q4mon/cache/cache_list`;
   - the image, CSS and script URLs;
   - your own server list (`@quake3servers` / `@quake4servers`).

4. **Serve the static files** at `/q3mon` and `/q4mon` if they are not under your DocumentRoot. Add this to the site's `<VirtualHost>`:
   ```apache
   Alias /q3mon /var/www/html/q3mon
   Alias /q4mon /var/www/html/q4mon
   <Directory ~ "^/var/www/html/q[34]mon">
       Options -Indexes
       Require all granted
   </Directory>
   ```

5. **Lock down cgi-bin.** Under `ScriptAlias` every file in these folders runs as a program, so allow only the entry points. Debian's `/cgi-bin/` alias (`serve-cgi-bin.conf`) is global, so make this a global config too: it then covers every virtual host. Create `/etc/apache2/conf-available/qmon-cgi.conf`:
   ```apache
   # q3mon/q4mon: only the entry points may run as CGI; configs, includes and bin/ stay private
   <Directory ~ "^/usr/lib/cgi-bin/q[34]mon">
       Require all denied
       <FilesMatch "^(|q[34]mon|index\.cgi|q[34]mon-(browser|spy|nm)\.pl)$">
           Require all granted
       </FilesMatch>
   </Directory>
   ```
   The empty alternative and `q[34]mon` in the pattern let the folder URLs `/cgi-bin/q3mon/` and `/cgi-bin/q4mon/` through: Apache checks a folder request against the folder's own name before serving `index.cgi`. Then enable it:
   ```sh
   sudo a2enconf qmon-cgi && sudo apache2ctl configtest && sudo systemctl reload apache2
   ```
   Check: `curl -s -o /dev/null -w '%{http_code}\n' https://your.site/cgi-bin/q4mon/config.pl` must print `403`.

6. **Refresh the "Local Cache" list** with cron. Without it, the cached list goes stale.
   ```
   # /etc/cron.d/qmon-cache
   */5 * * * *  root  /usr/bin/perl /usr/lib/cgi-bin/q4mon/bin/update_cachefile.pl >/dev/null 2>&1
   */10 * * * * root  /usr/bin/perl /usr/lib/cgi-bin/q3mon/bin/update_cachefile.pl >/dev/null 2>&1
   ```

7. **Open** `/cgi-bin/q3mon/q3mon-browser.pl` and `/cgi-bin/q4mon/q4mon-browser.pl`.
