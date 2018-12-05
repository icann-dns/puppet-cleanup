
# cleanup

#### Table of Contents

1. [Description](#description)
2. [Setup - The basics of getting started with cleanup](#setup)

## Description

This module is used to clean up old files, cron jobs, packages and users.  It also ensures that `/etc/default/unbound` is deleted on ubuntu version greater then 14.04, im not sure why!

## Setup

simply include the module and add the files, cronjobs, packages and users to remove to yaml

```puppet
include cleanup
```
```yaml
cleanup::files:
- /foo/bar/1
- /foo/bar/2
cleanup::cronjobs:
- foobar1
- foobar2
cleanup::packages:
- foobar1
- foobar2
cleanup::users:
- joe
- mary
```

