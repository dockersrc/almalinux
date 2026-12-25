## 👋 Welcome to almalinux 🚀  

almalinux base image, published as `casjaysdev/almalinux`.
It ships no services of its own; use it directly or as a `FROM` base.  
  
  
## Install my system scripts  

```shell
 sudo bash -c "$(curl -q -LSsf "https://github.com/systemmgr/installer/raw/main/install.sh")"
 sudo systemmgr --config && sudo systemmgr install scripts  
```
  
## Automatic install/update  
  
```shell
dockermgr update os almalinux
```
  
## Install and run container
  
```shell
mkdir -p "/srv/root/docker/casjaysdev/almalinux/latest"
git clone "https://github.com/dockermgr/almalinux" "$HOME/.local/share/CasjaysDev/dockermgr/almalinux"
cp -Rfva "$HOME/.local/share/CasjaysDev/dockermgr/almalinux/rootfs/." "/srv/root/docker/casjaysdev/almalinux/latest/"
docker run -d \
--restart always \
--privileged \
--name casjaysdev-almalinux-latest \
--hostname almalinux \
-e TZ=${TIMEZONE:-America/New_York} \
-v "/srv/root/docker/casjaysdev/almalinux/latest/data:/data:z" \
-v "/srv/root/docker/casjaysdev/almalinux/latest/config:/config:z" \
casjaysdev/almalinux:latest
```
  
## via docker-compose  
  
```yaml
version: "2"
services:
  ProjectName:
    image: casjaysdev/almalinux
    container_name: casjaysdev-almalinux-latest
    environment:
      - TZ=America/New_York
      - HOSTNAME=almalinux
    volumes:
      - "/srv/root/docker/casjaysdev/almalinux/latest/data:/data:z"
      - "/srv/root/docker/casjaysdev/almalinux/latest/config:/config:z"
    restart: always
```

## Tags

Images are built for `linux/amd64` and `linux/arm64`.

| Tag | Dockerfile | Built from |
|-----|------------|------------|
| `latest` | `Dockerfile` | `almalinux:latest` |
| `8` | `Dockerfile.8` | `almalinux:8` |
| `8-dev` | `Dockerfile.8-dev` | `almalinux:8` |
| `9` | `Dockerfile.9` | `almalinux:9` |
| `9-dev` | `Dockerfile.9-dev` | `almalinux:9` |
| `10` | `Dockerfile.10` | `almalinux:10-kitten` |
| `10-dev` | `Dockerfile.10-dev` | `almalinux:10-kitten` |

The default build also pushes a year-month tag (`yymm`) with `latest`.

- The `10` variants are built from `almalinux:10-kitten`.
- `8-dev` and `9-dev` also install the CasjaysDev scripts, PHP 7.4 and
  the [development package list](https://github.com/pkmgr/rhel/blob/main/lists/development.list);
  names the repositories do not provide are skipped. `10-dev` has no
  extra install step.
- `8-dev` and `9-dev` start `/usr/sbin/init` instead of
  `entrypoint.sh`, so the runtime variables and commands below are not
  applied at container start.

## Commands

| Command | Result |
|---------|--------|
| none | runs any `init.d` service scripts, then stays running |
| any program, e.g. `bash -c '...'` | replaces the entrypoint; its exit status is the container's |
| `shell [args]` | login shell, or `sh` with the given arguments |
| `exec <cmd>` | runs the command |
| `init` | prepares the container and exits |
| `healthcheck` | runs the health check |

## Supported environment variables

Pass these with `docker run -e` or compose `environment`. Files in
`/config/env/*.sh` are read afterwards and override them.

| Variable | Default | Effect |
|----------|---------|--------|
| `TZ` | `America/New_York` | time zone, applied on first start |
| `LANG` | `en_US.UTF-8` | locale; `LC_ALL` follows it |
| `ENTRYPOINT_MESSAGE` | `yes` | `no` silences the startup lines |
| `DEBUGGER` | unset | `on` enables script tracing |
| `DEBUGGER_OPTIONS` | unset | extra `set` flags when debugging |
| `HEALTH_ENABLED` | `yes` | any other value makes the health check pass without checking |
| `CUSTOM_DNS` | unset | `yes` keeps the container's `/etc/resolv.conf`; otherwise it is replaced on first start |
| `EMAIL_RELAY` | unset | mail relay as `host[:port]` (else `172.17.0.1:25`), written to `/config/postfix/main.cf` if that file is absent, which starts postfix |

Set the host name with `--hostname`; an `-e HOSTNAME` value is
overwritten.

The image also sets `TERM`, `PATH`, `SHELL`, `USER`, `CONTAINER_NAME`,
`WWW_ROOT_DIR` and `DISTRO_VERSION` (the image version, such as
`latest`).

Executables placed in `/config/bin` or `/data/bin` are linked into
`/usr/local/bin` on first start. A derived image can set its own
defaults in `/usr/local/etc/docker/functions/*.sh` with
`export VAR="${VAR:-value}"`.

## Build arguments

| Argument | Purpose |
|----------|---------|
| `PULL_URL`, `DISTRO_VERSION` | base image and tag |
| `PACK_LIST` | packages installed at build time |
| `TIMEZONE`, `LANGUAGE` | default time zone and locale |

## Get source files  
  
```shell
dockermgr download src os almalinux
```
  
## Build container  
  
```shell
git clone "https://github.com/dockersrc/almalinux" "$HOME/Projects/github/dockersrc/almalinux"
cd "$HOME/Projects/github/dockersrc/almalinux" && buildx all 
```
  
## Authors  
  
🤖 casjay: [Github](https://github.com/casjay) 🤖  
⛵ casjaysdev: [Github](https://github.com/dockersrc) [Docker](https://hub.docker.com/u/casjaysdev) ⛵
