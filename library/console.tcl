package require -exact ttrek-web-admin-console::manifest 0.2.1
package require ttrek-web-user 3.0.0
package require ttrek-web-widgets 0.2.0
namespace eval ::ttrek::web::console {}

proc ::ttrek::web::console::mount {router context} {
    set options [::ttrek::web::core::mount_options $context]
    if {[dict exists $context dependencies ttrek-web-user]} {
        dict set options -user [dict get $context dependencies ttrek-web-user]
    }
    set id [lindex [split [dict getdef $context provider {}] @] 1]
    if {$id ne {}} {dict set options -id $id}
    if {[dict exists $options -config]} {
        dict set options -settings [dict get $options -config]
        dict unset options -config
    }
    set mount [::ttrek::web::core::options {-prefix /admin -id admin -user {} -settings {}} {*}$options]
    if {[dict get $mount -user] eq {}} {error "A console requires a prepared account mount"}
    set manifest [::ttrek::web::core::manifest ttrek-web-admin-console]
    set plan [::ttrek::web::core::route_plan $manifest [dict get $mount -prefix] $mount]
    ::ttrek::web::core::install_component_routes $router
    ::ttrek::web::core::install $router $plan ::ttrek::web::user::request_dispatch
    return [dict create service $mount]
}

proc ::ttrek::web::console::stylesheet {request context params} {
    set root [::ttrek::web::core::directory ttrek-web-admin-console]
    return [::ttrek::web::core::response 200 [::ttrek::web::core::read_text [file join $root assets console.css]] {text/css; charset=utf-8}]
}

proc ::ttrek::web::console::page {mount request context params} {
    set auth [dict get $mount -user]
    set user [::ttrek::web::user::current_user $auth $request $context]
    if {$user eq {}} {
        return [::ttrek::web::user::sign_in_redirect $auth $request]
    }
    set point console/[dict get $mount -id]
    set console [dict get $context placement_plan consoles $point]
    set authorize [list ::ttrek::web::user::widget_access $auth]
    if {![{*}$authorize [dict get $console access] $request $context]} {
        return [::ttrek::web::core::response 403 Forbidden text/plain]
    }
    set visible [::ttrek::web::core::visible_placements $point $request $context $authorize]
    set detail [dict exists $params widget]
    if {$detail} {
        set name [dict get $params namespace]/[dict get $params widget]
        if {![dict exists $context placement_plan items $point $name]} {return [::ttrek::web::core::response 404 {Not found} text/plain]}
        if {![dict exists $visible $name]} {return [::ttrek::web::core::response 403 Forbidden text/plain]}
        set visible [dict create $name [dict get $visible $name]]
    }
    try {
        set fields [::ttrek::web::i18n::package_fields ttrek-web-admin-console admin_console $context]
        dict set fields package_widgets [list M [dict merge [lindex [dict get [::ttrek::web::i18n::package_fields ttrek-web-widgets widgets_ui $context] package_widgets] 1] [lindex [dict get $fields package_widgets] 1]]]
        set labels {}
        set fragments {}
        set links {}
        set selections {}
        set order {}
        set templates [::ttrek::web::widgets::presentation_templates]
        set root [::ttrek::web::core::directory ttrek-web-admin-console]
        set title [::ttrek::web::core::placement_label $console $context]
        dict for {key item} $visible {
            set label [::ttrek::web::core::placement_label $item $context]
            dict set labels $key [list S $label]
            lappend order [list S $key]
            if {$detail || [dict get $item display] eq "inline"} {
                lappend selections [dict get $item widget]
                if {$detail} {
                    set title $label
                    dict set context placement_href [dict get $item href]
                }
            } else {
                dict set links $key [list S [dict get $item href]]
            }
        }
        if {[llength $selections]} {
            set plan [::ttrek::web::widgets::collect [dict get $context placement_elements] {*}$selections]
            set rendered [{*}[dict get $context placement_render] $request $context $plan]
            set fragments [dict merge $fragments [lindex [dict get $rendered widget_fragments] 1]]
        }
        dict set fields title [list S $title]
        dict set fields console_base [list S [string trimright [dict get $mount -prefix] /]]
        dict set fields back [list S [expr {$detail ? [dict get $mount -prefix] : [dict get $auth -account-home]}]]
        dict set fields detail [list BOOL $detail]
        dict set fields widget_order [list L $order]
        dict set fields widget_order_scope [list S [list ttrek:console-order [dict get $auth -store -tenant] [dict get $user id] $point [dict get $mount -prefix]]]
        dict set fields widget_links [list M $links]
        dict set fields widget_labels [list M $labels]
        dict set fields widget_label_keys {M {}}
        dict set fields widget_fragments [list M $fragments]
        set template [::ttrek::web::core::read_text [file join $root templates console.jinja]]
        set html [::jinja2::render $template [::tjson::typed_to_json [list M [::ttrek::web::core::browser_fields $fields]]] -templates $templates -path console.jinja]
        return [::ttrek::web::core::response 200 $html]
    } trap {WEB USER} {message options} {
        return [::ttrek::web::core::response [lindex [dict get $options -errorcode] 2] [::ttrek::web::user::error_copy $context $options] text/plain]
    } trap {WEB CORE} {message options} {
        return [::ttrek::web::core::response [lindex [dict get $options -errorcode] 2] $message text/plain]
    }
}
package provide ttrek-web-admin-console 0.2.1
