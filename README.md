# armada-odin2mini-sleepfix

Stock [Armada](https://github.com/armada-os/armada) `beta` with one change: the
kernel carries the two patches from
[armada-os/armada#731](https://github.com/armada-os/armada/pull/731), which power
down the Odin 2 Mini's mini-LED backlight driver and cst340 touchscreen across
sleep (tracked upstream as
[#593](https://github.com/armada-os/armada/issues/593)).

## How it works

Every 4 hours the workflow checks `ghcr.io/armada-os/armada:beta`. When upstream
publishes a new image it:

1. checks out upstream at the exact revision that image was built from,
2. pulls the two patches from the PR at a pinned, checksummed commit and adds
   them to the kernel patch series,
3. builds the kernel with upstream's own package build,
4. layers that kernel (and a regenerated initramfs) onto the upstream image,
5. pushes `ghcr.io/gsmumbo-forks/armada-odin2mini-sleepfix:beta`.

Nothing else in the image differs from upstream.

## Use

```sh
sudo bootc switch ghcr.io/gsmumbo-forks/armada-odin2mini-sleepfix:beta
sudo reboot
```

Back to stock (for example once #731 ships upstream):

```sh
sudo bootc switch ghcr.io/armada-os/armada:beta
sudo reboot
```

`bootc rollback` returns to the previous deployment at any time.

Once upstream ships the patches, `apply-patches.sh` notices and skips the copy,
so the build keeps working until the device is switched back.
