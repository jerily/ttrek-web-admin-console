# Admin console

Each mount provides a permission-gated dashboard. Mount the account package and give each console a stable ID. A console with ID `admin` discovers widgets contributed to `console/admin`. The account menu and account actions automatically link to consoles the signed-in member can enter.

```json
{"mounts":[
  {"package":"ttrek-web-user","id":"members","prefix":"/account"},
  {"package":"ttrek-web-admin-console","id":"admin","prefix":"/admin"},
  {"package":"ttrek-web-admin-console","id":"staff","prefix":"/operations",
   "settings":{"entry_permission":"marketplace.manage","title_key":"market:staff"}}],
 "placements":[
  {"into":["console/staff"],"widget":"user/manage_accounts","labelKey":"user_account:manage_users"},
  {"into":["user/account_actions.links"],"route":"staff","labelKey":"market:staff"}]}
```

Drag a widget by its grip to rearrange the dashboard. With a keyboard, activate the grip, use the arrow keys to move the widget, then press Enter to save or Escape to cancel. The browser remembers the order for this account and console. Newly available widgets follow the saved ones in their configured order.

Supply `i18n/market.json` for the app-owned label and declare `staff` as a GET route in the app. A route reference in a package resolves against its own mount. To select a route in another mount, use `{"mount":"members","id":"account"}`. The route supplies its URL and access requirement.

The default console entry permission is `admin_dashboard.manage`. Each widget declares its own permission. The same checks apply when opening its detail URL directly. `user/manage_accounts` requires `users.manage`. `user/manage_groups` requires `groups.permissions.manage` and lets an authorized editor create groups, manage assignments and grant or revoke permissions. The reserved administrator group is host-managed.

Packages declare defaults in their own `app.json`. A missing optional destination leaves that contribution inactive. Application placements can add tools, change order, label or display, or set `enabled` to false for an existing placement. Use `display: "inline"` for small summaries. The default `detail` opens the selected widget under `<prefix>/widgets/<namespace>/<widget>` and loads its data on demand.

The host prepares the account service and supplies the request’s placement plan and widget registry. A custom native launcher calls `::ttrek::web::console::mount $router [dict create prefix /admin options [dict create -id admin -user $accounts]]` and passes the compiled plan, widget catalog and render callback in the request context.

## Browser assets

The `cdn.files` list in [app.json](app.json) registers the browser files under `assets/`. The host supplies the package URLs in `ttrek_cdn`. Standalone templates retain the original local routes. Register new imports and stylesheets with their sibling files and release a new package version when the bytes change.
