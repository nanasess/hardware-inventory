# Hardware Inventory

Personal hardware configuration management repository.

## Directory Structure

```
hardware-inventory/
├── machines/          # PC configurations
│   └── gaming-pc.md
├── peripherals/       # Peripheral devices
│   └── input-devices.md
├── spare-parts/       # Spare parts
├── archive/           # Past configurations
│   └── 2021-initial-build.md
├── configs/           # Exported application settings
│   └── gaming-pc/msi-center/ProfileData.dat
└── scripts/           # Utility scripts
    └── register-1password.sh.sample
```

## 1Password Integration

Sensitive information (price, shop) is stored in 1Password and referenced using template syntax:

```
{{ op://home-inventory/gaming-pc-cpu/price }}
{{ op://home-inventory/gaming-pc-cpu/shop }}
```

### Rendering with 1Password CLI

To view the actual values, use `op inject`:

```bash
op inject -i machines/gaming-pc.md
```

### Registering Items

Use the provided sample script to register hardware items to 1Password:

```bash
# Copy the sample and edit with your values
cp scripts/register-1password.sh.sample scripts/register-1password.sh
# Replace placeholders with actual values, then run
./scripts/register-1password.sh
```

## Workflow

### Adding Parts

```bash
# Edit the file, then commit
git add .
git commit -m "add: <part name>"
```

### Replacing Parts

1. Record the old part in the "Change History" section
2. Update with new part information
3. Commit

```bash
git commit -m "replace: <old part> → <new part>"
```

## Commit Types

| Type | Usage |
|------|-------|
| `add` | Add new part |
| `replace` | Replace part |
| `remove` | Remove part |
| `fix` | Fix documentation errors |
| `archive` | Move to archive |
