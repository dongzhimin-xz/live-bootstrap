if cat /etc/passwd | grep -q "^root:x:"; then
    PASSWORD="root"
    echo "Setting default root password ($PASSWORD)"
    echo "root:$PASSWORD" | chpasswd
else
    echo "Root password already set"
fi
