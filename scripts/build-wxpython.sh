#!/usr/bin/env bash
set -e
source /home/username/beremiz-rpm/env.sh
export PYTHONPATH=$BR/pydeps:$SYSROOT/usr/lib64/python3.11/site-packages:$SYSROOT/usr/lib/python3.11/site-packages
export PATH=$BR/pydeps/bin:$BR/toolspip/bin:$PATH
# Point wxPython to the wxWidgets we just built
export WX_CONFIG=$BR/wxinst/bin/wx-config
cd $BR/work/wxPython-4.2.4
echo "=== wxPython build_py begin $(date) ==="
python3 build.py sip build_py -j4 > $BR/build_wxpy.log 2>&1
rc=$?
echo "=== build_py rc=$rc $(date) ==="
tail -40 $BR/build_wxpy.log
exit $rc
