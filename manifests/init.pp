# @summary
#   Module to clean up old files, cronjobs and packages
#
# @param files
#   An array of files to remove
# @param cronjobs
#   An array of cronjobs to remove
# @param packages
#   An array of packages to remove
# @param users
#   An array of users to remove
#
class cleanup (
  Optional[Array[Stdlib::Absolutepath]] $files       = [],
  Optional[Array[Stdlib::Absolutepath]] $directories = [],
  Optional[Array[String[1]]]            $cronjobs    = [],
  Optional[Array[String[1]]]            $packages    = [],
  Optional[Array[String[1]]]            $users       = [],
) {
  # pkgng does not support purgable
  $packages_ensure = $facts['os']['family'] ? {
    'Debian' => purged,
    default  => absent,
  }
  if ! empty($directories) {
    file { $directories:
      ensure => absent,
      force  => true,
    }
  }
  if ! empty($files) {
    file { $files:
      ensure => absent,
    }
  }
  if ! empty($cronjobs) {
    cron { $cronjobs:
      ensure => absent,
    }
  }
  if ! empty($packages) {
    package { $packages:
      ensure => $packages_ensure,
    }
  }
  if ! empty($users) {
    user { $users:
      ensure => absent,
    }
  }
  # I cant rember why we do this?
  if $facts['os']['name'] == 'Ubuntu' {
    if $::facts['os']['release']['major'].versioncmp('14.04') > 0  {
      file {'/etc/default/unbound':
        ensure => absent;
      }
    }
  }
}
