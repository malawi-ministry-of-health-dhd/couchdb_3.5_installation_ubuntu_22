# Offline CouchDB 3.5 Installation Guide (Ubuntu 24.04)

This folder installs **Apache CouchDB 3.5.2.1** on **Ubuntu 24.04 (noble)**
completely offline — every package it needs is bundled here, so no internet
connection is required on the target machine.

| File                                     | Purpose                              |
| ---------------------------------------- | ------------------------------------ |
| `couchdb_3.5.2.1~noble_amd64.deb`        | Apache CouchDB 3.5.2.1               |
| `libmozjs-115-0t64_115.10.0-1_amd64.deb` | SpiderMonkey engine CouchDB requires |

> These two packages are all that's missing on a normal machine. The remaining
> dependencies (`libicu74`, `libssl3t64`, `libtinfo6`, `zlib1g`, `curl`,
> `adduser`, ...) ship with the standard Ubuntu 24.04 base install, so nothing
> is ever downloaded.

## Getting the files onto an offline machine

On a machine **with** internet, copy this whole `couchdb_3.5_installation`
folder to a USB drive, then copy it onto the offline Ubuntu 24.04 server.

## Installation

1. Open a terminal in this folder:

   ```bash
   cd couchdb_3.5_installation
   ```

2. Run the installer (it removes any old CouchDB and installs 3.5, offline):

   ```bash
   sudo bash install.sh
   ```

3. Follow the on-screen prompts. When prompted:
   - Keep the default settings, **except** the IP address binding — set it to
     `0.0.0.0`.
   - For the admin password, make sure it matches the password in:

     ```
     /var/www/nlims_controller/config/couchdb.yml
     ```

     Keep the default admin user (`admin`).

## Verification

4. Confirm the install succeeded:

   ```bash
   curl -X GET localhost:5984
   ```

   You should see something like:

   ```json
   {"couchdb":"Welcome","version":"3.5.2", ... ,"vendor":{"name":"The Apache Software Foundation"}}
   ```

5. Open the CouchDB admin UI in a browser:

   ```
   http://server_ipaddress:5984/_utils
   ```

   Sign in with username `admin` and the password you set.

## Auto-Start on Reboot

The installer already runs `systemctl enable couchdb` for you. To confirm or
re-enable it:

```bash
sudo systemctl enable couchdb
```

## Notes

- This bundle is built for **Ubuntu 24.04 (noble)** only. For other Ubuntu
  releases (16.04 / 20.04 / 22.04, or CouchDB 3.4.x on 24.04), use the separate
  `couchdb_installation` folder.
- If `apt-get -f install` reports a missing dependency, the installer runs it
  with `--no-download`, so a genuine base-system package is missing. Install
  that one package from your Ubuntu media/mirror, then re-run `sudo bash install.sh`.
