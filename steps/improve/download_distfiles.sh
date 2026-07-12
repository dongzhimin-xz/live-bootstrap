
mkdir -pv /tmp
curl -o /tmp/distfiles.tar http://192.168.8.1/distfiles.tar
rm -vf /external/distfiles/*
tar -xvf /tmp/distfiles.tar -C /external/distfiles/
rm -v /tmp/distfiles.tar
