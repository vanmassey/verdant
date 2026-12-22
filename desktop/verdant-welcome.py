#!/usr/bin/python3
"""Small first-run welcome centre for Verdant's live MATE session."""
import os
import shutil
import subprocess
import sys

import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk  # noqa: E402

HOME = os.path.expanduser("~")
STATE_DIR = os.path.join(HOME, ".config", "verdant")
DISMISSED = os.path.join(STATE_DIR, "welcome-dismissed")


def launch(command):
    executable = shutil.which(command[0])
    if not executable:
        dialog = Gtk.MessageDialog(
            transient_for=window,
            flags=Gtk.DialogFlags.MODAL,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text="This tool is not available in this development build yet.",
        )
        dialog.run()
        dialog.destroy()
        return
    subprocess.Popen([executable, *command[1:]], start_new_session=True)


if os.path.exists(DISMISSED):
    sys.exit(0)

window = Gtk.Window(title="Welcome to Verdant")
window.set_default_size(760, 520)
window.set_border_width(28)
window.set_position(Gtk.WindowPosition.CENTER)
window.set_resizable(False)

provider = Gtk.CssProvider()
provider.load_from_data(b"""
window { background: #f2f6f0; color: #15362f; }
.title { font-size: 30px; font-weight: 700; color: #15362f; }
.subtitle { font-size: 14px; color: #526a60; }
.card { background: #ffffff; border-radius: 12px; padding: 14px; }
.action-title { font-size: 15px; font-weight: 700; }
.action-subtitle { color: #526a60; }
button { padding: 9px 12px; }
""")
Gtk.StyleContext.add_provider_for_screen(
    Gdk.Screen.get_default(), provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
)

outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=18)
window.add(outer)

brand = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=18)
logo_path = "/usr/share/pixmaps/verdant.svg"
if os.path.exists(logo_path):
    logo = Gtk.Image.new_from_file(logo_path)
    logo.set_pixel_size(76)
    brand.pack_start(logo, False, False, 0)

intro = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
title = Gtk.Label(label="Welcome to Verdant")
title.set_xalign(0)
title.get_style_context().add_class("title")
intro.pack_start(title, False, False, 0)
subtitle = Gtk.Label(label="A fresh, thoughtful starting point for everyday computing.")
subtitle.set_xalign(0)
subtitle.set_line_wrap(True)
subtitle.get_style_context().add_class("subtitle")
intro.pack_start(subtitle, False, False, 0)
brand.pack_start(intro, True, True, 0)
outer.pack_start(brand, False, False, 0)

separator = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
outer.pack_start(separator, False, False, 0)

section = Gtk.Label(label="Make yourself at home")
section.set_xalign(0)
section.get_style_context().add_class("title")
section.set_markup("<span size='large' weight='bold'>Make yourself at home</span>")
outer.pack_start(section, False, False, 0)


def add_action(title_text, description, button_text, command):
    card = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=16)
    card.get_style_context().add_class("card")
    details = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
    name = Gtk.Label(label=title_text)
    name.set_xalign(0)
    name.get_style_context().add_class("action-title")
    details.pack_start(name, False, False, 0)
    note = Gtk.Label(label=description)
    note.set_xalign(0)
    note.set_line_wrap(True)
    note.get_style_context().add_class("action-subtitle")
    details.pack_start(note, False, False, 0)
    card.pack_start(details, True, True, 0)
    button = Gtk.Button(label=button_text)
    button.set_valign(Gtk.Align.CENTER)
    button.connect("clicked", lambda _button: launch(command))
    card.pack_start(button, False, False, 0)
    outer.pack_start(card, False, False, 0)


add_action("Install Verdant", "Install Verdant onto this computer. Back up important data first.", "Launch installer", ["pkexec", "calamares"])
add_action("Software", "Review installed applications and manage packages.", "Open Synaptic", ["synaptic-pkexec"])
add_action("System settings", "Adjust displays, keyboard, appearance, and other desktop settings.", "Settings", ["mate-control-center"])
add_action("Files", "Browse documents, drives, and connected devices.", "Open files", ["caja"])
add_action("Web browser", "Get online and explore the web.", "Open Firefox", ["firefox-esr"])

footer = Gtk.Label()
footer.set_markup(
    "<span size='small'>Live preview: changes made in this session are temporary and disappear at shutdown.</span>"
)
footer.set_xalign(0)
footer.set_line_wrap(True)
footer.get_style_context().add_class("subtitle")
outer.pack_start(footer, False, False, 0)

close_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL)
close_row.set_halign(Gtk.Align.END)
close_button = Gtk.Button(label="Finish")
close_button.connect("clicked", lambda _button: window.destroy())
close_row.pack_start(close_button, False, False, 0)
outer.pack_start(close_row, False, False, 0)


def on_destroy(_window):
    os.makedirs(STATE_DIR, exist_ok=True)
    with open(DISMISSED, "w", encoding="utf-8") as marker:
        marker.write("dismissed\n")
    Gtk.main_quit()


window.connect("destroy", on_destroy)
window.show_all()
Gtk.main()
