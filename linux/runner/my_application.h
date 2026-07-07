#ifndef FLUTTER_tiketing_appLICATION_H_
#define FLUTTER_tiketing_appLICATION_H_

#include <gtk/gtk.h>

G_DECLARE_FINAL_TYPE(TiketingApplication,
                     tiketing_application,
                     MY,
                     APPLICATION,
                     GtkApplication)

/**
 * tiketing_application_new:
 *
 * Creates a new Flutter-based application.
 *
 * Returns: a new #TiketingApplication.
 */
TiketingApplication* tiketing_application_new();

#endif  // FLUTTER_tiketing_appLICATION_H_
