#!/usr/bin/env bash

cat <<EOF >/etc/fstab
proc /proc proc defaults 0 0
devtmpfs /dev devtmpfs defaults 0 0
devpts /dev/pts devpts defaults 0 0
sysfs /sys sysfs defaults 0 0
tmpfs /run tmpfs defaults 0 0
tmpfs /tmp tmpfs defaults 0 0
/swapfile none swap defaults,nobootwait,nofail 0 0
EOF

cat <<EOF >/etc/inittab
::sysinit:/etc/init.d/rcS
::shutdown:/etc/init.d/rcK
::ctrlaltdel:/sbin/reboot
::restart:/init

::wait:/etc/init.d/resume-bootstrap

tty1::respawn:-/bin/bash
tty2::askfirst:-/bin/bash
tty3::askfirst:-/bin/bash
tty4::askfirst:-/bin/bash
ttyS0::respawn:-/bin/bash
EOF

mkdir -p /etc/init.d

cat <<EOF >/etc/init.d/rcS
#!/usr/bin/env bash

PATH="/usr/bin"

echo -e "\\n\\e[36m>>>> Welcome to live-bootstrap \$(uname -srm) <<<<\\e[0m\\n"

for svc in /etc/init.d/S??*; do
    if ! [ -f \$svc ]; then
        echo -e "\\e[31mWarning: no service found at \\e[4m\$svc\\e[0m"
        continue
    fi
    echo -e "[ \\e[36m>>>>\\e[0m ] \$svc"
    \$svc start
    if [ \$? -ne 0 ]; then
        echo -ne "[ \\e[31mFAIL\\e[0m ] \$svc\\r"
    else
        echo -e "[  \\e[32mOK\\e[0m  ] \$svc"
    fi
done
EOF
chmod +x /etc/init.d/rcS

cat <<EOF >/etc/init.d/rcK
#!/usr/bin/env bash

PATH="/usr/bin"

echo -e "\\n\\e[35m>>>> Shutting down <<<<\\e[0m\\n"

for svc in \$(ls /etc/init.d/S??* | tac); do
    if ! [ -f \$svc ]; then
        echo -e "\\e[31mWarning: no service found at \\e[4m\$svc\\e[0m"
        continue
    fi
    echo -e "[ \\e[35m<<<<\\e[0m ] \$svc"
    \$svc stop
    if [ \$? -ne 0 ]; then
        echo -ne "[ \\e[31mFAIL\\e[0m ] \$svc\\r"
    else
        echo -e "[  \\e[32mOK\\e[0m  ] \$svc"
    fi
done
EOF
chmod +x /etc/init.d/rcK

cat <<EOF >/etc/init.d/mounts
#!/usr/bin/env bash

case "\$1" in
    start)
        if ! [ -f /proc/mounts ]; then
            # Otherwise mount -a complains that it can't find /etc/mtab
            mount -t proc proc /proc
        fi

        # Mount /dev first, so that /dev/pts can be created
        mount -a -t devtmpfs
        mkdir -p /dev/pts

        mount -a
        swapon -a
        ;;
    stop)
        echo u > /proc/sysrq-trigger
        sync
        umount -a -r
        swapoff -a
        ;;
    *)
        echo "Usage: \$0 {start|stop}"
        exit 1
        ;;
esac
EOF
chmod +x /etc/init.d/mounts
ln -s /etc/init.d/mounts /etc/init.d/S00-mounts

cat <<EOF >/etc/init.d/syslogd
#!/usr/bin/env bash

case "\$1" in
    start)
        /usr/sbin/syslogd
        ;;
    stop)
        killall syslogd
        ;;
    *)
        echo "Usage: \$0 {start|stop}"
        exit 1
        ;;
esac
EOF
chmod +x /etc/init.d/syslogd
ln -s /etc/init.d/syslogd /etc/init.d/S01-syslogd

cat <<EOF >/etc/init.d/dhcpcd
#!/usr/bin/env bash

case "\$1" in
    start)
        /usr/bin/dhcpcd --waitip=4 --logfile /var/log/dhcpcd.log
        ;;
    stop)
        /usr/bin/dhcpcd -k
        ;;
    *)
        echo "Usage: \$0 {start|stop}"
        exit 1
        ;;
esac
EOF
chmod +x /etc/init.d/dhcpcd
if [ "${OFFLINE}" == "False" ]; then
    ln -s /etc/init.d/dhcpcd /etc/init.d/S02-dhcpcd
fi

cat <<EOF >/etc/init.d/resume-bootstrap
#!/usr/bin/env bash

if [ -f /init ]; then\
    echo -e "[ \\e[36m>>>>\\e[0m ] Resuming bootstrap"
    HASH=\$(sha256sum /init | awk '{print \$1}')
    /init
    if [ $? -ne 0 ]; then
        echo -e "[ \\e[31mFAIL\\e[0m ] Bootstrap failed"
        exit 1
    fi
    echo "/init finished"
    if ! [ -f /init ] || [ \$HASH != \$(sha256sum /init | awk '{print \$1}') ]; then
        echo -e "[ \\e[36m>>>>\\e[0m ] New bootstrap phase detected"
        echo -e "[ \\e[36m>>>>\\e[0m ] Rebooting..."
        reboot
    else
         echo -e "[  \\e[32mOK\\e[0m  ] Bootstrap complete"
        rm -f /init
    fi
fi
EOF
chmod +x /etc/init.d/resume-bootstrap

sed -i 's@ init=/init@@' /boot/grub/grub.cfg

if [ -e /boot/vmlinuz64 ]; then
    kexec --force --reuse-cmdline --append=init=/sbin/init /boot/vmlinuz64
else
    kexec --force --reuse-cmdline --append=init=/sbin/init /boot/vmlinuz
fi
