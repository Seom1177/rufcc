# Rufcc
Graphical interface for the administration of functions for Asus laptops (ROG, TUF, ProArt, etc), serves as a GUI for asusctl and others, allowing hardware options to be modified without the need for command lines and improving the user experience of the original rog-control-center.

## Getting started

Check [this](docs/started.md) to setup the project.

## Features

- [ ] **Home Page**
- [ ] **GPU settings**
    - [ ] **Profile selection**
        - [X] **Asusd backend**
        - [ ] **Cardwire backend**
    - [ ] **Power Limits**
    - [ ] **Show user apps per gpu**
    - [ ] **GPU Reset**
- [X] **Fan curves**
- [ ] **Aura sync**
    - [ ] **brightness**
    - [ ] **Aura mode**
    - [ ] **Color options**
    - [ ] **Keyboard options**
    - [ ] **Splash control**
- [ ] **Anime Matrix**
- [ ] **Power**
    - [X] **Battery limits**
    - [ ] **Refresh rate**
    - [X] **Throttle policy for power states**
    - [X] **Energy Performance Preference (EPP) policy**
- [ ] **Armoury settings**
    - [ ] **Panel overdrive**
    - [ ] **power limits**
- [ ] **App settings**
    - [X] **Theme settings**
    - [X] **Language settings**
    - [X] **Accent color**
    - [ ] **Startup options**
    - [ ] **System tray**
- [X] **About page**
- [ ] **Provide manual install instructions**: Using tag packages (zip).
- [ ] **Provide AUR package**: To install through the AUR helper.
- [ ] **Provide DNF package**: To install through dnf.
- [ ] **Provide Flatpak package**: To install through the flathub repo.
- [ ] **Add more features**: Give ideas or suggestions, who knows? Maybe support for other brands or mobile app?


## Credits

- [Asus-linux](https://asus-linux.org/) Discord for give me feedback to start this project and Nero for clearing up my questions about rog_dbus.
- [Rinf](https://rinf.cunarist.org/introduction/) dev for creating this library and answering my questions directly.
- [Flutter Team](https://github.com/flutter/flutter) to quickly fix a problem I had with Wayland (Vram leak) and this wonderful framework.
- [Lucide](https://lucide.dev/) for the awesome icons.
- And more people in this community!

## AI Disclaimer

Some portions of this code have been written by some AI tools and reviewed by me, this doesn't mean the project is Vibe Code; the generated code was used in some components that I'm not very familiar with, check this [doc](docs/ai_code.md) to know more.

---

## License & Trademarks

Mozilla Public License 2 (MPL-2.0)

---

ASUS and ROG Trademark is either a US registered trademark or trademark of ASUSTeK Computer Inc. in the United States and/or other countries.

Reference to any ASUS products, services, processes, or other information and/or use of ASUS Trademarks does not constitute or imply endorsement, sponsorship, or recommendation thereof by ASUS.

The use of ROG and ASUS trademarks within this website and associated tools and libraries is only to provide a recognisable identifier to users to enable them to associate that these tools will work with ASUS ROG laptops.
