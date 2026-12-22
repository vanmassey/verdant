#!/usr/bin/env python3
"""Static safety checks for Verdant's Calamares configuration."""
from pathlib import Path
import sys

import yaml

ROOT = Path(__file__).resolve().parent.parent
CALAMARES = ROOT / "config" / "calamares"


def load_yaml(path):
    with path.open(encoding="utf-8") as stream:
        value = yaml.safe_load(stream)
    if not isinstance(value, dict):
        raise ValueError(f"{path.relative_to(ROOT)} must contain a YAML mapping")
    return value


def require(condition, message):
    if not condition:
        raise ValueError(message)


def main():
    settings = load_yaml(CALAMARES / "settings.conf")
    require(settings.get("branding") == "verdant", "settings.conf must select Verdant branding")
    phases = settings.get("sequence", [])
    exec_phases = [phase.get("exec", []) for phase in phases if isinstance(phase, dict) and "exec" in phase]
    show_phases = [phase.get("show", []) for phase in phases if isinstance(phase, dict) and "show" in phase]
    require(bool(show_phases), "installer needs at least one interactive show phase")
    require(bool(exec_phases), "installer needs an execution phase")
    modules = [module for phase in exec_phases for module in phase]
    for module in ("partition", "mount", "unpackfs", "removeuser", "users", "displaymanager", "initramfs", "bootloader", "packages", "umount"):
        require(module in modules, f"installer sequence is missing required module: {module}")

    unpack = load_yaml(CALAMARES / "modules" / "unpackfs.conf")
    entries = unpack.get("unpack", [])
    require(len(entries) == 1, "expected exactly one root filesystem source")
    entry = entries[0]
    require(entry.get("source") == "/run/verdant-media/live/filesystem.squashfs", "installer source must be the live ISO SquashFS")
    require(entry.get("sourcefs") == "squashfs" and entry.get("destination") == "", "installer must unpack SquashFS to target root")
    excludes = set(entry.get("exclude", []))
    for path in (
        "etc/lightdm/lightdm.conf.d/50-verdant-live.conf",
        "etc/sudoers.d/90-verdant-live",
        "etc/polkit-1/rules.d/49-verdant-live-calamares.rules",
        "etc/calamares/**",
        "usr/share/applications/verdant-installer.desktop",
    ):
        require(path in excludes, f"installed system must exclude live-only privilege config: {path}")

    removeuser = load_yaml(CALAMARES / "modules" / "removeuser.conf")
    require(removeuser.get("username") == "verdant", "installer must remove the live-session user")
    users = load_yaml(CALAMARES / "modules" / "users.conf")
    require(users.get("sudoersGroup") == "sudo", "installed user should use Debian's sudo group")
    require(users.get("setRootPassword") is False, "installer must use the created user account, not enable root login")

    displaymanager = load_yaml(CALAMARES / "modules" / "displaymanager.conf")
    require(displaymanager.get("displaymanagers") == ["lightdm"], "installer should configure LightDM")
    packages = load_yaml(CALAMARES / "modules" / "packages.conf")
    require(packages.get("backend") == "apt", "installer package backend must be APT")
    operations = packages.get("operations", [])
    require(any("try_remove" in operation and "calamares" in operation["try_remove"] for operation in operations),
            "installed system should attempt to remove the installer package")

    branding = load_yaml(CALAMARES / "branding" / "verdant" / "branding.desc")
    require(branding.get("componentName") == "verdant", "branding component name must be verdant")
    require(branding.get("strings", {}).get("productName") == "Verdant", "installer branding must say Verdant")
    require((CALAMARES / "branding" / "verdant" / "branding.desc").is_file(), "missing branding descriptor")
    print("Calamares configuration checks passed (this does not test a disk installation).")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, TypeError) as error:
        print(f"Calamares configuration validation failed: {error}", file=sys.stderr)
        sys.exit(1)
