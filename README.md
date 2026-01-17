# rufcc

## Getting started

Check [this](docs/started.md) to setup the project

### Why not continue

Sadly, this project will not move forward, at least not until Flutter is fully compatible with Wayland. After much research, there is a bug in Flutter that prevents shaders from being cleaned when the window size is changed, causing you to easily fill up the GPU memory and encounter problems such as [issue](https://github.com/flutter/flutter/issues/174762). Applications such as the Ubuntu installer avoid this problem by preventing you from changing the window size, while RustDesk forces the use of X11/XWayland to function, This could cause problems such as the app not scaling correctly with fractional scaling, so that is why I stop (I will continue with [tauri](https://gitlab.com/Seom88/ruf-control-center) version).