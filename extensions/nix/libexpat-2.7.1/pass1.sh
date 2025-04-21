src_configure() {
  cd expat
  ./buildconf.sh
  ./configure --prefix=/usr --sysconfdir=/etc
}
