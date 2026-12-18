## Unreleased

* Report a nonzero exit status when native setup encounters malformed XML or
  a missing manifest or plist root. Missing platform files still only warn.

## 0.0.2

* Updated `permission_handler`, `args`, `path`, and `xml` dependencies to latest stable versions.
* Added type-safe API `EasyPermissions.request(Permission permission)` and `EasyPermissions.check(Permission permission)`.

## 0.0.1

* Initial release of EasyPermissions.
* Supports JSON-based configuration.
* Automated Android Manifest and iOS Info.plist setup.
* Support for Camera, Location, Microphone, Photos, Contacts, Notifications, and Bluetooth.
* Built-in error handling for Web.
