# Secrets Management (`sops-nix`)

Because **MercInfra** is a public repository for effortless Live ISO installation, **no plaintext secrets are ever committed here**.

First-boot works out of the box with zero secrets required (`merc.sops.enable` defaults to `false`). When you're ready to manage Tailscale auth keys, hashed user passwords, VPN credentials, or API tokens declaratively in Git:

## 1. Generate Your Personal Admin Age Key (on Laptop)

```bash
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
# Print your public key (starts with `age1...`):
age-keygen -y ~/.config/sops/age/keys.txt
```

Paste that `age1...` public key into `secrets/.sops.yaml` under `&admin_mercury`.

## 2. Collect Each Host's Age Public Key

After installing each host, derive its age public key from its SSH host key:

```bash
ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub
```

Paste each host's `age1...` key into `secrets/.sops.yaml` (`&host_desktop`, `&host_laptop`, `&host_rpi`, `&host_server`).

## 3. Create & Encrypt `secrets/secrets.yaml`

```bash
cd ~/MercInfra
sops secrets/secrets.yaml
```

Example structure inside `secrets/secrets.yaml` (encrypted automatically by `sops` on save):

```yaml
tailscale_authkey: tskey-auth-xxxxxxxxxxxx
mercury_password_hash: $6$rounds=100000$... # Generate with: mkpasswd -m sha-512
```

## 4. Enable `sops-nix` in NixOS

In `modules/nixos/core/sops.nix` (or per host), enable:

```nix
merc.sops.enable = true;
```

Then uncomment the secrets you want to wire up (e.g., `services.tailscale.authKeyFile = config.sops.secrets.tailscale_authkey.path;`) and run `rebuild`.
