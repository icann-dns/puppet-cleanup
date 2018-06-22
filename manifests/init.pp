# Class: cleanup class. Intended to perform host cleanup operations.
#
# @summary
#   Module to clean up old files, cronjobs and packages
#
# @param files
#   An array of files to remove
# @param cronjobs
#   An array of cronjobs to remove
# @param packages
#   An array of cronjobs to packages
#
class cleanup (
  Optional[Array[Stdlib::Absolutepath]] $files    = [],
  Optional[Array[String[1]]]            $cronjobs = [],
  Optional[Array[String[1]]]            $packages = [],
) {
  # pkgng does not support purgable
  $packages_ensure = $facts['os']['family'] ? {
    'Debian' => purged,
    default  => absent,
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
  # I cant rember why we do this?
  if $facts['os']['name'] == 'Ubuntu' {
    if $::facts['os']['release']['major'].versioncmp('14.04') > 0  {
      file {'/etc/default/unbound':
        ensure => absent;
      }
    }
  }
}
