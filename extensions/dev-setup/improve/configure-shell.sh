cat <<EOF >/etc/shells
/bin/sh
/bin/bash
/usr/bin/sh
/usr/bin/bash
EOF

cat <<EOF >/etc/profile
if  [ "\${PS1-}" ] && [ "\${BASH-}" ] && [ "\$(basename \$BASH)" == "bash" ]; then
    . /etc/bashrc
fi
EOF

cat <<EOF >/etc/bashrc
[ -z "\$PS1" ] && return # Skip if running non-interactively

shopt -s checkwinsize

if [ "\$(id -u)" == "0" ]; then
    user_color='\\e[31m'
else
    user_color='\\e[32m'
fi
PS1="\$user_color"'\\u@\\h\\e[0m:\\e[36m\\w\\e[0m\\\$ '

EOF
