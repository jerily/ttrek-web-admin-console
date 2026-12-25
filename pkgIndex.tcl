package ifneeded ttrek-web-admin-console::manifest 0.2.1 [list apply {{dir} {
    package require ttrek-web-core 0.3.3
    ::ttrek::web::core::register ttrek-web-admin-console $dir
    package provide ttrek-web-admin-console::manifest 0.2.1
}} $dir]
package ifneeded ttrek-web-admin-console 0.2.1 [list source [file join $dir library console.tcl]]
