# F-list Profile Editor v0.5.1

A WYSIWYG profile editor that imports and exports readable F-list BBCode.

This is the standalone self-hosted release.

## Requirements

- Node.js 24 or newer
- npm

## Install and run

```bash
npm install
npm run build
npm start -- --hostname 0.0.0.0 --port 4173
```

The application will be available on port `4173`. For a public site, don't
expose that port: follow [Deploying with HTTPS](#deploying-with-https) below.

## Deploying with HTTPS

The server runs a finished release: the built site with Node.js included, so
Node.js and npm aren't needed there. Caddy sits in front of it, handles HTTPS
with a free, auto-renewing Let's Encrypt certificate, and passes requests to the
app on `127.0.0.1:4173`. The steps are for a 64-bit Debian or Ubuntu server, and
a Windows PC to build on.

1. **Point the domain at the VPS.** At your registrar, add an `A` record for
   `funnyeditor.site` with the VPS's IP address, and another for
   `www.funnyeditor.site` (or remove the `www` block from `deploy/Caddyfile`).
   Add `AAAA` records too if the VPS has IPv6.

2. **Build the release** on your PC and copy it over with the service file and
   Caddy config:

   ```powershell
   npm install
   powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1
   scp publish\profile-editor-linux-x64.tar.gz deploy\profile-editor.service deploy\Caddyfile user@server:
   ```

3. **Unpack it and run it as a service** on the server, as your own user:

   ```bash
   mkdir -p ~/profile-editor ~/.config/systemd/user
   tar xzf ~/profile-editor-linux-x64.tar.gz -C ~/profile-editor
   chmod 755 ~/profile-editor/node
   mv ~/profile-editor.service ~/.config/systemd/user/
   sudo loginctl enable-linger $USER   # start on boot, keep running when logged out
   systemctl --user daemon-reload
   systemctl --user enable --now profile-editor
   ```

4. **Install Caddy** from its own package source:
   <https://caddyserver.com/docs/install#debian-ubuntu-raspbian>

5. **Open ports 80 and 443** and give Caddy the site config:

   ```bash
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo cp ~/Caddyfile /etc/caddy/Caddyfile
   sudo systemctl reload caddy
   ```

   Open <https://funnyeditor.site>. The first visit can take a few seconds
   while the certificate is issued.

**Updating:** build and copy a new release, then on the server run:

```bash
systemctl --user stop profile-editor
rm -r ~/profile-editor/app
tar xzf ~/profile-editor-linux-x64.tar.gz -C ~/profile-editor
chmod 755 ~/profile-editor/node
systemctl --user start profile-editor
```

**If something's wrong:** `journalctl --user -u profile-editor` shows the app's
output and `sudo journalctl -u caddy` shows certificate problems (usually DNS not
pointing at the VPS yet, or ports 80/443 closed).

## Development

```bash
npm install
npm run dev
```

## Checks

```bash
npm test
npm run lint
npm run build
```

Profile imports, eicon searches, and character icon lookups use the included
server API routes. Keep the application running through `npm start`; serving
only static files will not provide those features.

## Feedback

The **Feedback** button appends each submission to `feedback.txt` in the folder
you run `npm start` from (set `FEEDBACK_FILE` to use another path). With the
service from `deploy/` it's `~/profile-editor/feedback.txt`; read it
with `cat ~/profile-editor/feedback.txt`. Entries are
just the text someone wrote, separated by a line of dashes. Nothing else is
recorded: no names, IP addresses, browsers or times. The file stops accepting
feedback at 10 MB until you clear it.
