#include "my_application.h"

int main(int argc, char** argv) {
  // TODO: Delete this when the Flutter engine fix VRAM memory leak on Wayland. (I dont like X11)
  g_setenv("GDK_BACKEND", "x11", TRUE);

  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
