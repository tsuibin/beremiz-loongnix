# Source this: source ~/beremiz-rpm/env.sh
export BR=$HOME/beremiz-rpm
export SYSROOT=$BR/sysroot
export BDIR=$SYSROOT/usr/libexec/gcc/loongarch64-loongnix-linux/12
export LIBDIR=$SYSROOT/usr/lib/gcc/loongarch64-loongnix-linux/12
# compiler wrapper: use sysroot gcc/g++ with -B and -L
export CC="$SYSROOT/usr/bin/gcc -B$BDIR"
export CXX="$SYSROOT/usr/bin/g++ -B$BDIR -L$LIBDIR"
# headers/libs from sysroot
export C_INCLUDE_PATH="$SYSROOT/usr/include:$SYSROOT/usr/include/python3.11"
export CPLUS_INCLUDE_PATH="$SYSROOT/usr/include:$SYSROOT/usr/include/python3.11:$SYSROOT/usr/lib/gcc/loongarch64-loongnix-linux/12/include"
export LIBRARY_PATH="$SYSROOT/usr/lib64:$SYSROOT/usr/lib:$LIBDIR"
export LD_LIBRARY_PATH="$SYSROOT/usr/lib64:$SYSROOT/usr/lib:$LIBDIR"
export PKG_CONFIG_PATH="$SYSROOT/usr/lib64/pkgconfig:$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
export PYTHONPATH="$SYSROOT/usr/lib/python3.11/site-packages:$SYSROOT/usr/lib64/python3.11/site-packages"
export BISON_PKGDATADIR="$SYSROOT/usr/share/bison"
export M4="$SYSROOT/usr/bin/m4"
export PATH="$SYSROOT/usr/bin:$PATH"
